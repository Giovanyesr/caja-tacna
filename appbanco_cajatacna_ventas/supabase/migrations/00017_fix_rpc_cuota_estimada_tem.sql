-- ═══════════════════════════════════════════════════════════
-- Fix 1: registrar_decision_comite - recalcular cuota_estimada
-- y tasa_mensual al aprobar/condicionar
-- ═══════════════════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.registrar_decision_comite(
  p_solicitud_id UUID,
  p_decision TEXT,
  p_monto_aprobado NUMERIC(12,2) DEFAULT NULL,
  p_observaciones TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_estado_anterior TEXT;
  v_monto_final NUMERIC(12,2);
  v_tem NUMERIC(6,4);
  v_cuota NUMERIC(10,2);
  v_total NUMERIC(12,2);
  v_costo NUMERIC(12,2);
BEGIN
  SELECT estado INTO v_estado_anterior FROM public.solicitudes_credito WHERE id = p_solicitud_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Solicitud no encontrada');
  END IF;

  IF p_decision NOT IN ('aprobado', 'condicionado', 'rechazado') THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Decisión inválida');
  END IF;

  -- Usar monto aprobado o el monto solicitado original
  v_monto_final := COALESCE(p_monto_aprobado, (SELECT monto_solicitado FROM public.solicitudes_credito WHERE id = p_solicitud_id));

  -- Recalcular cuota si es aprobado/condicionado
  IF p_decision IN ('aprobado', 'condicionado') THEN
    SELECT tasa_mensual, plazo_meses INTO v_tem, v_cuota
    FROM public.solicitudes_credito WHERE id = p_solicitud_id;

    -- Si tasa_mensual es 0 o menor a 1 (está en decimal), recalcular con TEA 40.92%
    IF v_tem <= 0 OR v_tem < 1 THEN
      v_tem := ROUND((POWER(1 + 0.4092, 1.0 / 12) - 1) * 100, 3);
    END IF;

    IF v_tem = 0 THEN
      v_cuota := v_monto_final / (SELECT plazo_meses FROM public.solicitudes_credito WHERE id = p_solicitud_id);
    ELSE
      v_cuota := ROUND(v_monto_final * (v_tem / 100 * POWER(1 + v_tem / 100, (SELECT plazo_meses FROM public.solicitudes_credito WHERE id = p_solicitud_id))) / (POWER(1 + v_tem / 100, (SELECT plazo_meses FROM public.solicitudes_credito WHERE id = p_solicitud_id)) - 1), 2);
    END IF;

    v_total := v_cuota * (SELECT plazo_meses FROM public.solicitudes_credito WHERE id = p_solicitud_id);
    v_costo := v_total - v_monto_final;

    UPDATE public.solicitudes_credito
    SET estado = p_decision,
        monto_solicitado = v_monto_final,
        tasa_mensual = v_tem,
        cuota_estimada = v_cuota,
        total_pagar = v_total,
        costo_financiero = v_costo,
        observaciones = COALESCE(p_observaciones, observaciones),
        updated_at = NOW()
    WHERE id = p_solicitud_id;
  ELSE
    UPDATE public.solicitudes_credito
    SET estado = p_decision,
        observaciones = COALESCE(p_observaciones, observaciones),
        updated_at = NOW()
    WHERE id = p_solicitud_id;
  END IF;

  INSERT INTO public.solicitudes_historial (solicitud_id, estado_anterior, estado_nuevo, responsable, observaciones)
  VALUES (p_solicitud_id, v_estado_anterior, p_decision, current_user, p_observaciones);

  RETURN jsonb_build_object(
    'exito', TRUE,
    'estado', p_decision,
    'cuota', v_cuota,
    'tasa_mensual', v_tem
  );
END;
$$;

-- ═══════════════════════════════════════════════════════════
-- Fix 2: registrar_desembolso - recalcular siempre que
-- cuota_estimada sea 0 o inconsistente, y usar TEM correcto
-- ═══════════════════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.registrar_desembolso(
  p_solicitud_id UUID,
  p_monto_desembolsado NUMERIC(12,2),
  p_fecha_desembolso DATE,
  p_dia_pago INT DEFAULT 3
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_solicitud RECORD;
  v_tem NUMERIC(6,4);
  v_cuota NUMERIC(10,2);
  v_saldo NUMERIC(12,2);
  v_fecha_pago DATE;
  v_amortizacion NUMERIC(12,2);
  v_interes NUMERIC(12,2);
  v_cronograma JSONB := '[]'::JSONB;
  i INT;
BEGIN
  SELECT * INTO v_solicitud FROM public.solicitudes_credito WHERE id = p_solicitud_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Solicitud no encontrada');
  END IF;

  IF v_solicitud.estado NOT IN ('aprobado', 'condicionado') THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Solicitud debe estar aprobada o condicionada');
  END IF;

  v_tem := v_solicitud.tasa_mensual;

  -- Si TEM es 0 o menor a 1 (decimal en vez de porcentaje), recalcular con TEA 40.92%
  IF v_tem <= 0 OR v_tem < 1 THEN
    v_tem := ROUND((POWER(1 + 0.4092, 1.0 / 12) - 1) * 100, 3);
  END IF;

  v_cuota := v_solicitud.cuota_estimada;

  -- Recalcular cuota si monto difiere O si cuota_estimada es 0
  IF p_monto_desembolsado != v_solicitud.monto_solicitado OR v_cuota <= 0 THEN
    IF v_tem = 0 THEN
      v_cuota := p_monto_desembolsado / v_solicitud.plazo_meses;
    ELSE
      v_cuota := ROUND(p_monto_desembolsado * (v_tem / 100 * POWER(1 + v_tem / 100, v_solicitud.plazo_meses)) / (POWER(1 + v_tem / 100, v_solicitud.plazo_meses) - 1), 2);
    END IF;
  END IF;

  v_saldo := p_monto_desembolsado;

  -- Generar cronograma
  FOR i IN 1..v_solicitud.plazo_meses LOOP
    v_fecha_pago := (p_fecha_desembolso + (i || ' months')::INTERVAL)::DATE;
    v_fecha_pago := CASE WHEN EXTRACT(DAY FROM v_fecha_pago) != p_dia_pago
                    THEN (date_trunc('month', v_fecha_pago) + ((p_dia_pago - 1) || ' days')::INTERVAL)::DATE
                    ELSE v_fecha_pago END;
    v_interes := ROUND(v_saldo * v_tem / 100, 2);
    v_amortizacion := ROUND(v_cuota - v_interes, 2);
    IF v_amortizacion > v_saldo THEN v_amortizacion := v_saldo; END IF;
    IF v_amortizacion < 0 THEN v_amortizacion := 0; v_cuota := v_interes + v_saldo; END IF;
    v_saldo := v_saldo - v_amortizacion;
    IF v_saldo < 0 THEN v_saldo := 0; END IF;

    v_cronograma := v_cronograma || jsonb_build_object(
      'cuota_nro', i,
      'fecha_pago', v_fecha_pago,
      'monto_cuota', v_cuota,
      'capital', v_amortizacion,
      'interes', v_interes,
      'saldo', v_saldo
    );
  END LOOP;

  -- Actualizar solicitud
  UPDATE public.solicitudes_credito
  SET estado = 'desembolsado',
      tasa_mensual = v_tem,
      cuota_estimada = v_cuota,
      updated_at = NOW()
  WHERE id = p_solicitud_id;

  -- Historial
  INSERT INTO public.solicitudes_historial (solicitud_id, estado_anterior, estado_nuevo, responsable, observaciones)
  VALUES (p_solicitud_id, v_solicitud.estado, 'desembolsado', current_user,
    'Desembolsado S/ ' || p_monto_desembolsado || ' el ' || p_fecha_desembolso || ' - ' || v_solicitud.plazo_meses || ' cuotas de S/ ' || v_cuota);

  RETURN jsonb_build_object(
    'exito', TRUE,
    'estado', 'desembolsado',
    'monto_desembolsado', p_monto_desembolsado,
    'cuota', v_cuota,
    'tasa_mensual', v_tem,
    'cronograma', v_cronograma
  );
END;
$$;

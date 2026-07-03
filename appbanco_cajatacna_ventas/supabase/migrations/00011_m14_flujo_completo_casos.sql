-- Migration 00011: RPCs para flujo completo de casos (cliente registra, asesor decide, desembolso)

-- ═══════════════════════════════════════════════
-- 1. RPC: Cliente crea su propia solicitud
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.crear_solicitud_cliente(
  p_user_id UUID,
  p_monto NUMERIC(12,2),
  p_plazo_meses INT,
  p_destino TEXT,
  p_garantia TEXT DEFAULT 'sin_garantia',
  p_producto TEXT DEFAULT 'Credito Empresarial - Microempresa',
  p_tea NUMERIC(5,2) DEFAULT 43.92
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_perfil RECORD;
  v_tem NUMERIC(6,4);
  v_cuota NUMERIC(10,2);
  v_total NUMERIC(12,2);
  v_costo NUMERIC(12,2);
  v_expediente TEXT;
  v_solicitud_id UUID;
BEGIN
  -- Obtener perfil del cliente
  SELECT nombres, apellidos, dni, telefono, tipo_negocio, antiguedad_negocio,
         ingreso_mensual_est, gasto_mensual_est
  INTO v_perfil
  FROM public.perfiles_clientes WHERE user_id = p_user_id;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Perfil de cliente no encontrado');
  END IF;

  -- Calcular TEM desde TEA
  v_tem := ROUND((POWER(1 + p_tea / 100, 1.0 / 12) - 1) * 100, 3);

  -- Calcular cuota (amortización francesa)
  IF v_tem = 0 THEN
    v_cuota := p_monto / p_plazo_meses;
  ELSE
    v_cuota := ROUND(p_monto * (v_tem / 100 * POWER(1 + v_tem / 100, p_plazo_meses)) / (POWER(1 + v_tem / 100, p_plazo_meses) - 1), 2);
  END IF;

  v_total := v_cuota * p_plazo_meses;
  v_costo := v_total - p_monto;
  v_expediente := 'EXP-C' || TO_CHAR(NOW(), 'YYMMDD') || '-' || LPAD(FLOOR(RANDOM() * 9999)::INT::TEXT, 4, '0');

  -- Crear solicitud
  INSERT INTO public.solicitudes_credito (
    asesor_id, nombres, apellidos, documento, telefono, tipo_negocio,
    destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota,
    garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero,
    estado, numero_expediente, paso_alcanzado, ingresos_estimados, gastos_mensuales
  ) VALUES (
    'bbbbbbbb-0001-0001-0001-000000000002', -- Jessica Quispe (fijo para casos demo)
    v_perfil.nombres, v_perfil.apellidos, v_perfil.dni, v_perfil.telefono,
    COALESCE(v_perfil.tipo_negocio, 'comercio'),
    p_destino, p_monto, p_plazo_meses, 'PEN', 'mensual',
    p_garantia, v_tem, v_cuota, v_total, v_costo,
    'enviado', v_expediente, 4,
    v_perfil.ingreso_mensual_est, v_perfil.gasto_mensual_est
  )
  RETURNING id INTO v_solicitud_id;

  -- Insertar historial
  INSERT INTO public.solicitudes_historial (solicitud_id, estado_anterior, estado_nuevo, responsable, observaciones)
  VALUES (v_solicitud_id, NULL, 'enviado', v_perfil.nombres || ' ' || v_perfil.apellidos, 'Solicitud registrada desde App Cliente');

  RETURN jsonb_build_object(
    'exito', TRUE,
    'solicitud_id', v_solicitud_id,
    'numero_expediente', v_expediente,
    'cuota', v_cuota,
    'total_pagar', v_total,
    'tem', v_tem
  );
END;
$$;

-- ═══════════════════════════════════════════════
-- 2. RPC: Asesor registra decisión del comité
-- ═══════════════════════════════════════════════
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
  v_asignado BOOLEAN;
BEGIN
  SELECT estado INTO v_estado_anterior FROM public.solicitudes_credito WHERE id = p_solicitud_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Solicitud no encontrada');
  END IF;

  IF p_decision NOT IN ('aprobado', 'condicionado', 'rechazado') THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Decisión inválida');
  END IF;

  UPDATE public.solicitudes_credito
  SET estado = p_decision,
      observaciones = COALESCE(p_observaciones, observaciones),
      updated_at = NOW()
  WHERE id = p_solicitud_id;

  INSERT INTO public.solicitudes_historial (solicitud_id, estado_anterior, estado_nuevo, responsable, observaciones)
  VALUES (p_solicitud_id, v_estado_anterior, p_decision, current_user, p_observaciones);

  -- Si es condicionado, actualizar monto
  IF p_decision = 'condicionado' AND p_monto_aprobado IS NOT NULL THEN
    UPDATE public.solicitudes_credito SET monto_solicitado = p_monto_aprobado WHERE id = p_solicitud_id;
  END IF;

  RETURN jsonb_build_object('exito', TRUE, 'estado', p_decision);
END;
$$;

-- ═══════════════════════════════════════════════
-- 3. RPC: Registrar desembolso + generar cronograma
-- ═══════════════════════════════════════════════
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
  v_cuota := v_solicitud.cuota_estimada;
  v_saldo := p_monto_desembolsado;

  -- Recalcular cuota si el monto desembolsado difiere
  IF p_monto_desembolsado != v_solicitud.monto_solicitado THEN
    IF v_tem = 0 THEN
      v_cuota := p_monto_desembolsado / v_solicitud.plazo_meses;
    ELSE
      v_cuota := ROUND(p_monto_desembolsado * (v_tem / 100 * POWER(1 + v_tem / 100, v_solicitud.plazo_meses)) / (POWER(1 + v_tem / 100, v_solicitud.plazo_meses) - 1), 2);
    END IF;
  END IF;

  -- Generar cronograma
  FOR i IN 1..v_solicitud.plazo_meses LOOP
    v_fecha_pago := (p_fecha_desembolso + (i || ' months')::INTERVAL)::DATE;
    v_fecha_pago := CASE WHEN EXTRACT(DAY FROM v_fecha_pago) != p_dia_pago
                    THEN (date_trunc('month', v_fecha_pago) + (p_dia_pago - 1) || ' days')::DATE
                    ELSE v_fecha_pago END;
    v_interes := ROUND(v_saldo * v_tem / 100, 2);
    v_amortizacion := ROUND(v_cuota - v_interes, 2);
    IF v_amortizacion > v_saldo THEN v_amortizacion := v_saldo; END IF;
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
    'cronograma', v_cronograma
  );
END;
$$;

-- ═══════════════════════════════════════════════
-- 4. RPC: Obtener cronograma de una solicitud
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_cronograma(p_solicitud_id UUID)
RETURNS TABLE (
  cuota_nro INT,
  fecha_pago DATE,
  monto_cuota NUMERIC(10,2),
  capital NUMERIC(12,2),
  interes NUMERIC(12,2),
  saldo NUMERIC(12,2)
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  RETURN QUERY
  WITH RECURSIVE cronograma AS (
    SELECT
      1::INT AS n,
      (s.monto_solicitado * (s.tasa_mensual / 100 * POWER(1 + s.tasa_mensual / 100, s.plazo_meses)) /
        (POWER(1 + s.tasa_mensual / 100, s.plazo_meses) - 1)) AS cuota,
      s.monto_solicitado AS saldo,
      s.tasa_mensual AS tem,
      s.plazo_meses AS total_cuotas,
      (SELECT created_at::DATE FROM public.solicitudes_credito WHERE id = p_solicitud_id) AS fecha_base
    FROM public.solicitudes_credito s WHERE s.id = p_solicitud_id
    UNION ALL
    SELECT
      c.n + 1,
      c.cuota,
      c.saldo - ROUND(c.cuota - c.saldo * c.tem / 100, 2),
      c.tem,
      c.total_cuotas,
      c.fecha_base
    FROM cronograma c
    WHERE c.n < c.total_cuotas
  )
  SELECT c.n, (c.fecha_base + (c.n || ' months')::INTERVAL)::DATE, ROUND(c.cuota, 2),
    ROUND(c.cuota - c.saldo * c.tem / 100, 2),
    ROUND(c.saldo * c.tem / 100, 2),
    ROUND(GREATEST(c.saldo - ROUND(c.cuota - c.saldo * c.tem / 100, 2), 0), 2)
  FROM cronograma c
  WHERE EXISTS (SELECT 1 FROM public.solicitudes_credito WHERE id = p_solicitud_id AND estado = 'desembolsado')
  ORDER BY c.n;
END;
$$;

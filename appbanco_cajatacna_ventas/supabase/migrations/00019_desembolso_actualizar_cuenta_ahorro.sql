-- Migration 00019: Al desembolsar, acreditar el monto en la cuenta de ahorros del cliente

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
  v_cliente_user_id UUID;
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

  IF v_tem <= 0 OR v_tem < 1 THEN
    v_tem := ROUND((POWER(1 + 0.4092, 1.0 / 12) - 1) * 100, 3);
  END IF;

  v_cuota := v_solicitud.cuota_estimada;

  IF p_monto_desembolsado != v_solicitud.monto_solicitado OR v_cuota <= 0 THEN
    IF v_tem = 0 THEN
      v_cuota := p_monto_desembolsado / v_solicitud.plazo_meses;
    ELSE
      v_cuota := ROUND(p_monto_desembolsado * (v_tem / 100 * POWER(1 + v_tem / 100, v_solicitud.plazo_meses)) / (POWER(1 + v_tem / 100, v_solicitud.plazo_meses) - 1), 2);
    END IF;
  END IF;

  v_saldo := p_monto_desembolsado;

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

  -- Acreditar el monto desembolsado en la cuenta de ahorros del cliente
  SELECT pc.user_id INTO v_cliente_user_id
  FROM public.perfiles_clientes pc
  WHERE pc.dni = v_solicitud.documento;

  IF v_cliente_user_id IS NOT NULL THEN
    UPDATE public.cuentas_ahorro
    SET saldo = saldo + p_monto_desembolsado
    WHERE user_id = v_cliente_user_id;

    -- Si no tiene cuenta de ahorro, crear una
    IF NOT FOUND THEN
      INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
      VALUES (v_cliente_user_id,
              'CTA-' || v_solicitud.documento || '-01',
              p_monto_desembolsado);
    END IF;
  END IF;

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

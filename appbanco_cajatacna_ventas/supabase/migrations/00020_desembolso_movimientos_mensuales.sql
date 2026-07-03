-- Migration 00020: Al desembolsar, registrar en movimientos_mensuales del cliente
-- y exponer desembolsos en el dashboard del cliente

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

    IF NOT FOUND THEN
      INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
      VALUES (v_cliente_user_id,
              'CTA-' || v_solicitud.documento || '-01',
              p_monto_desembolsado);
    END IF;

    -- Registrar en movimientos_mensuales del periodo correspondiente
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, num_transacciones)
    VALUES (v_cliente_user_id, TO_CHAR(p_fecha_desembolso, 'YYYY-MM'), p_monto_desembolsado, 0, 1)
    ON CONFLICT (user_id, periodo)
    DO UPDATE SET
      total_creditos = COALESCE(movimientos_mensuales.total_creditos, 0) + p_monto_desembolsado,
      num_transacciones = COALESCE(movimientos_mensuales.num_transacciones, 0) + 1;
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

-- Actualizar get_dashboard_cliente para incluir desembolsos recientes

CREATE OR REPLACE FUNCTION public.get_dashboard_cliente(p_user_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_nombre TEXT;
    v_cuentas JSONB;
    v_tarjetas JSONB;
    v_tipos_cambio JSONB;
    v_ultimas_transferencias JSONB;
    v_ultimos_pagos JSONB;
    v_ultimos_desembolsos JSONB;
BEGIN
    SELECT COALESCE(pc.nombres || ' ' || pc.apellidos, u.raw_user_meta_data ->> 'full_name', 'Cliente')
    INTO v_nombre
    FROM auth.users u
    LEFT JOIN public.perfiles_clientes pc ON pc.user_id = u.id
    WHERE u.id = p_user_id;

    SELECT COALESCE(
        jsonb_agg(jsonb_build_object(
            'id', ca.id,
            'numero_cuenta', ca.numero_cuenta,
            'saldo', ca.saldo
        ) ORDER BY ca.created_at),
        '[]'::jsonb
    ) INTO v_cuentas
    FROM public.cuentas_ahorro ca
    WHERE ca.user_id = p_user_id;

    SELECT COALESCE(
        jsonb_agg(jsonb_build_object(
            'id', tc.id,
            'numero_tarjeta', tc.numero_tarjeta,
            'limite_credito', tc.limite_credito,
            'saldo_deuda', tc.saldo_deuda
        ) ORDER BY tc.created_at),
        '[]'::jsonb
    ) INTO v_tarjetas
    FROM public.tarjetas_credito tc
    WHERE tc.user_id = p_user_id;

    SELECT jsonb_agg(jsonb_build_object(
        'moneda_origen', tc.moneda_origen,
        'compra', tc.tipo_compra,
        'venta', tc.tipo_venta
    )) INTO v_tipos_cambio
    FROM (SELECT * FROM public.tipos_cambio tc LIMIT 1) tc;

    SELECT jsonb_agg(sub.r) INTO v_ultimas_transferencias
    FROM (
        SELECT jsonb_build_object(
            'tipo', t.tipo,
            'monto', t.monto,
            'estado', t.estado,
            'fecha', t.created_at
        ) AS r
        FROM public.transferencias t
        WHERE t.user_id = p_user_id
        ORDER BY t.created_at DESC LIMIT 5
    ) sub;

    SELECT jsonb_agg(sub.r) INTO v_ultimos_pagos
    FROM (
        SELECT jsonb_build_object(
            'servicio', sc.nombre,
            'monto', ps.monto,
            'estado', ps.estado,
            'fecha', ps.created_at
        ) AS r
        FROM public.pagos_servicios ps
        JOIN public.servicios_catalogo sc ON sc.id = ps.servicio_id
        WHERE ps.user_id = p_user_id
        ORDER BY ps.created_at DESC LIMIT 5
    ) sub;

    SELECT COALESCE(
        jsonb_agg(sub.r ORDER BY sub.fecha DESC),
        '[]'::jsonb
    ) INTO v_ultimos_desembolsos
    FROM (
        SELECT jsonb_build_object(
            'monto', sc.monto_solicitado,
            'fecha', sc.updated_at,
            'cuotas', sc.plazo_meses,
            'cuota', sc.cuota_estimada
        ) AS r,
        sc.updated_at AS fecha
        FROM public.solicitudes_credito sc
        JOIN public.perfiles_clientes pc ON pc.dni = sc.documento
        WHERE pc.user_id = p_user_id AND sc.estado = 'desembolsado'
        ORDER BY sc.updated_at DESC LIMIT 5
    ) sub;

    RETURN jsonb_build_object(
        'nombre', v_nombre,
        'cuentas_ahorro', v_cuentas,
        'tarjetas_credito', v_tarjetas,
        'tipos_cambio', v_tipos_cambio,
        'ultimas_transferencias', v_ultimas_transferencias,
        'ultimos_pagos', v_ultimos_pagos,
        'ultimos_desembolsos', v_ultimos_desembolsos
    );
END;
$$;

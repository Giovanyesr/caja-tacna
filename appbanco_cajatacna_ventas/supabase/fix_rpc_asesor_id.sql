-- Fix RPC crear_solicitud_cliente: use correct asesores_negocio.id for rutas_planificadas
CREATE OR REPLACE FUNCTION public.crear_solicitud_cliente(
  p_user_id UUID,
  p_monto NUMERIC(12,2),
  p_plazo_meses INTEGER,
  p_garantia TEXT,
  p_destino TEXT,
  p_tea NUMERIC(6,4)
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
  v_asesor_id UUID := 'bbbbbbbb-0001-0001-0001-000000000002';
  v_asesor_negocio_id UUID;
BEGIN
  SELECT an.id INTO v_asesor_negocio_id
  FROM public.asesores_negocio an
  JOIN auth.users au ON au.id = an.user_id AND au.id = v_asesor_id;

  SELECT nombres, apellidos, dni, telefono, tipo_negocio, antiguedad_negocio,
         ingreso_mensual_est, gasto_mensual_est
  INTO v_perfil
  FROM public.perfiles_clientes WHERE user_id = p_user_id;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Perfil de cliente no encontrado');
  END IF;

  v_tem := ROUND((POWER(1 + p_tea / 100, 1.0 / 12) - 1) * 100, 3);

  IF v_tem = 0 THEN
    v_cuota := p_monto / p_plazo_meses;
  ELSE
    v_cuota := ROUND(p_monto * (v_tem / 100 * POWER(1 + v_tem / 100, p_plazo_meses)) / (POWER(1 + v_tem / 100, p_plazo_meses) - 1), 2);
  END IF;

  v_total := v_cuota * p_plazo_meses;
  v_costo := v_total - p_monto;
  v_expediente := 'EXP-C' || TO_CHAR(NOW(), 'YYMMDD') || '-' || LPAD(FLOOR(RANDOM() * 9999)::INT::TEXT, 4, '0');

  INSERT INTO public.solicitudes_credito (
    asesor_id, nombres, apellidos, documento, telefono, tipo_negocio,
    destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota,
    garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero,
    estado, numero_expediente, paso_alcanzado, ingresos_estimados, gastos_mensuales
  ) VALUES (
    v_asesor_id,
    v_perfil.nombres, v_perfil.apellidos, v_perfil.dni, v_perfil.telefono,
    COALESCE(v_perfil.tipo_negocio, 'comercio'),
    p_destino, p_monto, p_plazo_meses, 'PEN', 'mensual',
    p_garantia, v_tem, v_cuota, v_total, v_costo,
    'enviado', v_expediente, 4,
    v_perfil.ingreso_mensual_est, v_perfil.gasto_mensual_est
  )
  RETURNING id INTO v_solicitud_id;

  INSERT INTO public.solicitudes_historial (solicitud_id, estado_anterior, estado_nuevo, responsable, observaciones)
  VALUES (v_solicitud_id, NULL, 'enviado', v_perfil.nombres || ' ' || v_perfil.apellidos, 'Solicitud registrada desde App Cliente');

  INSERT INTO public.rutas_planificadas (
    asesor_id, fecha_ruta, cliente_user_id, tipo_visita, estado, solicitud_id,
    monto_estimado, latitud_cliente, longitud_cliente
  ) VALUES (
    v_asesor_negocio_id, CURRENT_DATE, p_user_id, 'nueva_solicitud', 'pendiente', v_solicitud_id,
    p_monto, NULL, NULL
  );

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

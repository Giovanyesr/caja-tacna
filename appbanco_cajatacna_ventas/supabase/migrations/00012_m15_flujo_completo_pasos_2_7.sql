-- Migration 00012: Completar pasos 2-7 del flujo de crédito
-- Paso 2: Core recibe y asigna a ruta del asesor
-- Paso 3: Aparece en cartera del día
-- Paso 4: Visita en campo
-- Paso 5: Pre-evaluación y buró
-- Paso 6: Documentos y firma
-- Paso 7: Envío al core y comité

-- ═══════════════════════════════════════════════
-- 1. Extender rutas_planificadas (solo constraint, columna ya existe)
-- ═══════════════════════════════════════════════
ALTER TABLE public.rutas_planificadas
  DROP CONSTRAINT IF EXISTS rutas_planificadas_tipo_visita_check;

ALTER TABLE public.rutas_planificadas
  ADD CONSTRAINT rutas_planificadas_tipo_visita_check
  CHECK (tipo_visita IN ('renovacion','prospeccion','seguimiento','cobranza','nueva_solicitud'));

-- ═══════════════════════════════════════════════
-- 2. Cambiar constraint y migrar datos
-- ═══════════════════════════════════════════════
ALTER TABLE public.solicitudes_credito
  DROP CONSTRAINT IF EXISTS solicitudes_credito_estado_check;

UPDATE public.solicitudes_credito SET estado = 'en_evaluacion' WHERE estado = 'en_comite';
UPDATE public.solicitudes_historial SET estado_nuevo = 'en_evaluacion' WHERE estado_nuevo = 'en_comite';
UPDATE public.solicitudes_historial SET estado_anterior = 'en_evaluacion' WHERE estado_anterior = 'en_comite';

ALTER TABLE public.solicitudes_credito
  ADD CONSTRAINT solicitudes_credito_estado_check
  CHECK (estado IN ('borrador','pendiente_envio','enviado','recibido_comite','en_evaluacion','aprobado','condicionado','rechazado','desembolsado'));

-- ═══════════════════════════════════════════════
-- 3. RPC: Recepcionar solicitud (Paso 2)
-- Marca como recibido_comite y actualiza historial
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.recepcionar_solicitud(
  p_solicitud_id UUID,
  p_observaciones TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_solicitud RECORD;
BEGIN
  SELECT * INTO v_solicitud FROM public.solicitudes_credito WHERE id = p_solicitud_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Solicitud no encontrada');
  END IF;

  IF v_solicitud.estado != 'enviado' THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Solicitud debe estar en estado enviado');
  END IF;

  UPDATE public.solicitudes_credito
  SET estado = 'recibido_comite', updated_at = NOW()
  WHERE id = p_solicitud_id;

  INSERT INTO public.solicitudes_historial
    (solicitud_id, estado_anterior, estado_nuevo, responsable, observaciones)
  VALUES (p_solicitud_id, 'enviado', 'recibido_comite', current_user,
    COALESCE(p_observaciones, 'Solicitud recepcionada por el asesor'));

  -- Marcar ruta planificada como visitada si existe
  UPDATE public.rutas_planificadas
  SET estado = 'visitado'
  WHERE solicitud_id = p_solicitud_id AND estado = 'pendiente';

  RETURN jsonb_build_object('exito', TRUE, 'estado', 'recibido_comite');
END;
$$;

-- ═══════════════════════════════════════════════
-- 4. RPC: Registrar visita en campo (Paso 4)
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.registrar_visita_campo(
  p_solicitud_id UUID,
  p_resultado TEXT,
  p_observaciones TEXT DEFAULT NULL,
  p_latitud NUMERIC(10,7) DEFAULT NULL,
  p_longitud NUMERIC(10,7) DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_solicitud RECORD;
  v_ruta_id UUID;
  v_ficha_id UUID;
BEGIN
  SELECT * INTO v_solicitud FROM public.solicitudes_credito WHERE id = p_solicitud_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Solicitud no encontrada');
  END IF;

  IF p_resultado NOT IN ('visitado', 'no_contactado', 'rechazado') THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Resultado inválido');
  END IF;

  -- Actualizar ruta planificada
  UPDATE public.rutas_planificadas
  SET estado = p_resultado,
      latitud_cliente = COALESCE(p_latitud, latitud_cliente),
      longitud_cliente = COALESCE(p_longitud, longitud_cliente)
  WHERE solicitud_id = p_solicitud_id AND fecha_ruta = CURRENT_DATE
  RETURNING id INTO v_ruta_id;

  -- Crear ficha de campo si es visitado
  IF p_resultado = 'visitado' THEN
    INSERT INTO public.fichas_campo (
      asesor_id, cliente_user_id, latitud, longitud, tipo_visita,
      estado_ficha, observaciones
    ) VALUES (
      v_solicitud.asesor_id, 
      (SELECT user_id FROM public.perfiles_clientes WHERE dni = v_solicitud.documento LIMIT 1),
      p_latitud, p_longitud, 'prospeccion',
      'completada', p_observaciones
    )
    RETURNING id INTO v_ficha_id;

    -- Vincular ficha a ruta
    UPDATE public.rutas_planificadas
    SET ficha_generada_id = v_ficha_id
    WHERE id = v_ruta_id;
  END IF;

  -- Registrar en historial de la solicitud
  INSERT INTO public.solicitudes_historial
    (solicitud_id, estado_anterior, estado_nuevo, responsable, observaciones)
  VALUES (p_solicitud_id, v_solicitud.estado, v_solicitud.estado, current_user,
    'Visita en campo: ' || p_resultado || COALESCE(' - ' || p_observaciones, ''));

  RETURN jsonb_build_object(
    'exito', TRUE,
    'resultado', p_resultado,
    'ficha_id', v_ficha_id
  );
END;
$$;

-- ═══════════════════════════════════════════════
-- 5. RPC: Promover solicitud a comité (Paso 7)
-- Valida que tenga documentos, buró y visita
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.promover_a_comite(
  p_solicitud_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_solicitud RECORD;
  v_docs_count INT;
  v_buro_count INT;
  v_ruta_count INT;
  v_errores TEXT[] := '{}';
BEGIN
  SELECT * INTO v_solicitud FROM public.solicitudes_credito WHERE id = p_solicitud_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Solicitud no encontrada');
  END IF;

  IF v_solicitud.estado != 'recibido_comite' THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'Solicitud debe estar en recibido_comite');
  END IF;

  -- Validar documentos obligatorios
  SELECT COUNT(*) INTO v_docs_count
  FROM public.solicitudes_documentos
  WHERE solicitud_id = p_solicitud_id
    AND tipo_documento IN ('dni_anverso', 'dni_reverso', 'foto_negocio', 'foto_asesor_cliente', 'firma_cliente')
    AND estado = 'activo';

  IF v_docs_count < 3 THEN
    v_errores := array_append(v_errores, 'Faltan documentos obligatorios (mín. 3 de 5)');
  END IF;

  -- Validar consulta buró
  SELECT COUNT(*) INTO v_buro_count
  FROM public.consultas_buro
  WHERE documento = v_solicitud.documento
    AND created_at >= NOW() - INTERVAL '30 days';

  IF v_buro_count = 0 THEN
    v_errores := array_append(v_errores, 'Debe realizar consulta a buró');
  END IF;

  -- Validar visita en campo
  SELECT COUNT(*) INTO v_ruta_count
  FROM public.rutas_planificadas
  WHERE solicitud_id = p_solicitud_id AND estado = 'visitado';

  IF v_ruta_count = 0 THEN
    v_errores := array_append(v_errores, 'Debe registrar visita en campo');
  END IF;

  IF array_length(v_errores, 1) > 0 THEN
    RETURN jsonb_build_object('exito', FALSE, 'errores', v_errores);
  END IF;

  -- Promover a comité (estado: en_evaluacion)
  UPDATE public.solicitudes_credito
  SET estado = 'en_evaluacion', updated_at = NOW()
  WHERE id = p_solicitud_id;

  INSERT INTO public.solicitudes_historial
    (solicitud_id, estado_anterior, estado_nuevo, responsable, observaciones)
  VALUES (p_solicitud_id, 'recibido_comite', 'en_evaluacion', current_user,
    'Solicitud promovida a comité con ' || v_docs_count || ' documentos');

  RETURN jsonb_build_object(
    'exito', TRUE,
    'estado', 'en_evaluacion',
    'docs_adjuntos', v_docs_count,
    'buro_ok', v_buro_count > 0,
    'visita_ok', v_ruta_count > 0
  );
END;
$$;

-- ═══════════════════════════════════════════════
-- 6. Mejorar crear_solicitud_cliente para incluir ruta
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
  v_asesor_id UUID := 'bbbbbbbb-0001-0001-0001-000000000002';
  v_asesor_negocio_id UUID;
BEGIN
  -- Lookup the asesores_negocio.id for this asesor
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

  -- Crear entrada en ruta planificada para que aparezca en cartera del día (Paso 2-3)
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

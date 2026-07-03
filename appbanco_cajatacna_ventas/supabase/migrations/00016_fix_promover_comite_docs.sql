-- Migration 00016: Fix promover_a_comite - docs usan estado 'listo' no 'activo'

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

  -- Validar documentos obligatorios (estado = listo, no activo)
  SELECT COUNT(*) INTO v_docs_count
  FROM public.solicitudes_documentos
  WHERE solicitud_id = p_solicitud_id
    AND tipo_documento IN ('dni_anverso', 'dni_reverso', 'foto_negocio', 'foto_asesor_cliente', 'firma_cliente')
    AND estado = 'listo';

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

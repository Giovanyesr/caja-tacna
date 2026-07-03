-- Migration 00021: RPCs para el panel de administración web

-- ═══════════════════════════════════════════════
-- get_admin_dashboard: KPIs generales
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_admin_dashboard()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_result JSONB;
  v_total_desembolsado NUMERIC(12,2);
  v_clientes_activos INT;
  v_solicitudes_pendientes INT;
  v_asesores_activos INT;
  v_morosidad NUMERIC(5,2);
  v_colocaciones_mes NUMERIC(12,2);
  v_monto_promedio NUMERIC(12,2);
  v_productividad JSONB;
BEGIN
  SELECT COALESCE(SUM(monto_solicitado), 0)
  INTO v_total_desembolsado
  FROM public.solicitudes_credito
  WHERE estado = 'desembolsado';

  SELECT COUNT(*) INTO v_clientes_activos
  FROM public.perfiles_clientes
  WHERE estado_cliente = 'activo';

  SELECT COUNT(*) INTO v_solicitudes_pendientes
  FROM public.solicitudes_credito
  WHERE estado IN ('enviado', 'recibido_comite', 'en_evaluacion');

  SELECT COUNT(*) INTO v_asesores_activos
  FROM public.asesores_negocio
  WHERE activo = TRUE;

  SELECT COALESCE(SUM(saldo_vencido) / NULLIF(SUM(monto_original), 0) * 100, 0)
  INTO v_morosidad
  FROM public.cartera_vencida;

  SELECT COALESCE(SUM(monto_solicitado), 0)
  INTO v_colocaciones_mes
  FROM public.solicitudes_credito
  WHERE estado = 'desembolsado'
    AND EXTRACT(MONTH FROM updated_at) = EXTRACT(MONTH FROM NOW())
    AND EXTRACT(YEAR FROM updated_at) = EXTRACT(YEAR FROM NOW());

  SELECT COALESCE(AVG(monto_solicitado), 0)
  INTO v_monto_promedio
  FROM public.solicitudes_credito
  WHERE estado = 'desembolsado';

  SELECT jsonb_agg(sub.r ORDER BY sub.desembolsados DESC) INTO v_productividad
  FROM (
    SELECT jsonb_build_object(
      'asesor_id', an.id,
      'codigo', an.codigo_asesor,
      'nombre', u.raw_user_meta_data ->> 'full_name',
      'desembolsados', COUNT(*) FILTER (WHERE sc.estado = 'desembolsado'),
      'pendientes', COUNT(*) FILTER (WHERE sc.estado IN ('enviado', 'recibido_comite', 'en_evaluacion')),
      'monto_total', COALESCE(SUM(sc.monto_solicitado) FILTER (WHERE sc.estado = 'desembolsado'), 0)
    ) AS r
    FROM public.asesores_negocio an
    LEFT JOIN auth.users u ON u.id = an.user_id
    LEFT JOIN public.solicitudes_credito sc ON sc.asesor_id = an.user_id
    WHERE an.activo = TRUE
    GROUP BY an.id, an.codigo_asesor, u.raw_user_meta_data
    LIMIT 10
  ) sub;

  RETURN jsonb_build_object(
    'total_desembolsado', v_total_desembolsado,
    'clientes_activos', v_clientes_activos,
    'solicitudes_pendientes', v_solicitudes_pendientes,
    'asesores_activos', v_asesores_activos,
    'morosidad', v_morosidad,
    'colocaciones_mes', v_colocaciones_mes,
    'monto_promedio', v_monto_promedio,
    'productividad', COALESCE(v_productividad, '[]'::jsonb)
  );
END;
$$;

-- ═══════════════════════════════════════════════
-- get_all_solicitudes: listar todas las solicitudes
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_all_solicitudes(
  p_estado TEXT DEFAULT NULL,
  p_limite INT DEFAULT 100,
  p_offset INT DEFAULT 0
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_total INT;
  v_items JSONB;
BEGIN
  SELECT COUNT(*) INTO v_total
  FROM public.solicitudes_credito sc
  WHERE (p_estado IS NULL OR sc.estado = p_estado);

  SELECT COALESCE(jsonb_agg(sub.r ORDER BY sub.created_at DESC), '[]'::jsonb) INTO v_items
  FROM (
    SELECT jsonb_build_object(
      'id', sc.id,
      'numero_expediente', sc.numero_expediente,
      'nombres', sc.nombres,
      'apellidos', sc.apellidos,
      'documento', sc.documento,
      'monto_solicitado', sc.monto_solicitado,
      'plazo_meses', sc.plazo_meses,
      'estado', sc.estado,
      'tasa_mensual', sc.tasa_mensual,
      'cuota_estimada', sc.cuota_estimada,
      'total_pagar', sc.total_pagar,
      'costo_financiero', sc.costo_financiero,
      'asesor_id', sc.asesor_id,
      'asesor_nombre', an.codigo_asesor,
      'created_at', sc.created_at,
      'updated_at', sc.updated_at
    ) AS r
    FROM public.solicitudes_credito sc
    LEFT JOIN public.asesores_negocio an ON an.user_id = sc.asesor_id
    WHERE (p_estado IS NULL OR sc.estado = p_estado)
    ORDER BY sc.created_at DESC
    LIMIT p_limite OFFSET p_offset
  ) sub;

  RETURN jsonb_build_object('total', v_total, 'items', v_items);
END;
$$;

-- ═══════════════════════════════════════════════
-- get_all_clientes: listar todos los clientes
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_all_clientes(
  p_limite INT DEFAULT 100,
  p_offset INT DEFAULT 0,
  p_busqueda TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_total INT;
  v_items JSONB;
BEGIN
  SELECT COUNT(*) INTO v_total
  FROM public.perfiles_clientes pc
  WHERE (p_busqueda IS NULL OR pc.dni ILIKE '%' || p_busqueda || '%' OR pc.nombres ILIKE '%' || p_busqueda || '%' OR pc.apellidos ILIKE '%' || p_busqueda || '%');

  SELECT COALESCE(jsonb_agg(sub.r ORDER BY pc.created_at DESC), '[]'::jsonb) INTO v_items
  FROM (
    SELECT
      pc.id, pc.dni, pc.nombres, pc.apellidos, pc.estado_cliente,
      pc.puntaje_crediticio, pc.ingreso_mensual_est, pc.deuda_actual,
      pc.tipo_negocio, pc.zona_negocio,
      ca.saldo AS saldo_cuenta,
      COALESCE(sc.count_desembolsos, 0) AS creditos_activos,
      pc.created_at
    FROM public.perfiles_clientes pc
    LEFT JOIN public.cuentas_ahorro ca ON ca.user_id = pc.user_id
    LEFT JOIN (
      SELECT documento, COUNT(*) AS count_desembolsos
      FROM public.solicitudes_credito
      WHERE estado = 'desembolsado'
      GROUP BY documento
    ) sc ON sc.documento = pc.dni
    WHERE (p_busqueda IS NULL OR pc.dni ILIKE '%' || p_busqueda || '%' OR pc.nombres ILIKE '%' || p_busqueda || '%' OR pc.apellidos ILIKE '%' || p_busqueda || '%')
    ORDER BY pc.created_at DESC
    LIMIT p_limite OFFSET p_offset
  ) sub;

  RETURN jsonb_build_object('total', v_total, 'items', v_items);
END;
$$;

-- ═══════════════════════════════════════════════
-- get_all_asesores: listar asesores con métricas
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_all_asesores()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_items JSONB;
BEGIN
  SELECT COALESCE(jsonb_agg(sub.r ORDER BY an.codigo_asesor), '[]'::jsonb) INTO v_items
  FROM (
    SELECT jsonb_build_object(
      'id', an.id,
      'codigo', an.codigo_asesor,
      'nombres', u.raw_user_meta_data ->> 'full_name',
      'email', u.email,
      'agencia_id', an.agencia_id,
      'agencia_nombre', a.nombre,
      'especialidad', an.especialidad,
      'rol', an.rol,
      'activo', an.activo,
      'meta_visitas_mes', an.meta_visitas_mes,
      'meta_creditos_mes', an.meta_creditos_mes,
      'meta_monto_mes', an.meta_monto_mes,
      'visitas_mes_actual', an.visitas_mes_actual,
      'creditos_mes_actual', an.creditos_mes_actual,
      'monto_mes_actual', an.monto_mes_actual,
      'desembolsados_mes', COALESCE(sub2.count_des, 0),
      'pendientes', COALESCE(sub3.count_pen, 0)
    ) AS r
    FROM public.asesores_negocio an
    LEFT JOIN auth.users u ON u.id = an.user_id
    LEFT JOIN public.agencias a ON a.id = an.agencia_id
    LEFT JOIN (
      SELECT asesor_id, COUNT(*) AS count_des
      FROM public.solicitudes_credito
      WHERE estado = 'desembolsado'
        AND EXTRACT(MONTH FROM updated_at) = EXTRACT(MONTH FROM NOW())
        AND EXTRACT(YEAR FROM updated_at) = EXTRACT(YEAR FROM NOW())
      GROUP BY asesor_id
    ) sub2 ON sub2.asesor_id = an.user_id
    LEFT JOIN (
      SELECT asesor_id, COUNT(*) AS count_pen
      FROM public.solicitudes_credito
      WHERE estado IN ('enviado', 'recibido_comite', 'en_evaluacion')
      GROUP BY asesor_id
    ) sub3 ON sub3.asesor_id = an.user_id
  ) sub;

  RETURN jsonb_build_object('items', v_items);
END;
$$;

-- ═══════════════════════════════════════════════
-- get_reporte_mensual: estadísticas por mes
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_reporte_mensual(
  p_anio INT DEFAULT NULL,
  p_mes INT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_anio INT := COALESCE(p_anio, EXTRACT(YEAR FROM NOW())::INT);
  v_mes INT := COALESCE(p_mes, EXTRACT(MONTH FROM NOW())::INT);
  v_result JSONB;
BEGIN
  SELECT jsonb_build_object(
    'total_solicitudes', COUNT(*),
    'desembolsados', COUNT(*) FILTER (WHERE estado = 'desembolsado'),
    'aprobados', COUNT(*) FILTER (WHERE estado IN ('aprobado', 'condicionado')),
    'rechazados', COUNT(*) FILTER (WHERE estado = 'rechazado'),
    'pendientes', COUNT(*) FILTER (WHERE estado IN ('enviado', 'recibido_comite', 'en_evaluacion')),
    'monto_total_desembolsado', COALESCE(SUM(monto_solicitado) FILTER (WHERE estado = 'desembolsado'), 0),
    'promedio_monto', COALESCE(AVG(monto_solicitado) FILTER (WHERE estado = 'desembolsado'), 0)
  ) INTO v_result
  FROM public.solicitudes_credito
  WHERE EXTRACT(MONTH FROM created_at) = v_mes
    AND EXTRACT(YEAR FROM created_at) = v_anio;

  RETURN v_result;
END;
$$;

-- ═══════════════════════════════════════════════
-- get_reporte_agencias: estadísticas por agencia
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_reporte_agencias()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_items JSONB;
BEGIN
  SELECT COALESCE(jsonb_agg(sub.r ORDER BY sub.total_desembolsado DESC), '[]'::jsonb) INTO v_items
  FROM (
    SELECT jsonb_build_object(
      'agencia_id', a.id,
      'agencia_nombre', a.nombre,
      'departamento', a.departamento,
      'total_asesores', COUNT(DISTINCT an.id),
      'total_desembolsado', COALESCE(SUM(sc.monto_solicitado) FILTER (WHERE sc.estado = 'desembolsado'), 0),
      'solicitudes_mes', COUNT(*) FILTER (WHERE EXTRACT(MONTH FROM sc.created_at) = EXTRACT(MONTH FROM NOW()) AND EXTRACT(YEAR FROM sc.created_at) = EXTRACT(YEAR FROM NOW()))
    ) AS r
    FROM public.agencias a
    LEFT JOIN public.asesores_negocio an ON an.agencia_id = a.id
    LEFT JOIN public.solicitudes_credito sc ON sc.asesor_id = an.user_id
    WHERE a.activa = TRUE
    GROUP BY a.id, a.nombre, a.departamento
  ) sub;

  RETURN jsonb_build_object('items', v_items);
END;
$$;

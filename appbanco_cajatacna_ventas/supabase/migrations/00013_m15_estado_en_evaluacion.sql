-- Migration 00013: Renombrar estado en_comite → en_evaluacion
-- según el documento de flujo: ... → recibido_comite → en_evaluacion → decision

-- 1. Migrar datos existentes
UPDATE public.solicitudes_credito SET estado = 'en_evaluacion' WHERE estado = 'en_comite';
UPDATE public.solicitudes_historial SET estado_nuevo = 'en_evaluacion' WHERE estado_nuevo = 'en_comite';
UPDATE public.solicitudes_historial SET estado_anterior = 'en_evaluacion' WHERE estado_anterior = 'en_comite';

-- 2. Actualizar CHECK constraint
ALTER TABLE public.solicitudes_credito
  DROP CONSTRAINT IF EXISTS solicitudes_credito_estado_check;

ALTER TABLE public.solicitudes_credito
  ADD CONSTRAINT solicitudes_credito_estado_check
  CHECK (estado IN ('borrador','pendiente_envio','enviado','recibido_comite','en_evaluacion','aprobado','condicionado','rechazado','desembolsado'));

-- 3. Actualizar vistas que referencian en_comite
DROP VIEW IF EXISTS public.vw_dashboard_asesor;
CREATE VIEW public.vw_dashboard_asesor AS
SELECT
  an.id AS asesor_id,
  an.user_id,
  (SELECT COUNT(*) FROM public.solicitudes_credito sc WHERE sc.asesor_id = an.id AND sc.created_at >= DATE_TRUNC('month', CURRENT_DATE)) AS solicitudes_mes,
  (SELECT COUNT(*) FROM public.solicitudes_credito sc WHERE sc.asesor_id = an.id AND sc.estado IN ('aprobado','condicionado','desembolsado') AND sc.created_at >= DATE_TRUNC('month', CURRENT_DATE)) AS colocaciones_mes,
  (SELECT COALESCE(SUM(sc.monto_solicitado), 0) FROM public.solicitudes_credito sc WHERE sc.asesor_id = an.id AND sc.estado = 'desembolsado' AND sc.created_at >= DATE_TRUNC('month', CURRENT_DATE)) AS monto_colocado_mes,
  (SELECT COUNT(*) FROM public.rutas_planificadas rp WHERE rp.asesor_id = an.id AND rp.fecha_ruta = CURRENT_DATE) AS visitas_hoy_total,
  (SELECT COUNT(*) FROM public.rutas_planificadas rp WHERE rp.asesor_id = an.id AND rp.fecha_ruta = CURRENT_DATE AND rp.estado = 'visitado') AS visitas_hoy_completadas,
  (SELECT COUNT(*) FROM public.rutas_planificadas rp WHERE rp.asesor_id = an.id AND rp.fecha_ruta = CURRENT_DATE AND rp.estado = 'pendiente') AS visitas_hoy_pendientes
FROM public.asesores_negocio an;

-- 4. Actualizar vista de productividad
DROP VIEW IF EXISTS public.vw_productividad_asesores;
CREATE VIEW public.vw_productividad_asesores AS
SELECT
  an.id AS asesor_id,
  an.user_id,
  an.codigo_asesor,
  an.codigo_asesor AS nombre_asesor,
  ag.nombre AS agencia,
  DATE_TRUNC('month', CURRENT_DATE)::DATE AS periodo,
  COALESCE(SUM(CASE WHEN sc.estado IN ('enviado','recibido_comite','en_evaluacion','aprobado','condicionado','desembolsado') THEN 1 ELSE 0 END), 0) AS enviadas,
  COALESCE(SUM(CASE WHEN sc.estado IN ('aprobado','condicionado','desembolsado') THEN 1 ELSE 0 END), 0) AS aprobadas,
  COALESCE(SUM(CASE WHEN sc.estado = 'desembolsado' THEN sc.monto_solicitado ELSE 0 END), 0) AS monto_desembolsado,
  COALESCE(SUM(CASE WHEN sc.estado IN ('aprobado','condicionado','desembolsado') THEN sc.monto_solicitado ELSE 0 END), 0) AS monto_aprobado,
  COALESCE(AVG(CASE WHEN sc.estado IN ('aprobado','condicionado','desembolsado') THEN sc.monto_solicitado ELSE NULL END), 0) AS ticket_promedio,
  (SELECT COUNT(*) FROM public.rutas_planificadas rp WHERE rp.asesor_id = an.id AND rp.fecha_ruta >= DATE_TRUNC('month', CURRENT_DATE)) AS visitas_asignadas,
  (SELECT COUNT(*) FROM public.rutas_planificadas rp WHERE rp.asesor_id = an.id AND rp.fecha_ruta >= DATE_TRUNC('month', CURRENT_DATE) AND rp.estado = 'visitado') AS visitas_realizadas,
  (SELECT COUNT(*) FROM public.fichas_campo fc WHERE fc.asesor_id = an.id AND fc.created_at >= DATE_TRUNC('month', CURRENT_DATE)) AS fichas_levantadas,
  COALESCE(SUM(CASE WHEN sc.estado = 'rechazado' THEN 1 ELSE 0 END), 0) AS rechazadas,
  COUNT(*) FILTER (WHERE sc.estado IS NOT NULL) AS total_enviadas
FROM public.asesores_negocio an
LEFT JOIN public.agencias ag ON ag.id = an.agencia_id
LEFT JOIN public.solicitudes_credito sc ON sc.asesor_id = an.id AND sc.created_at >= DATE_TRUNC('month', CURRENT_DATE)
GROUP BY an.id, an.user_id, an.codigo_asesor, ag.nombre;

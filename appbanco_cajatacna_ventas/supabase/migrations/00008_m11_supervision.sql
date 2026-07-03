-- M11: Reportes y supervisión

-- Rol de asesor (asesor / supervisor / administrador)
ALTER TABLE public.asesores_negocio ADD COLUMN IF NOT EXISTS rol TEXT NOT NULL DEFAULT 'asesor'
  CHECK (rol IN ('asesor', 'supervisor', 'administrador'));

-- Ubicación en tiempo real de asesores (HU-32)
CREATE TABLE IF NOT EXISTS public.ubicaciones_asesores (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id   UUID NOT NULL REFERENCES public.asesores_negocio(id) ON DELETE CASCADE,
  latitud     DOUBLE PRECISION NOT NULL,
  longitud    DOUBLE PRECISION NOT NULL,
  fuente      TEXT DEFAULT 'gps',
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_ua_asesor ON public.ubicaciones_asesores(asesor_id, created_at DESC);

ALTER TABLE public.ubicaciones_asesores ENABLE ROW LEVEL SECURITY;

-- Supervisor ve ubicaciones de su agencia; asesor ve solo la suya
DROP POLICY IF EXISTS "ua_select" ON public.ubicaciones_asesores;
CREATE POLICY "ua_select" ON public.ubicaciones_asesores FOR SELECT USING (
  asesor_id IN (
    SELECT id FROM public.asesores_negocio
    WHERE user_id = auth.uid()
       OR agencia_id IN (SELECT agencia_id FROM public.asesores_negocio WHERE user_id = auth.uid() AND rol IN ('supervisor','administrador'))
  )
);

DROP POLICY IF EXISTS "ua_insert" ON public.ubicaciones_asesores;
CREATE POLICY "ua_insert" ON public.ubicaciones_asesores FOR INSERT WITH CHECK (
  asesor_id IN (SELECT id FROM public.asesores_negocio WHERE user_id = auth.uid())
);

-- Vista de productividad mensual (HU-33)
CREATE OR REPLACE VIEW public.vw_productividad_asesores AS
SELECT
  an.id AS asesor_id,
  an.codigo_asesor,
  an.rol,
  ag.nombre AS agencia_nombre,
  COALESCE(SUM(CASE WHEN sc.estado IN ('enviado','recibido_comite','en_comite','aprobado','condicionado','desembolsado') THEN 1 ELSE 0 END), 0) AS enviadas,
  COALESCE(SUM(CASE WHEN sc.estado IN ('aprobado','condicionado') THEN 1 ELSE 0 END), 0) AS aprobadas,
  COALESCE(SUM(CASE WHEN sc.estado = 'desembolsado' THEN 1 ELSE 0 END), 0) AS desembolsadas,
  COALESCE(SUM(CASE WHEN sc.estado IN ('aprobado','condicionado','desembolsado') THEN sc.monto_solicitado ELSE 0 END), 0) AS monto_total,
  COALESCE(SUM(CASE WHEN sc.estado IN ('aprobado','condicionado','desembolsado') THEN 1 ELSE 0 END), 0) AS total_efectivas,
  COALESCE(SUM(CASE WHEN sc.estado IN ('enviado','recibido_comite','en_comite','aprobado','condicionado','desembolsado') THEN 1 ELSE 0 END), 0) AS total_enviadas
FROM public.asesores_negocio an
JOIN public.agencias ag ON ag.id = an.agencia_id
LEFT JOIN public.solicitudes_credito sc ON sc.asesor_id = an.user_id
  AND sc.created_at >= date_trunc('month', CURRENT_DATE)
  AND sc.created_at < date_trunc('month', CURRENT_DATE) + INTERVAL '1 month'
GROUP BY an.id, an.codigo_asesor, an.rol, ag.nombre
ORDER BY an.codigo_asesor;

-- M9: Estado de solicitudes -- Historial, notas internas y notificaciones

-- Historial de cambios de estado
CREATE TABLE IF NOT EXISTS public.solicitudes_historial (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  solicitud_id  UUID NOT NULL REFERENCES public.solicitudes_credito(id) ON DELETE CASCADE,
  estado_anterior TEXT,
  estado_nuevo    TEXT NOT NULL,
  descripcion     TEXT,
  responsable     TEXT NOT NULL DEFAULT 'Sistema',
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_historial_solicitud ON public.solicitudes_historial(solicitud_id);
CREATE INDEX IF NOT EXISTS idx_historial_created ON public.solicitudes_historial(created_at DESC);

-- Notas internas del asesor
CREATE TABLE IF NOT EXISTS public.solicitudes_notas_internas (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  solicitud_id  UUID NOT NULL REFERENCES public.solicitudes_credito(id) ON DELETE CASCADE,
  asesor_id     UUID NOT NULL,
  contenido     TEXT NOT NULL CHECK (char_length(contenido) <= 500),
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notas_solicitud ON public.solicitudes_notas_internas(solicitud_id);

-- Notificaciones
CREATE TABLE IF NOT EXISTS public.solicitudes_notificaciones (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  solicitud_id  UUID NOT NULL REFERENCES public.solicitudes_credito(id) ON DELETE CASCADE,
  asesor_id     UUID NOT NULL,
  tipo          TEXT NOT NULL DEFAULT 'cambio_estado',
  titulo        TEXT NOT NULL,
  mensaje       TEXT,
  leida         BOOLEAN NOT NULL DEFAULT false,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notificaciones_asesor ON public.solicitudes_notificaciones(asesor_id, leida, created_at DESC);

-- Trigger: auto-generar historial al cambiar estado
CREATE OR REPLACE FUNCTION public.trigger_historial_estado()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.estado IS DISTINCT FROM NEW.estado THEN
    INSERT INTO public.solicitudes_historial (solicitud_id, estado_anterior, estado_nuevo, responsable)
    VALUES (NEW.id, OLD.estado, NEW.estado, 'Sistema');
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_historial_estado ON public.solicitudes_credito;
CREATE TRIGGER trg_historial_estado
  AFTER UPDATE OF estado ON public.solicitudes_credito
  FOR EACH ROW EXECUTE FUNCTION public.trigger_historial_estado();

-- RLS: habilitar en tablas nuevas
ALTER TABLE public.solicitudes_historial ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.solicitudes_notas_internas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.solicitudes_notificaciones ENABLE ROW LEVEL SECURITY;

-- RLS: historial visible solo para el asesor propietario
DROP POLICY IF EXISTS "historial_asesor_select" ON public.solicitudes_historial;
CREATE POLICY "historial_asesor_select" ON public.solicitudes_historial
  FOR SELECT USING (
    solicitud_id IN (SELECT id FROM public.solicitudes_credito WHERE asesor_id = auth.uid())
  );

DROP POLICY IF EXISTS "historial_insert_trigger" ON public.solicitudes_historial;
CREATE POLICY "historial_insert_trigger" ON public.solicitudes_historial
  FOR INSERT WITH CHECK (true);

-- RLS: notas internas
DROP POLICY IF EXISTS "notas_asesor_select" ON public.solicitudes_notas_internas;
CREATE POLICY "notas_asesor_select" ON public.solicitudes_notas_internas
  FOR SELECT USING (
    solicitud_id IN (SELECT id FROM public.solicitudes_credito WHERE asesor_id = auth.uid())
  );

DROP POLICY IF EXISTS "notas_asesor_insert" ON public.solicitudes_notas_internas;
CREATE POLICY "notas_asesor_insert" ON public.solicitudes_notas_internas
  FOR INSERT WITH CHECK (
    asesor_id = auth.uid()
    AND solicitud_id IN (SELECT id FROM public.solicitudes_credito WHERE asesor_id = auth.uid())
  );

DROP POLICY IF EXISTS "notas_asesor_delete" ON public.solicitudes_notas_internas;
CREATE POLICY "notas_asesor_delete" ON public.solicitudes_notas_internas
  FOR DELETE USING (
    asesor_id = auth.uid()
    AND solicitud_id IN (SELECT id FROM public.solicitudes_credito WHERE asesor_id = auth.uid())
  );

-- RLS: notificaciones
DROP POLICY IF EXISTS "notificaciones_asesor_select" ON public.solicitudes_notificaciones;
CREATE POLICY "notificaciones_asesor_select" ON public.solicitudes_notificaciones
  FOR SELECT USING (asesor_id = auth.uid());

DROP POLICY IF EXISTS "notificaciones_asesor_update" ON public.solicitudes_notificaciones;
CREATE POLICY "notificaciones_asesor_update" ON public.solicitudes_notificaciones
  FOR UPDATE USING (asesor_id = auth.uid());

DROP POLICY IF EXISTS "notificaciones_insert_sistema" ON public.solicitudes_notificaciones;
CREATE POLICY "notificaciones_insert_sistema" ON public.solicitudes_notificaciones
  FOR INSERT WITH CHECK (true);

-- Migration 00004: M6 - Documentos de solicitudes + Storage

-- Tabla de documentos por solicitud
CREATE TABLE IF NOT EXISTS public.solicitudes_documentos (
  id                UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
  solicitud_id      UUID            NOT NULL REFERENCES public.solicitudes_credito(id) ON DELETE CASCADE,
  tipo_documento    TEXT            NOT NULL
                      CHECK (tipo_documento IN (
                        'dni_anverso','dni_reverso','foto_negocio',
                        'foto_asesor_cliente','ruc','recibo_servicios',
                        'contrato_arriendo','firma_cliente','otro'
                      )),
  storage_path      TEXT            NOT NULL,
  nombre_original   TEXT,
  tamano_bytes      INTEGER         DEFAULT 0,
  nitidez_score     NUMERIC(5,2)    DEFAULT 0,
  estado            TEXT            NOT NULL DEFAULT 'pendiente'
                      CHECK (estado IN ('pendiente','listo','rechazado')),
  created_at        TIMESTAMPTZ     DEFAULT NOW(),
  CONSTRAINT uq_solicitud_tipo UNIQUE (solicitud_id, tipo_documento)
);

-- Indices
CREATE INDEX IF NOT EXISTS idx_docs_solicitud   ON public.solicitudes_documentos(solicitud_id);
CREATE INDEX IF NOT EXISTS idx_docs_estado      ON public.solicitudes_documentos(estado);

-- RLS
ALTER TABLE public.solicitudes_documentos ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Asesores gestionan documentos" ON public.solicitudes_documentos
  FOR ALL USING (
    solicitud_id IN (SELECT id FROM public.solicitudes_credito WHERE asesor_id = auth.uid())
  );

CREATE POLICY "Admin full documentos" ON public.solicitudes_documentos
  FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- Storage bucket para documentos (creado via API, este es el placeholder SQL)
-- El bucket se crea desde el dashboard o via API
-- Nombre: documentos-solicitudes
-- Público: false

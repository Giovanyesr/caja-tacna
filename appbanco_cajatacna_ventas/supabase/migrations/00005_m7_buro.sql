-- Migration 00005: M7 - Consultas a buró y listas de restricción

-- Consultas a centrales de riesgo
CREATE TABLE IF NOT EXISTS public.consultas_buro (
  id                UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id         UUID            NOT NULL REFERENCES auth.users(id),
  cliente_user_id   UUID            REFERENCES auth.users(id),
  documento         TEXT            NOT NULL,
  nombre_cliente    TEXT,

  -- Resultado simulado de buró
  calificacion_sbs  TEXT            CHECK (calificacion_sbs IN ('A','B','C','D','E','Sin Historial')),
  entidades_deuda   INTEGER         DEFAULT 0,
  deuda_total       NUMERIC(12,2)   DEFAULT 0,
  mayor_deuda       NUMERIC(12,2)   DEFAULT 0,
  dias_mayor_mora   INTEGER         DEFAULT 0,
  interpretacion    TEXT,

  -- Lista negra
  en_lista_negra    BOOLEAN         NOT NULL DEFAULT FALSE,
  motivo_bloqueo    TEXT,

  -- Firma de consentimiento
  firma_path        TEXT,
  consentimiento_ok BOOLEAN         DEFAULT FALSE,

  created_at        TIMESTAMPTZ     DEFAULT NOW()
);

-- Índices
CREATE INDEX IF NOT EXISTS idx_buro_asesor    ON public.consultas_buro(asesor_id);
CREATE INDEX IF NOT EXISTS idx_buro_doc       ON public.consultas_buro(documento);
CREATE INDEX IF NOT EXISTS idx_buro_cliente   ON public.consultas_buro(cliente_user_id, created_at DESC);

-- RLS
ALTER TABLE public.consultas_buro ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Asesores gestionan consultas" ON public.consultas_buro
  FOR ALL USING (asesor_id = auth.uid());

CREATE POLICY "Admin full buro" ON public.consultas_buro
  FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

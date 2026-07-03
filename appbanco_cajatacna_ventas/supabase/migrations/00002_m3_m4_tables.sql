-- Migration 00002: M3 (Ficha ampliada) + M4 (Pre-evaluacion y campanas)
-- Nuevas tablas: alertas_cartera, campanas_activas, clientes_desertores
-- Nuevas columnas: fichas_campo (direccion, referencia, patrimonio, activos, pasivos)

-- ═══════════════════════════════════════════════
-- M3: Columnas adicionales en fichas_campo
-- ═══════════════════════════════════════════════
ALTER TABLE public.fichas_campo
  ADD COLUMN IF NOT EXISTS direccion    TEXT,
  ADD COLUMN IF NOT EXISTS referencia   TEXT,
  ADD COLUMN IF NOT EXISTS tipo_cliente TEXT
    CHECK (tipo_cliente IN ('nuevo','regular','premium','vip')),
  ADD COLUMN IF NOT EXISTS patrimonio   NUMERIC(12,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS activos      NUMERIC(12,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS pasivos      NUMERIC(12,2) DEFAULT 0;

-- ═══════════════════════════════════════════════
-- M3: Alertas de cartera (RF-35, RF-36)
-- ═══════════════════════════════════════════════
CREATE TABLE IF NOT EXISTS public.alertas_cartera (
  id                UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id         UUID            NOT NULL REFERENCES auth.users(id),
  cliente_user_id   UUID            REFERENCES auth.users(id),
  tipo_alerta       TEXT            NOT NULL
                      CHECK (tipo_alerta IN (
                        'primer_dia_mora','mora_30','mora_60',
                        'pago_parcial','pago_total','caida_score',
                        'vencimiento_oferta','nuevo_prospecto'
                      )),
  mensaje           TEXT            NOT NULL,
  nivel             TEXT            NOT NULL DEFAULT 'info'
                      CHECK (nivel IN ('info','warning','danger')),
  leida             BOOLEAN         NOT NULL DEFAULT FALSE,
  metadata          JSONB,
  created_at        TIMESTAMPTZ     DEFAULT NOW()
);

-- ═══════════════════════════════════════════════
-- M4: Campanas activas (RF-40, RF-41)
-- ═══════════════════════════════════════════════
CREATE TABLE IF NOT EXISTS public.campanas_activas (
  id                UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id         UUID            NOT NULL REFERENCES auth.users(id),
  cliente_user_id   UUID            REFERENCES auth.users(id),
  tipo_campana      TEXT            NOT NULL
                      CHECK (tipo_campana IN ('renovacion','ampliacion','producto_paralelo')),
  monto_ofertado    NUMERIC(12,2)   NOT NULL DEFAULT 0,
  producto          TEXT,
  tasa_ofertada     NUMERIC(6,4),
  activa            BOOLEAN         NOT NULL DEFAULT TRUE,
  fecha_vencimiento DATE            NOT NULL,
  gestionada        BOOLEAN         DEFAULT FALSE,
  observaciones     TEXT,
  created_at        TIMESTAMPTZ     DEFAULT NOW()
);

-- ═══════════════════════════════════════════════
-- M4: Clientes desertores (RF-42)
-- ═══════════════════════════════════════════════
CREATE TABLE IF NOT EXISTS public.clientes_desertores (
  id                    UUID          PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id             UUID          NOT NULL REFERENCES auth.users(id),
  cliente_user_id       UUID          REFERENCES auth.users(id),
  prospecto_nombre      TEXT,
  prospecto_dni         TEXT,
  motivo_desercion      TEXT          NOT NULL
                          CHECK (motivo_desercion IN (
                            'mejor_tasa','mejor_plazo','mala_atencion',
                            'tramite_demorado','requisitos_exigentes',
                            'cambio_domicilio','cierre_negocio','otro'
                          )),
  institucion_migro     TEXT,
  probabilidad_retorno  TEXT          NOT NULL DEFAULT 'baja'
                          CHECK (probabilidad_retorno IN ('alta','media','baja')),
  observaciones         TEXT,
  created_at            TIMESTAMPTZ   DEFAULT NOW()
);

-- ═══════════════════════════════════════════════
-- Indices
-- ═══════════════════════════════════════════════
CREATE INDEX IF NOT EXISTS idx_alertas_asesor     ON public.alertas_cartera(asesor_id, leida);
CREATE INDEX IF NOT EXISTS idx_alertas_created    ON public.alertas_cartera(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_campanas_asesor    ON public.campanas_activas(asesor_id, activa);
CREATE INDEX IF NOT EXISTS idx_campanas_vencimiento ON public.campanas_activas(fecha_vencimiento);
CREATE INDEX IF NOT EXISTS idx_desertores_asesor  ON public.clientes_desertores(asesor_id);

-- ═══════════════════════════════════════════════
-- RLS
-- ═══════════════════════════════════════════════
ALTER TABLE public.alertas_cartera      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.campanas_activas     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clientes_desertores  ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Alertas del asesor" ON public.alertas_cartera
  FOR ALL USING (asesor_id = auth.uid());

CREATE POLICY "Campanas del asesor" ON public.campanas_activas
  FOR ALL USING (asesor_id = auth.uid());

CREATE POLICY "Desertores del asesor" ON public.clientes_desertores
  FOR ALL USING (asesor_id = auth.uid());

CREATE POLICY "Admin full alertas" ON public.alertas_cartera
  FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

CREATE POLICY "Admin full campanas" ON public.campanas_activas
  FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

CREATE POLICY "Admin full desertores" ON public.clientes_desertores
  FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

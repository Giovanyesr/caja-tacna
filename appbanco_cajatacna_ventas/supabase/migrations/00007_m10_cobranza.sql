-- M10: Recuperación de cartera vencida

-- Cartera vencida diaria
CREATE TABLE IF NOT EXISTS public.cartera_vencida (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id         UUID NOT NULL,
  cliente_id        UUID NOT NULL REFERENCES public.perfiles_clientes(id),
  credito_id        TEXT,
  nombre_cliente    TEXT NOT NULL,
  documento         TEXT,
  monto_original    NUMERIC(12,2) NOT NULL DEFAULT 0,
  saldo_vencido     NUMERIC(12,2) NOT NULL DEFAULT 0,
  dias_mora         INTEGER NOT NULL DEFAULT 0,
  fecha_ultimo_pago TIMESTAMPTZ,
  fecha_vencimiento TIMESTAMPTZ,
  telefono          TEXT,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_cv_asesor ON public.cartera_vencida(asesor_id, dias_mora DESC);

-- Gestiones de cobranza
CREATE TABLE IF NOT EXISTS public.gestiones_cobranza (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cartera_id          UUID NOT NULL REFERENCES public.cartera_vencida(id) ON DELETE CASCADE,
  asesor_id           UUID NOT NULL,
  tipo_gestion        TEXT NOT NULL CHECK (tipo_gestion IN ('visita','llamada','mensaje')),
  resultado           TEXT NOT NULL CHECK (resultado IN ('compromiso_pago','pago_parcial','sin_contacto','se_niega_pagar')),
  monto_pagado        NUMERIC(12,2) DEFAULT 0,
  fecha_compromiso    DATE,
  monto_comprometido  NUMERIC(12,2) DEFAULT 0,
  observaciones       TEXT,
  latitud             DOUBLE PRECISION,
  longitud            DOUBLE PRECISION,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_gc_cartera ON public.gestiones_cobranza(cartera_id);

-- Alertas de compromiso
CREATE TABLE IF NOT EXISTS public.alertas_compromiso (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  gestion_id          UUID NOT NULL REFERENCES public.gestiones_cobranza(id) ON DELETE CASCADE,
  asesor_id           UUID NOT NULL,
  cliente_nombre      TEXT NOT NULL,
  monto_comprometido  NUMERIC(12,2) NOT NULL DEFAULT 0,
  fecha_compromiso    DATE NOT NULL,
  notificada          BOOLEAN NOT NULL DEFAULT false,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_ac_asesor_fecha ON public.alertas_compromiso(asesor_id, fecha_compromiso);

ALTER TABLE public.cartera_vencida ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gestiones_cobranza ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.alertas_compromiso ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "cv_asesor_select" ON public.cartera_vencida;
CREATE POLICY "cv_asesor_select" ON public.cartera_vencida FOR SELECT USING (asesor_id = auth.uid());
DROP POLICY IF EXISTS "cv_asesor_update" ON public.cartera_vencida;
CREATE POLICY "cv_asesor_update" ON public.cartera_vencida FOR UPDATE USING (asesor_id = auth.uid());

DROP POLICY IF EXISTS "gc_asesor_select" ON public.gestiones_cobranza;
CREATE POLICY "gc_asesor_select" ON public.gestiones_cobranza
  FOR SELECT USING (cartera_id IN (SELECT id FROM public.cartera_vencida WHERE asesor_id = auth.uid()));
DROP POLICY IF EXISTS "gc_asesor_insert" ON public.gestiones_cobranza;
CREATE POLICY "gc_asesor_insert" ON public.gestiones_cobranza
  FOR INSERT WITH CHECK (asesor_id = auth.uid());
DROP POLICY IF EXISTS "gc_asesor_update" ON public.gestiones_cobranza;
CREATE POLICY "gc_asesor_update" ON public.gestiones_cobranza
  FOR UPDATE USING (asesor_id = auth.uid());

DROP POLICY IF EXISTS "ac_asesor_select" ON public.alertas_compromiso;
CREATE POLICY "ac_asesor_select" ON public.alertas_compromiso FOR SELECT USING (asesor_id = auth.uid());
DROP POLICY IF EXISTS "ac_asesor_update" ON public.alertas_compromiso;
CREATE POLICY "ac_asesor_update" ON public.alertas_compromiso FOR UPDATE USING (asesor_id = auth.uid());

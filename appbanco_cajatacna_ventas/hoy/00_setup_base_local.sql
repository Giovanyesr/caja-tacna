-- ============================================================
-- SCRIPT 00 — Setup Base LOCAL (pgAdmin / PostgreSQL)
-- App Móvil Fuerza de Ventas · v1.0
-- ============================================================
-- EJECUTAR: 1ro de 5
-- TIEMPO ESTIMADO: < 3 segundos
-- DONDE: pgAdmin 4 → Query Tool sobre DB: bd_appmovil_fventas
-- ============================================================
-- DIFERENCIA vs Supabase:
--   • NO usa auth.users → usa tabla propia: usuarios_mock
--   • NO tiene RLS → control de acceso en la app
--   • Ideal para pruebas locales y demos sin internet
-- ============================================================
-- QUÉ CREA:
--   usuarios_mock        → reemplaza auth.users de Supabase
--   cuentas              → M2 Cuentas
--   transacciones        → M3 Transacciones
--   pagos                → M4 Pagos
--   solicitudes_prestamo → M5 Préstamos
--   cuentas_ahorro       → M6 Ahorro
-- ============================================================

-- ── 0. Limpieza segura (orden inverso a FK) ───────────────
DROP TABLE IF EXISTS public.solicitudes_prestamo CASCADE;
DROP TABLE IF EXISTS public.cuentas_ahorro        CASCADE;
DROP TABLE IF EXISTS public.pagos                 CASCADE;
DROP TABLE IF EXISTS public.transacciones         CASCADE;
DROP TABLE IF EXISTS public.cuentas               CASCADE;
DROP TABLE IF EXISTS public.usuarios_mock         CASCADE;

-- ── 1. usuarios_mock (reemplaza auth.users) ───────────────
-- En Supabase la autenticación la maneja Supabase Auth.
-- En local, esta tabla simula los usuarios registrados.
CREATE TABLE public.usuarios_mock (
  id             UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  email          TEXT        NOT NULL UNIQUE,
  nombre         TEXT        NOT NULL,
  apellido       TEXT        NOT NULL,
  password_hash  TEXT        NOT NULL DEFAULT 'demo_hash',
  rol            TEXT        NOT NULL DEFAULT 'cliente'
                             CHECK (rol IN ('cliente','asesor','admin')),
  activo         BOOLEAN     NOT NULL DEFAULT TRUE,
  created_at     TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE public.usuarios_mock IS
  'Reemplaza auth.users de Supabase para entorno local/pgAdmin.
   Roles: cliente (portal), asesor (app móvil FV), admin (backoffice).';

-- ── 2. cuentas ────────────────────────────────────────────
CREATE TABLE public.cuentas (
  id             UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id        UUID        NOT NULL REFERENCES public.usuarios_mock(id) ON DELETE CASCADE,
  tipo           TEXT        NOT NULL CHECK (tipo IN ('corriente','ahorro')),
  numero_cuenta  TEXT        NOT NULL UNIQUE,
  saldo          NUMERIC(12,2) NOT NULL DEFAULT 0,
  moneda         TEXT        NOT NULL DEFAULT 'PEN',
  created_at     TIMESTAMPTZ DEFAULT NOW()
);

-- ── 3. transacciones ──────────────────────────────────────
CREATE TABLE public.transacciones (
  id             UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id        UUID        NOT NULL REFERENCES public.usuarios_mock(id) ON DELETE CASCADE,
  cuenta_id      UUID        REFERENCES public.cuentas(id) ON DELETE SET NULL,
  tipo           TEXT        NOT NULL CHECK (tipo IN ('debito','credito')),
  descripcion    TEXT        NOT NULL,
  monto          NUMERIC(12,2) NOT NULL,
  fecha          TIMESTAMPTZ DEFAULT NOW()
);

-- ── 4. pagos ──────────────────────────────────────────────
CREATE TABLE public.pagos (
  id               UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id          UUID        NOT NULL REFERENCES public.usuarios_mock(id) ON DELETE CASCADE,
  servicio         TEXT        NOT NULL CHECK (servicio IN ('agua','luz','cable','telefono','gas')),
  numero_contrato  TEXT        NOT NULL,
  monto            NUMERIC(10,2) NOT NULL,
  estado           TEXT        NOT NULL DEFAULT 'completado',
  fecha            TIMESTAMPTZ DEFAULT NOW()
);

-- ── 5. solicitudes_prestamo ───────────────────────────────
CREATE TABLE public.solicitudes_prestamo (
  id             UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id        UUID        NOT NULL REFERENCES public.usuarios_mock(id) ON DELETE CASCADE,
  monto          NUMERIC(12,2) NOT NULL,
  plazo_meses    INTEGER     NOT NULL,
  tasa_anual     NUMERIC(5,2) NOT NULL,
  cuota_mensual  NUMERIC(10,2) NOT NULL,
  proposito      TEXT,
  estado         TEXT        NOT NULL DEFAULT 'pendiente'
                             CHECK (estado IN ('pendiente','aprobado','rechazado','desembolsado')),
  created_at     TIMESTAMPTZ DEFAULT NOW()
);

-- ── 6. cuentas_ahorro ─────────────────────────────────────
CREATE TABLE public.cuentas_ahorro (
  id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID        NOT NULL REFERENCES public.usuarios_mock(id) ON DELETE CASCADE,
  saldo           NUMERIC(12,2) NOT NULL DEFAULT 0,
  meta_ahorro     NUMERIC(12,2) NOT NULL DEFAULT 10000,
  tasa_interes    NUMERIC(5,2) NOT NULL DEFAULT 3.5,
  fecha_apertura  DATE        DEFAULT CURRENT_DATE
);

-- ── Índices de rendimiento ────────────────────────────────
CREATE INDEX idx_cuentas_user        ON public.cuentas(user_id);
CREATE INDEX idx_transacciones_user  ON public.transacciones(user_id);
CREATE INDEX idx_transacciones_fecha ON public.transacciones(fecha);
CREATE INDEX idx_pagos_user          ON public.pagos(user_id);
CREATE INDEX idx_solicitudes_user    ON public.solicitudes_prestamo(user_id);
CREATE INDEX idx_solicitudes_estado  ON public.solicitudes_prestamo(estado);

-- ── Verificación ──────────────────────────────────────────
SELECT
  table_name,
  (SELECT COUNT(*) FROM information_schema.columns c
   WHERE c.table_name = t.table_name AND c.table_schema = 'public') AS columnas
FROM information_schema.tables t
WHERE table_schema = 'public'
  AND table_name IN (
    'usuarios_mock','cuentas','transacciones',
    'pagos','solicitudes_prestamo','cuentas_ahorro'
  )
ORDER BY table_name;

-- ============================================================
-- FIN — 00_setup_base_local.sql · v1.0
-- BD: bd_appmovil_fventas
-- Siguiente: ejecutar 01_scoring_tablas_funciones_local.sql
-- ============================================================

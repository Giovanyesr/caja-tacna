-- ============================================================
-- SCRIPT 02 — Agencias y Asesores (LOCAL)
-- App Móvil Fuerza de Ventas · v1.0
-- ============================================================
-- EJECUTAR: 3ro de 5  (después de 01_scoring_tablas_funciones_local.sql)
-- TIEMPO ESTIMADO: < 3 segundos
-- DONDE: pgAdmin 4 → Query Tool sobre DB: bd_appmovil_fventas
-- ============================================================
-- QUÉ CREA:
--   agencias         → sucursales y puntos de atención
--   asesores_negocio → asesores con referencia a usuarios_mock
--   metas_asesores   → metas mensuales por asesor
--   rutas_planificadas → rutas de visita del día
-- ============================================================
-- CORRECCIÓN vs versión Supabase:
--   asesores_negocio ahora referencia usuarios_mock(id)
--   mediante columna user_id → los asesores SÍ pueden hacer login
-- ============================================================

-- ── Limpieza segura ───────────────────────────────────────
DROP TABLE IF EXISTS public.rutas_planificadas CASCADE;
DROP TABLE IF EXISTS public.metas_asesores     CASCADE;
DROP TABLE IF EXISTS public.asesores_negocio   CASCADE;
DROP TABLE IF EXISTS public.agencias           CASCADE;

-- ── 1. agencias ───────────────────────────────────────────
CREATE TABLE public.agencias (
  id                UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  codigo            TEXT        NOT NULL UNIQUE,  -- ej: 'HYO-01'
  nombre            TEXT        NOT NULL,
  tipo              TEXT        NOT NULL DEFAULT 'agencia'
                                CHECK (tipo IN ('agencia','oficina_especial','ventanilla')),

  -- Ubicación
  departamento      TEXT        NOT NULL DEFAULT 'Junín',
  provincia         TEXT        NOT NULL DEFAULT 'Huancayo',
  distrito          TEXT        NOT NULL,
  direccion         TEXT,
  latitud           NUMERIC(10,7),
  longitud          NUMERIC(10,7),

  -- Operación
  activa            BOOLEAN     NOT NULL DEFAULT TRUE,
  gerente_nombre    TEXT,
  telefono          TEXT,
  created_at        TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE public.agencias IS
  'Red de agencias y puntos de atención de la institución.
   Referencia para asignar asesores a una zona geográfica.';

-- ── 2. asesores_negocio ───────────────────────────────────
CREATE TABLE public.asesores_negocio (
  id                UUID        PRIMARY KEY DEFAULT gen_random_uuid(),

  -- Vinculación al sistema de login
  user_id           UUID        NOT NULL REFERENCES public.usuarios_mock(id) ON DELETE CASCADE,
  agencia_id        UUID        NOT NULL REFERENCES public.agencias(id),

  -- Datos del asesor
  codigo_asesor     TEXT        NOT NULL UNIQUE,  -- ej: 'ASE-042'
  especialidad      TEXT        DEFAULT 'microempresa'
                                CHECK (especialidad IN (
                                  'microempresa','pequena_empresa',
                                  'agropecuario','consumo','hipotecario'
                                )),
  zona_asignada     TEXT,       -- descripción de su zona (barrios, distritos)
  activo            BOOLEAN     NOT NULL DEFAULT TRUE,

  -- Metas vigentes (se actualizan mensualmente)
  meta_visitas_mes  INTEGER     DEFAULT 80,
  meta_creditos_mes INTEGER     DEFAULT 25,
  meta_monto_mes    NUMERIC(12,2) DEFAULT 150000,

  -- Métricas acumuladas (se actualizan con triggers o jobs)
  visitas_mes_actual   INTEGER  DEFAULT 0,
  creditos_mes_actual  INTEGER  DEFAULT 0,
  monto_mes_actual     NUMERIC(12,2) DEFAULT 0,

  created_at        TIMESTAMPTZ DEFAULT NOW(),

  CONSTRAINT uq_asesores_user UNIQUE (user_id)
);

COMMENT ON TABLE public.asesores_negocio IS
  'Perfil del asesor de negocios (oficial de crédito).
   user_id vincula con usuarios_mock para autenticación en la app.
   Un asesor puede tener rol "asesor" o "admin" en usuarios_mock.';

-- ── 3. metas_asesores ────────────────────────────────────
-- Histórico de metas por asesor y mes
CREATE TABLE public.metas_asesores (
  id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id       UUID        NOT NULL REFERENCES public.asesores_negocio(id),
  periodo         TEXT        NOT NULL,  -- 'YYYY-MM'

  -- Metas planificadas
  meta_visitas    INTEGER     DEFAULT 80,
  meta_creditos   INTEGER     DEFAULT 25,
  meta_monto      NUMERIC(12,2) DEFAULT 150000,

  -- Logros reales
  real_visitas    INTEGER     DEFAULT 0,
  real_creditos   INTEGER     DEFAULT 0,
  real_monto      NUMERIC(12,2) DEFAULT 0,

  -- KPIs calculados
  pct_visitas     NUMERIC(5,2) GENERATED ALWAYS AS (
    CASE WHEN meta_visitas = 0 THEN 0
         ELSE ROUND(real_visitas * 100.0 / meta_visitas, 2)
    END
  ) STORED,
  pct_creditos    NUMERIC(5,2) GENERATED ALWAYS AS (
    CASE WHEN meta_creditos = 0 THEN 0
         ELSE ROUND(real_creditos * 100.0 / meta_creditos, 2)
    END
  ) STORED,
  pct_monto       NUMERIC(5,2) GENERATED ALWAYS AS (
    CASE WHEN meta_monto = 0 THEN 0
         ELSE ROUND(real_monto * 100.0 / meta_monto, 2)
    END
  ) STORED,

  created_at      TIMESTAMPTZ DEFAULT NOW(),

  CONSTRAINT uq_metas_asesor_periodo UNIQUE (asesor_id, periodo)
);

-- ── 4. rutas_planificadas ────────────────────────────────
-- Planificación diaria de visitas (vista en la app al iniciar el día)
CREATE TABLE public.rutas_planificadas (
  id               UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id        UUID        NOT NULL REFERENCES public.asesores_negocio(id),
  fecha_ruta       DATE        NOT NULL DEFAULT CURRENT_DATE,

  -- Cliente a visitar
  cliente_user_id  UUID        REFERENCES public.usuarios_mock(id),
  prospecto_nombre TEXT,        -- si es nuevo prospecto
  prospecto_dir    TEXT,

  -- Geolocalización del cliente
  latitud_cliente  NUMERIC(10,7),
  longitud_cliente NUMERIC(10,7),
  referencia_dir   TEXT,

  -- Tipo de visita planificada
  tipo_visita      TEXT        NOT NULL DEFAULT 'renovacion'
                               CHECK (tipo_visita IN (
                                 'renovacion','prospeccion',
                                 'seguimiento','cobranza'
                               )),
  monto_estimado   NUMERIC(12,2) DEFAULT 0,
  hora_sugerida    TIME,

  -- Estado
  estado           TEXT        NOT NULL DEFAULT 'pendiente'
                               CHECK (estado IN (
                                 'pendiente','en_ruta',
                                 'visitado','reagendar','cancelado'
                               )),
  ficha_generada_id UUID       REFERENCES public.fichas_campo(id),

  -- Carga automática (referencia al video: "carga diaria automática")
  cargado_automatico BOOLEAN   DEFAULT TRUE,
  cargado_at         TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE public.rutas_planificadas IS
  'Lista de clientes para visitar cada día.
   Equivale a la "lista de clientes para renovación" que el asesor
   revisa al encender la tablet (según workflow del video de referencia).
   Se pobla automáticamente desde vw_renovaciones_pendientes cada mañana.';

-- ── Índices ───────────────────────────────────────────────
CREATE INDEX idx_asesores_agencia   ON public.asesores_negocio(agencia_id);
CREATE INDEX idx_asesores_user      ON public.asesores_negocio(user_id);
CREATE INDEX idx_metas_asesor       ON public.metas_asesores(asesor_id, periodo);
CREATE INDEX idx_rutas_asesor_fecha ON public.rutas_planificadas(asesor_id, fecha_ruta);
CREATE INDEX idx_rutas_estado       ON public.rutas_planificadas(estado);

-- ── Vista: Dashboard del asesor ───────────────────────────
CREATE OR REPLACE VIEW public.vw_dashboard_asesor AS
SELECT
  an.id              AS asesor_id,
  an.codigo_asesor,
  um.nombre || ' ' || um.apellido  AS asesor_nombre,
  ag.nombre          AS agencia,
  an.especialidad,
  an.zona_asignada,

  -- Metas del mes
  an.meta_visitas_mes,
  an.meta_creditos_mes,
  an.meta_monto_mes,

  -- Avance del mes
  an.visitas_mes_actual,
  an.creditos_mes_actual,
  an.monto_mes_actual,

  -- % cumplimiento
  ROUND(an.visitas_mes_actual * 100.0 / NULLIF(an.meta_visitas_mes, 0), 1)
    AS pct_visitas,
  ROUND(an.creditos_mes_actual * 100.0 / NULLIF(an.meta_creditos_mes, 0), 1)
    AS pct_creditos,
  ROUND(an.monto_mes_actual * 100.0 / NULLIF(an.meta_monto_mes, 0), 1)
    AS pct_monto,

  -- Ruta de hoy
  (SELECT COUNT(*) FROM public.rutas_planificadas rp
   WHERE rp.asesor_id = an.id AND rp.fecha_ruta = CURRENT_DATE)
    AS visitas_hoy_total,
  (SELECT COUNT(*) FROM public.rutas_planificadas rp
   WHERE rp.asesor_id = an.id AND rp.fecha_ruta = CURRENT_DATE
     AND rp.estado = 'visitado')
    AS visitas_hoy_completadas,
  (SELECT COUNT(*) FROM public.rutas_planificadas rp
   WHERE rp.asesor_id = an.id AND rp.fecha_ruta = CURRENT_DATE
     AND rp.estado = 'pendiente')
    AS visitas_hoy_pendientes

FROM public.asesores_negocio an
JOIN public.usuarios_mock um ON um.id = an.user_id
JOIN public.agencias ag      ON ag.id = an.agencia_id
WHERE an.activo = TRUE;

-- ── Verificación ──────────────────────────────────────────
SELECT table_name, 'OK' AS estado
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN (
    'agencias','asesores_negocio',
    'metas_asesores','rutas_planificadas'
  )
ORDER BY table_name;

-- ============================================================
-- FIN — 02_agencias_asesores_local.sql · v1.0
-- Siguiente: ejecutar 03_seed_demo_local.sql
-- ============================================================

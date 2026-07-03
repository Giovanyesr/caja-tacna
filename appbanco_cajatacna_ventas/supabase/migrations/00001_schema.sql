-- Migration 00001: Core Schema for Fuerza de Ventas
-- Adaptado de scripts locales para usar auth.users de Supabase

-- ═══════════════════════════════════════════════
-- TABLAS PRINCIPALES
-- ═══════════════════════════════════════════════

-- 1. agencias
CREATE TABLE public.agencias (
  id                UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  codigo            TEXT        NOT NULL UNIQUE,
  nombre            TEXT        NOT NULL,
  tipo              TEXT        NOT NULL DEFAULT 'agencia'
                      CHECK (tipo IN ('agencia','oficina_especial','ventanilla')),
  departamento      TEXT        NOT NULL DEFAULT 'Junín',
  provincia         TEXT        NOT NULL DEFAULT 'Huancayo',
  distrito          TEXT        NOT NULL,
  direccion         TEXT,
  latitud           NUMERIC(10,7),
  longitud          NUMERIC(10,7),
  activa            BOOLEAN     NOT NULL DEFAULT TRUE,
  gerente_nombre    TEXT,
  telefono          TEXT,
  created_at        TIMESTAMPTZ DEFAULT NOW()
);

-- 2. asesores_negocio
CREATE TABLE public.asesores_negocio (
  id                UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  agencia_id        UUID        NOT NULL REFERENCES public.agencias(id),
  codigo_asesor     TEXT        NOT NULL UNIQUE,
  especialidad      TEXT        DEFAULT 'microempresa'
                      CHECK (especialidad IN ('microempresa','pequena_empresa','agropecuario','consumo','hipotecario')),
  zona_asignada     TEXT,
  activo            BOOLEAN     NOT NULL DEFAULT TRUE,
  meta_visitas_mes  INTEGER     DEFAULT 80,
  meta_creditos_mes INTEGER     DEFAULT 25,
  meta_monto_mes    NUMERIC(12,2) DEFAULT 150000,
  visitas_mes_actual   INTEGER  DEFAULT 0,
  creditos_mes_actual  INTEGER  DEFAULT 0,
  monto_mes_actual     NUMERIC(12,2) DEFAULT 0,
  created_at        TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT uq_asesores_user UNIQUE (user_id)
);

-- 3. perfiles_clientes (datos socioeconómicos del cliente)
CREATE TABLE public.perfiles_clientes (
  id                    UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id               UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  nombres               TEXT        NOT NULL DEFAULT '',
  apellidos             TEXT        NOT NULL DEFAULT '',
  dni                   TEXT        UNIQUE,
  fecha_nacimiento      DATE,
  genero                TEXT        CHECK (genero IN ('M','F','otro')),
  tipo_negocio          TEXT,
  antiguedad_negocio    INTEGER      DEFAULT 0,
  local_propio          BOOLEAN      DEFAULT FALSE,
  zona_negocio          TEXT         CHECK (zona_negocio IN ('urbano','periurbano','rural')),
  ingreso_mensual_est   NUMERIC(10,2) DEFAULT 0,
  gasto_mensual_est     NUMERIC(10,2) DEFAULT 0,
  deuda_actual          NUMERIC(12,2) DEFAULT 0,
  entidades_deuda       INTEGER       DEFAULT 0,
  estado_cliente        TEXT        NOT NULL DEFAULT 'prospecto'
                            CHECK (estado_cliente IN ('prospecto','activo','moroso','castigado','retirado')),
  puntaje_crediticio    NUMERIC(5,2) DEFAULT 0,
  created_at            TIMESTAMPTZ DEFAULT NOW(),
  updated_at            TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT uq_perfiles_user UNIQUE (user_id)
);

-- 4. movimientos_mensuales
CREATE TABLE public.movimientos_mensuales (
  id                UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  periodo           TEXT        NOT NULL,
  total_creditos    NUMERIC(12,2) DEFAULT 0,
  total_debitos     NUMERIC(12,2) DEFAULT 0,
  saldo_promedio    NUMERIC(12,2) DEFAULT 0,
  num_transacciones INTEGER       DEFAULT 0,
  num_pagos_puntual INTEGER       DEFAULT 0,
  num_pagos_tardio  INTEGER       DEFAULT 0,
  created_at        TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT uq_mov_user_periodo UNIQUE (user_id, periodo)
);

-- 5. features_scoring
CREATE TABLE public.features_scoring (
  id                        UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id                   UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  promedio_saldo_3m         NUMERIC(12,2) DEFAULT 0,
  variabilidad_saldo        NUMERIC(8,4)  DEFAULT 0,
  ratio_credito_debito      NUMERIC(8,4)  DEFAULT 0,
  frecuencia_transacciones  NUMERIC(6,2)  DEFAULT 0,
  porcentaje_pagos_puntual  NUMERIC(5,2)  DEFAULT 0,
  ratio_deuda_ingreso       NUMERIC(8,4)  DEFAULT 0,
  capacidad_pago            NUMERIC(10,2) DEFAULT 0,
  antiguedad_meses          INTEGER       DEFAULT 0,
  calculado_at              TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT uq_features_user UNIQUE (user_id)
);

-- 6. scores_transaccionales
CREATE TABLE public.scores_transaccionales (
  id                UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  score             NUMERIC(5,2) NOT NULL DEFAULT 0,
  segmento          TEXT         NOT NULL DEFAULT 'C'
                      CHECK (segmento IN ('A','B','C','D','E')),
  recomendacion     TEXT         NOT NULL DEFAULT 'evaluar_presencial',
  monto_max_sugerido NUMERIC(12,2) DEFAULT 0,
  modelo_version    TEXT         DEFAULT 'v1.0_reglas',
  calculado_at      TIMESTAMPTZ  DEFAULT NOW(),
  CONSTRAINT uq_score_user UNIQUE (user_id)
);

-- 7. fichas_campo (registro de visita del asesor)
CREATE TABLE public.fichas_campo (
  id                  UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id           UUID        NOT NULL REFERENCES auth.users(id),
  cliente_user_id     UUID        REFERENCES auth.users(id),
  prospecto_nombre    TEXT,
  prospecto_dni       TEXT,
  prospecto_telefono  TEXT,
  latitud             NUMERIC(10,7),
  longitud            NUMERIC(10,7),
  distrito            TEXT,
  provincia           TEXT        DEFAULT 'Huancayo',
  departamento        TEXT        DEFAULT 'Junín',
  tipo_visita         TEXT        NOT NULL DEFAULT 'prospeccion'
                      CHECK (tipo_visita IN ('prospeccion','renovacion','seguimiento','cobranza')),
  negocio_nombre      TEXT,
  negocio_rubro       TEXT,
  ingreso_declarado   NUMERIC(10,2) DEFAULT 0,
  gasto_declarado     NUMERIC(10,2) DEFAULT 0,
  foto_dni_path       TEXT,
  foto_negocio_path   TEXT,
  estado_ficha        TEXT        NOT NULL DEFAULT 'borrador'
                      CHECK (estado_ficha IN ('borrador','completada','sincronizada','rechazada')),
  score_obtenido      NUMERIC(5,2) DEFAULT 0,
  monto_solicitado    NUMERIC(12,2) DEFAULT 0,
  observaciones       TEXT,
  creada_offline      BOOLEAN     DEFAULT FALSE,
  sincronizada_at     TIMESTAMPTZ,
  created_at          TIMESTAMPTZ DEFAULT NOW()
);

-- 8. creditos_preaprobados
CREATE TABLE public.creditos_preaprobados (
  id                UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  ficha_id          UUID        NOT NULL REFERENCES public.fichas_campo(id),
  cliente_user_id   UUID        REFERENCES auth.users(id),
  asesor_id         UUID        NOT NULL REFERENCES auth.users(id),
  monto_preaprobado NUMERIC(12,2) NOT NULL,
  plazo_meses       INTEGER      NOT NULL DEFAULT 12,
  tasa_mensual      NUMERIC(6,4) NOT NULL DEFAULT 1.8,
  cuota_estimada    NUMERIC(10,2) GENERATED ALWAYS AS (
    ROUND(monto_preaprobado * (tasa_mensual/100 * POWER(1 + tasa_mensual/100, plazo_meses)) / (POWER(1 + tasa_mensual/100, plazo_meses) - 1), 2)
  ) STORED,
  score_aprobacion  NUMERIC(5,2) DEFAULT 0,
  estado            TEXT        NOT NULL DEFAULT 'pre-aprobado'
                      CHECK (estado IN ('pre-aprobado','en_comite','aprobado','desembolsado','rechazado')),
  vigente_hasta     DATE        DEFAULT (CURRENT_DATE + INTERVAL '30 days'),
  created_at        TIMESTAMPTZ DEFAULT NOW()
);

-- 9. metas_asesores
CREATE TABLE public.metas_asesores (
  id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id       UUID        NOT NULL REFERENCES public.asesores_negocio(id),
  periodo         TEXT        NOT NULL,
  meta_visitas    INTEGER     DEFAULT 80,
  meta_creditos   INTEGER     DEFAULT 25,
  meta_monto      NUMERIC(12,2) DEFAULT 150000,
  real_visitas    INTEGER     DEFAULT 0,
  real_creditos   INTEGER     DEFAULT 0,
  real_monto      NUMERIC(12,2) DEFAULT 0,
  pct_visitas     NUMERIC(5,2) GENERATED ALWAYS AS (
    CASE WHEN meta_visitas = 0 THEN 0 ELSE ROUND(real_visitas * 100.0 / meta_visitas, 2) END
  ) STORED,
  pct_creditos    NUMERIC(5,2) GENERATED ALWAYS AS (
    CASE WHEN meta_creditos = 0 THEN 0 ELSE ROUND(real_creditos * 100.0 / meta_creditos, 2) END
  ) STORED,
  pct_monto       NUMERIC(5,2) GENERATED ALWAYS AS (
    CASE WHEN meta_monto = 0 THEN 0 ELSE ROUND(real_monto * 100.0 / meta_monto, 2) END
  ) STORED,
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT uq_metas_asesor_periodo UNIQUE (asesor_id, periodo)
);

-- 10. rutas_planificadas
CREATE TABLE public.rutas_planificadas (
  id               UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id        UUID        NOT NULL REFERENCES public.asesores_negocio(id),
  fecha_ruta       DATE        NOT NULL DEFAULT CURRENT_DATE,
  cliente_user_id  UUID        REFERENCES auth.users(id),
  prospecto_nombre TEXT,
  prospecto_dir    TEXT,
  latitud_cliente  NUMERIC(10,7),
  longitud_cliente NUMERIC(10,7),
  referencia_dir   TEXT,
  tipo_visita      TEXT        NOT NULL DEFAULT 'renovacion'
                      CHECK (tipo_visita IN ('renovacion','prospeccion','seguimiento','cobranza')),
  monto_estimado   NUMERIC(12,2) DEFAULT 0,
  hora_sugerida    TIME,
  estado           TEXT        NOT NULL DEFAULT 'pendiente'
                      CHECK (estado IN ('pendiente','en_ruta','visitado','reagendar','cancelado')),
  ficha_generada_id UUID       REFERENCES public.fichas_campo(id),
  cargado_automatico BOOLEAN   DEFAULT TRUE,
  cargado_at         TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════
-- ÍNDICES
-- ═══════════════════════════════════════════════
CREATE INDEX idx_perfiles_user          ON public.perfiles_clientes(user_id);
CREATE INDEX idx_perfiles_estado        ON public.perfiles_clientes(estado_cliente);
CREATE INDEX idx_mov_user_periodo       ON public.movimientos_mensuales(user_id, periodo);
CREATE INDEX idx_fichas_asesor          ON public.fichas_campo(asesor_id);
CREATE INDEX idx_fichas_estado          ON public.fichas_campo(estado_ficha);
CREATE INDEX idx_fichas_offline         ON public.fichas_campo(creada_offline) WHERE creada_offline = TRUE;
CREATE INDEX idx_creditos_estado        ON public.creditos_preaprobados(estado);
CREATE INDEX idx_creditos_vigencia      ON public.creditos_preaprobados(vigente_hasta);
CREATE INDEX idx_asesores_agencia       ON public.asesores_negocio(agencia_id);
CREATE INDEX idx_asesores_user          ON public.asesores_negocio(user_id);
CREATE INDEX idx_metas_asesor           ON public.metas_asesores(asesor_id, periodo);
CREATE INDEX idx_rutas_asesor_fecha     ON public.rutas_planificadas(asesor_id, fecha_ruta);
CREATE INDEX idx_rutas_estado           ON public.rutas_planificadas(estado);

-- ═══════════════════════════════════════════════
-- FUNCIONES DE SCORING
-- ═══════════════════════════════════════════════

-- calcular_features_scoring
CREATE OR REPLACE FUNCTION public.calcular_features_scoring(p_user_id UUID)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_prom_saldo          NUMERIC(12,2);
  v_variabilidad        NUMERIC(8,4);
  v_ratio_cd            NUMERIC(8,4);
  v_freq_txn            NUMERIC(6,2);
  v_pct_puntual         NUMERIC(5,2);
  v_ratio_di            NUMERIC(8,4);
  v_cap_pago            NUMERIC(10,2);
  v_antiguedad          INTEGER;
  v_ingreso             NUMERIC(10,2);
  v_gasto               NUMERIC(10,2);
  v_deuda               NUMERIC(12,2);
BEGIN
  SELECT COALESCE(AVG(saldo_promedio), 0) INTO v_prom_saldo
    FROM public.movimientos_mensuales
   WHERE user_id = p_user_id AND periodo >= TO_CHAR(NOW() - INTERVAL '3 months', 'YYYY-MM');
  SELECT COALESCE(CASE WHEN AVG(saldo_promedio) = 0 THEN 0 ELSE STDDEV(saldo_promedio) / AVG(saldo_promedio) END, 0)
    INTO v_variabilidad
    FROM public.movimientos_mensuales
   WHERE user_id = p_user_id AND periodo >= TO_CHAR(NOW() - INTERVAL '6 months', 'YYYY-MM');
  SELECT COALESCE(CASE WHEN SUM(total_debitos) = 0 THEN 1 ELSE SUM(total_creditos) / NULLIF(SUM(total_debitos), 0) END, 1)
    INTO v_ratio_cd
    FROM public.movimientos_mensuales WHERE user_id = p_user_id;
  SELECT COALESCE(AVG(num_transacciones), 0) INTO v_freq_txn
    FROM public.movimientos_mensuales WHERE user_id = p_user_id;
  SELECT COALESCE(CASE WHEN (SUM(num_pagos_puntual) + SUM(num_pagos_tardio)) = 0 THEN 0
         ELSE SUM(num_pagos_puntual) * 100.0 / (SUM(num_pagos_puntual) + SUM(num_pagos_tardio)) END, 0)
    INTO v_pct_puntual
    FROM public.movimientos_mensuales WHERE user_id = p_user_id;
  SELECT COALESCE(ingreso_mensual_est, 0), COALESCE(gasto_mensual_est, 0),
         COALESCE(deuda_actual, 0), COALESCE(antiguedad_negocio, 0)
    INTO v_ingreso, v_gasto, v_deuda, v_antiguedad
    FROM public.perfiles_clientes WHERE user_id = p_user_id;
  v_ratio_di := CASE WHEN v_ingreso = 0 THEN 999 ELSE v_deuda / v_ingreso END;
  v_cap_pago := v_ingreso - v_gasto;
  INSERT INTO public.features_scoring (user_id, promedio_saldo_3m, variabilidad_saldo, ratio_credito_debito,
    frecuencia_transacciones, porcentaje_pagos_puntual, ratio_deuda_ingreso, capacidad_pago, antiguedad_meses, calculado_at)
  VALUES (p_user_id, v_prom_saldo, v_variabilidad, v_ratio_cd, v_freq_txn, v_pct_puntual,
    v_ratio_di, v_cap_pago, v_antiguedad, NOW())
  ON CONFLICT (user_id) DO UPDATE SET
    promedio_saldo_3m = EXCLUDED.promedio_saldo_3m, variabilidad_saldo = EXCLUDED.variabilidad_saldo,
    ratio_credito_debito = EXCLUDED.ratio_credito_debito, frecuencia_transacciones = EXCLUDED.frecuencia_transacciones,
    porcentaje_pagos_puntual = EXCLUDED.porcentaje_pagos_puntual, ratio_deuda_ingreso = EXCLUDED.ratio_deuda_ingreso,
    capacidad_pago = EXCLUDED.capacidad_pago, antiguedad_meses = EXCLUDED.antiguedad_meses, calculado_at = NOW();
END;
$$;

-- calcular_score_transaccional
CREATE OR REPLACE FUNCTION public.calcular_score_transaccional(p_user_id UUID)
RETURNS NUMERIC(5,2)
LANGUAGE plpgsql
AS $$
DECLARE
  v_score           NUMERIC(5,2) := 0;
  v_segmento        TEXT;
  v_recomendacion   TEXT;
  v_monto_max       NUMERIC(12,2);
  f                 public.features_scoring%ROWTYPE;
BEGIN
  PERFORM public.calcular_features_scoring(p_user_id);
  SELECT * INTO f FROM public.features_scoring WHERE user_id = p_user_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'No se encontraron features para user_id: %', p_user_id; END IF;
  v_score := v_score + CASE
    WHEN f.promedio_saldo_3m >= 5000  THEN 15 WHEN f.promedio_saldo_3m >= 2000  THEN 12
    WHEN f.promedio_saldo_3m >= 1000  THEN 9  WHEN f.promedio_saldo_3m >= 500   THEN 6
    WHEN f.promedio_saldo_3m >= 200   THEN 3  ELSE 0 END;
  v_score := v_score + CASE
    WHEN f.porcentaje_pagos_puntual >= 95 THEN 20 WHEN f.porcentaje_pagos_puntual >= 85 THEN 16
    WHEN f.porcentaje_pagos_puntual >= 70 THEN 12 WHEN f.porcentaje_pagos_puntual >= 50 THEN 7
    WHEN f.porcentaje_pagos_puntual >= 30 THEN 3  ELSE 0 END;
  v_score := v_score + CASE
    WHEN f.capacidad_pago >= 3000 THEN 25 WHEN f.capacidad_pago >= 1500 THEN 20
    WHEN f.capacidad_pago >= 800  THEN 15 WHEN f.capacidad_pago >= 400  THEN 9
    WHEN f.capacidad_pago >= 100  THEN 4  ELSE 0 END;
  v_score := v_score + CASE
    WHEN f.ratio_deuda_ingreso <= 0.3  THEN 15 WHEN f.ratio_deuda_ingreso <= 0.5  THEN 12
    WHEN f.ratio_deuda_ingreso <= 0.7  THEN 8  WHEN f.ratio_deuda_ingreso <= 1.0  THEN 4
    WHEN f.ratio_deuda_ingreso <= 1.5  THEN 2  ELSE 0 END;
  v_score := v_score + CASE
    WHEN f.antiguedad_meses >= 60 THEN 10 WHEN f.antiguedad_meses >= 36 THEN 8
    WHEN f.antiguedad_meses >= 24 THEN 6  WHEN f.antiguedad_meses >= 12 THEN 4
    WHEN f.antiguedad_meses >= 6  THEN 2  ELSE 0 END;
  v_score := v_score + CASE
    WHEN f.variabilidad_saldo <= 0.1  THEN 10 WHEN f.variabilidad_saldo <= 0.25 THEN 8
    WHEN f.variabilidad_saldo <= 0.5  THEN 5  WHEN f.variabilidad_saldo <= 0.8  THEN 2
    ELSE 0 END;
  v_score := ROUND(LEAST(v_score * 100.0 / 95.0, 100), 2);
  SELECT CASE WHEN v_score >= 85 THEN 'A' WHEN v_score >= 70 THEN 'B' WHEN v_score >= 50 THEN 'C'
              WHEN v_score >= 30 THEN 'D' ELSE 'E' END,
         CASE WHEN v_score >= 85 THEN 'pre_aprobado_inmediato' WHEN v_score >= 70 THEN 'aprobacion_rapida'
              WHEN v_score >= 50 THEN 'evaluar_con_garantias'  WHEN v_score >= 30 THEN 'requiere_comite'
              ELSE 'rechazar' END,
         CASE WHEN v_score >= 85 THEN ROUND(f.capacidad_pago * 12 * 0.7, 0)
              WHEN v_score >= 70 THEN ROUND(f.capacidad_pago * 12 * 0.5, 0)
              WHEN v_score >= 50 THEN ROUND(f.capacidad_pago * 12 * 0.3, 0)
              ELSE 0 END
    INTO v_segmento, v_recomendacion, v_monto_max;
  INSERT INTO public.scores_transaccionales (user_id, score, segmento, recomendacion, monto_max_sugerido, modelo_version, calculado_at)
  VALUES (p_user_id, v_score, v_segmento, v_recomendacion, v_monto_max, 'v1.0_reglas_fieldiq', NOW())
  ON CONFLICT (user_id) DO UPDATE SET score = EXCLUDED.score, segmento = EXCLUDED.segmento,
    recomendacion = EXCLUDED.recomendacion, monto_max_sugerido = EXCLUDED.monto_max_sugerido,
    modelo_version = EXCLUDED.modelo_version, calculado_at = NOW();
  UPDATE public.perfiles_clientes SET puntaje_crediticio = v_score, updated_at = NOW() WHERE user_id = p_user_id;
  RETURN v_score;
END;
$$;

-- evaluar_credito_campo
CREATE OR REPLACE FUNCTION public.evaluar_credito_campo(p_ficha_id UUID, p_monto NUMERIC(12,2), p_plazo_meses INT DEFAULT 12)
RETURNS JSONB
LANGUAGE plpgsql
AS $$
DECLARE
  v_cliente_id  UUID;
  v_score       NUMERIC(5,2);
  v_segmento    TEXT;
  v_recomend    TEXT;
  v_monto_max   NUMERIC(12,2);
  v_tem         NUMERIC(6,4) := 1.8;
  v_cuota       NUMERIC(10,2);
  v_resultado   JSONB;
BEGIN
  SELECT cliente_user_id INTO v_cliente_id FROM public.fichas_campo WHERE id = p_ficha_id;
  IF v_cliente_id IS NULL THEN
    RETURN jsonb_build_object('exito', FALSE, 'mensaje', 'La ficha no tiene cliente asociado.', 'codigo', 'SIN_CLIENTE');
  END IF;
  v_score := public.calcular_score_transaccional(v_cliente_id);
  SELECT segmento, recomendacion, monto_max_sugerido INTO v_segmento, v_recomend, v_monto_max
    FROM public.scores_transaccionales WHERE user_id = v_cliente_id;
  v_cuota := ROUND(p_monto * ((v_tem/100) * POWER(1 + v_tem/100, p_plazo_meses)) / (POWER(1 + v_tem/100, p_plazo_meses) - 1), 2);
  IF v_score >= 50 AND p_monto <= v_monto_max THEN
    INSERT INTO public.creditos_preaprobados (ficha_id, cliente_user_id, asesor_id, monto_preaprobado, plazo_meses, tasa_mensual, score_aprobacion, estado, vigente_hasta)
    SELECT p_ficha_id, v_cliente_id, asesor_id, p_monto, p_plazo_meses, v_tem, v_score,
           CASE WHEN v_score >= 85 THEN 'pre-aprobado' ELSE 'en_comite' END, CURRENT_DATE + INTERVAL '30 days'
      FROM public.fichas_campo WHERE id = p_ficha_id
    ON CONFLICT DO NOTHING;
    UPDATE public.fichas_campo SET estado_ficha = 'completada', score_obtenido = v_score, monto_solicitado = p_monto WHERE id = p_ficha_id;
  END IF;
  v_resultado := jsonb_build_object(
    'exito', TRUE, 'score', v_score, 'segmento', v_segmento, 'decision', v_recomend,
    'monto_solicitado', p_monto, 'monto_max_aprobable', v_monto_max, 'cuota_mensual', v_cuota,
    'plazo_meses', p_plazo_meses, 'tem_aplicada', v_tem,
    'aprobacion_inmediata', (v_score >= 85 AND p_monto <= v_monto_max),
    'mensaje', CASE WHEN v_score >= 85 AND p_monto <= v_monto_max THEN 'APROBADO'
                    WHEN v_score >= 70 THEN 'EN REVISION' WHEN v_score >= 50 THEN 'PENDIENTE'
                    ELSE 'NO VIABLE' END);
  RETURN v_resultado;
END;
$$;

-- ═══════════════════════════════════════════════
-- VISTAS
-- ═══════════════════════════════════════════════

CREATE OR REPLACE VIEW public.vw_agenda_asesor AS
SELECT
  um_asesor.id           AS asesor_id,
  an.codigo_asesor,
  fc.id                  AS ficha_id,
  fc.tipo_visita,
  fc.negocio_nombre,
  fc.distrito,
  COALESCE(pc.nombres || ' ' || pc.apellidos, fc.prospecto_nombre) AS cliente,
  fc.monto_solicitado,
  fc.score_obtenido,
  st.segmento,
  fc.estado_ficha,
  fc.creada_offline,
  fc.created_at::DATE    AS fecha_visita
FROM public.fichas_campo fc
JOIN public.asesores_negocio an ON an.user_id = fc.asesor_id
JOIN auth.users um_asesor ON um_asesor.id = fc.asesor_id
LEFT JOIN auth.users um_cliente ON um_cliente.id = fc.cliente_user_id
LEFT JOIN public.perfiles_clientes pc ON pc.user_id = fc.cliente_user_id
LEFT JOIN public.scores_transaccionales st ON st.user_id = fc.cliente_user_id;

CREATE OR REPLACE VIEW public.vw_embudo_colocacion AS
SELECT
  um.id AS user_id,
  um.email,
  an.codigo_asesor,
  COUNT(fc.id) AS fichas_total,
  COUNT(fc.id) FILTER (WHERE fc.estado_ficha = 'completada') AS completadas,
  COUNT(fc.id) FILTER (WHERE fc.estado_ficha = 'sincronizada') AS sincronizadas,
  COUNT(cp.id) AS pre_aprobados,
  COUNT(cp.id) FILTER (WHERE cp.estado = 'aprobado') AS aprobados,
  COUNT(cp.id) FILTER (WHERE cp.estado = 'desembolsado') AS desembolsados,
  COALESCE(SUM(cp.monto_preaprobado) FILTER (WHERE cp.estado = 'desembolsado'), 0) AS monto_desembolsado
FROM auth.users um
JOIN public.asesores_negocio an ON an.user_id = um.id
LEFT JOIN public.fichas_campo fc ON fc.asesor_id = um.id
LEFT JOIN public.creditos_preaprobados cp ON cp.asesor_id = um.id
GROUP BY um.id, um.email, an.codigo_asesor;

CREATE OR REPLACE VIEW public.vw_renovaciones_pendientes AS
SELECT
  pc.nombres || ' ' || pc.apellidos AS cliente,
  pc.tipo_negocio, pc.zona_negocio,
  st.score, st.segmento, st.monto_max_sugerido, st.recomendacion,
  cp.estado AS estado_credito, cp.vigente_hasta,
  an.codigo_asesor AS asesor_asignado
FROM public.creditos_preaprobados cp
JOIN public.perfiles_clientes pc ON pc.user_id = cp.cliente_user_id
JOIN public.scores_transaccionales st ON st.user_id = cp.cliente_user_id
JOIN public.asesores_negocio an ON an.user_id = cp.asesor_id
WHERE cp.estado IN ('pre-aprobado','en_comite') AND cp.vigente_hasta >= CURRENT_DATE
ORDER BY st.score DESC;

CREATE OR REPLACE VIEW public.vw_dashboard_asesor AS
SELECT
  an.id AS asesor_id, an.codigo_asesor,
  ag.nombre AS agencia, an.especialidad, an.zona_asignada,
  an.meta_visitas_mes, an.meta_creditos_mes, an.meta_monto_mes,
  an.visitas_mes_actual, an.creditos_mes_actual, an.monto_mes_actual,
  ROUND(an.visitas_mes_actual * 100.0 / NULLIF(an.meta_visitas_mes, 0), 1) AS pct_visitas,
  ROUND(an.creditos_mes_actual * 100.0 / NULLIF(an.meta_creditos_mes, 0), 1) AS pct_creditos,
  ROUND(an.monto_mes_actual * 100.0 / NULLIF(an.meta_monto_mes, 0), 1) AS pct_monto,
  (SELECT COUNT(*) FROM public.rutas_planificadas rp WHERE rp.asesor_id = an.id AND rp.fecha_ruta = CURRENT_DATE) AS visitas_hoy_total,
  (SELECT COUNT(*) FROM public.rutas_planificadas rp WHERE rp.asesor_id = an.id AND rp.fecha_ruta = CURRENT_DATE AND rp.estado = 'visitado') AS visitas_hoy_completadas,
  (SELECT COUNT(*) FROM public.rutas_planificadas rp WHERE rp.asesor_id = an.id AND rp.fecha_ruta = CURRENT_DATE AND rp.estado = 'pendiente') AS visitas_hoy_pendientes
FROM public.asesores_negocio an
JOIN public.agencias ag ON ag.id = an.agencia_id
WHERE an.activo = TRUE;

-- ═══════════════════════════════════════════════
-- RLS POLICIES
-- ═══════════════════════════════════════════════

ALTER TABLE public.agencias ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.asesores_negocio ENABLE ROW LEVEL security;
ALTER TABLE public.perfiles_clientes ENABLE ROW LEVEL security;
ALTER TABLE public.movimientos_mensuales ENABLE ROW LEVEL security;
ALTER TABLE public.features_scoring ENABLE ROW LEVEL security;
ALTER TABLE public.scores_transaccionales ENABLE ROW LEVEL security;
ALTER TABLE public.fichas_campo ENABLE ROW LEVEL security;
ALTER TABLE public.creditos_preaprobados ENABLE ROW LEVEL security;
ALTER TABLE public.metas_asesores ENABLE ROW LEVEL security;
ALTER TABLE public.rutas_planificadas ENABLE ROW LEVEL security;

-- Asesores: lectura de su propia agencia y escritura de sus datos
CREATE POLICY "Asesores ven su agencia" ON public.agencias FOR SELECT USING (
  auth.role() = 'authenticated'
);
CREATE POLICY "Admin full agencias" ON public.agencias FOR ALL USING (
  auth.jwt() ->> 'role' = 'service_role'
);

-- asesores_negocio: cada asesor ve su propio registro
CREATE POLICY "Asesores ven su perfil" ON public.asesores_negocio FOR SELECT USING (
  user_id = auth.uid()
);
CREATE POLICY "Admin full asesores" ON public.asesores_negocio FOR ALL USING (
  auth.jwt() ->> 'role' = 'service_role'
);

-- perfiles_clientes: asesores ven clientes de su agencia
CREATE POLICY "Asesores ven clientes" ON public.perfiles_clientes FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.asesores_negocio an WHERE an.user_id = auth.uid() AND an.activo = TRUE)
);
CREATE POLICY "Admin full perfiles" ON public.perfiles_clientes FOR ALL USING (
  auth.jwt() ->> 'role' = 'service_role'
);

-- movimientos: solo lectura para asesores
CREATE POLICY "Lectura movimientos" ON public.movimientos_mensuales FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.asesores_negocio WHERE user_id = auth.uid() AND activo = TRUE)
);

-- features_scoring: solo lectura
CREATE POLICY "Lectura features" ON public.features_scoring FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.asesores_negocio WHERE user_id = auth.uid() AND activo = TRUE)
);

-- scores: solo lectura
CREATE POLICY "Lectura scores" ON public.scores_transaccionales FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.asesores_negocio WHERE user_id = auth.uid() AND activo = TRUE)
);

-- fichas_campo: asesores ven y crean sus propias fichas
CREATE POLICY "Asesores gestionan sus fichas" ON public.fichas_campo FOR ALL USING (
  asesor_id = auth.uid()
);
CREATE POLICY "Admin full fichas" ON public.fichas_campo FOR ALL USING (
  auth.jwt() ->> 'role' = 'service_role'
);

-- creditos_preaprobados: asesores ven los suyos
CREATE POLICY "Asesores ven creditos" ON public.creditos_preaprobados FOR SELECT USING (
  asesor_id = auth.uid()
);

-- metas_asesores: asesores ven sus metas
CREATE POLICY "Asesores ven metas" ON public.metas_asesores FOR SELECT USING (
  asesor_id IN (SELECT id FROM public.asesores_negocio WHERE user_id = auth.uid())
);

-- rutas_planificadas: asesores ven y gestionan su ruta
CREATE POLICY "Asesores gestionan ruta" ON public.rutas_planificadas FOR ALL USING (
  asesor_id IN (SELECT id FROM public.asesores_negocio WHERE user_id = auth.uid())
);

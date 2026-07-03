-- ============================================================
-- SCRIPT 04 — Tests y Consultas de Validación (LOCAL)
-- App Móvil Fuerza de Ventas · v1.0
-- ============================================================
-- EJECUTAR: 5to de 5  (después de 03_seed_demo_local.sql)
-- TIEMPO ESTIMADO: < 5 segundos
-- DONDE: pgAdmin 4 → Query Tool sobre DB: bd_appmovil_fventas
-- ============================================================
-- QUÉ PRUEBA:
--   TEST 1: Verificar scoring de todos los clientes
--   TEST 2: Simular evaluar_credito_campo() (llamada de la app)
--   TEST 3: Vista agenda del asesor (pantalla de inicio app)
--   TEST 4: Embudo de colocación (dashboard supervisor)
--   TEST 5: Renovaciones pendientes (carga automática mañana)
--   TEST 6: Query de segmentos para Power BI
-- ============================================================

-- ════════════════════════════════════════════════════════════
-- TEST 1 — Distribución de scores (validar el motor)
-- ════════════════════════════════════════════════════════════
\echo '=== TEST 1: Distribución de Scores ==='

SELECT
  st.segmento,
  COUNT(*) AS clientes,
  ROUND(AVG(st.score), 1) AS score_promedio,
  MIN(st.score) AS score_min,
  MAX(st.score) AS score_max,
  ROUND(AVG(st.monto_max_sugerido)) AS monto_max_prom
FROM public.scores_transaccionales st
GROUP BY st.segmento
ORDER BY st.segmento;

-- Detalle por cliente
SELECT
  pc.nombres || ' ' || pc.apellidos  AS cliente,
  pc.tipo_negocio,
  pc.zona_negocio,
  pc.ingreso_mensual_est,
  pc.deuda_actual,
  st.score,
  st.segmento,
  st.recomendacion,
  st.monto_max_sugerido
FROM public.scores_transaccionales st
JOIN public.perfiles_clientes pc ON pc.user_id = st.user_id
ORDER BY st.score DESC;

-- ════════════════════════════════════════════════════════════
-- TEST 2 — Simular llamada desde la app móvil
-- evaluar_credito_campo(ficha_id, monto, plazo)
-- Esta función es lo que llama .NET MAUI / Flutter al enviar la ficha
-- ════════════════════════════════════════════════════════════
\echo '=== TEST 2: Evaluación de Crédito en Campo ==='

-- CASO A: Rosa Condori — solicita S/ 8,000 a 12 meses
SELECT 'Rosa Condori — S/ 8,000 / 12 meses' AS caso,
  public.evaluar_credito_campo(
    'eeeeeeee-0001-0001-0001-000000000001'::UUID,  -- ficha_id
    8000,   -- monto solicitado
    12      -- plazo meses
  ) AS resultado_json;

-- CASO B: Juan Huanca — solicita S/ 25,000 a 18 meses
SELECT 'Juan Huanca — S/ 25,000 / 18 meses' AS caso,
  public.evaluar_credito_campo(
    'eeeeeeee-0001-0001-0001-000000000002'::UUID,
    25000, 18
  ) AS resultado_json;

-- CASO C: Flora Ayala — perfil medio, solicita S/ 5,000
SELECT 'Flora Ayala — S/ 5,000 / 12 meses' AS caso,
  public.evaluar_credito_campo(
    'eeeeeeee-0001-0001-0001-000000000004'::UUID,
    5000, 12
  ) AS resultado_json;

-- CASO D: Efraín Ramos (agro, deuda alta) — solicita S/ 18,000
SELECT 'Efraín Ramos — S/ 18,000 / 24 meses' AS caso,
  public.evaluar_credito_campo(
    'eeeeeeee-0001-0001-0001-000000000005'::UUID,
    18000, 24
  ) AS resultado_json;

-- ════════════════════════════════════════════════════════════
-- TEST 3 — Vista Agenda del Asesor
-- Lo que ve Jessica (ASE-001) al abrir la app en la mañana
-- ════════════════════════════════════════════════════════════
\echo '=== TEST 3: Agenda del Asesor Jessica (ASE-001) ==='

SELECT
  asesor,
  tipo_visita,
  cliente,
  negocio_nombre,
  distrito,
  monto_solicitado,
  score_obtenido,
  segmento,
  estado_ficha,
  CASE WHEN creada_offline THEN '📴 offline' ELSE '🌐 online' END AS modo_captura
FROM public.vw_agenda_asesor
WHERE asesor_id = 'bbbbbbbb-0001-0001-0001-000000000002'
ORDER BY fecha_visita DESC;

-- ════════════════════════════════════════════════════════════
-- TEST 4 — Embudo de Colocación (dashboard supervisor)
-- Equivale al reporte de KPIs de la tesis (30→56 créditos/asesor)
-- ════════════════════════════════════════════════════════════
\echo '=== TEST 4: Embudo de Colocación ==='

SELECT
  asesor,
  fichas_total,
  completadas,
  pre_aprobados,
  aprobados,
  desembolsados,
  TO_CHAR(monto_desembolsado,'FM999,990.00') AS "monto_S/"
FROM public.vw_embudo_colocacion;

-- ════════════════════════════════════════════════════════════
-- TEST 5 — Renovaciones pendientes para mañana
-- Esta lista se carga automáticamente en la app cada mañana
-- ════════════════════════════════════════════════════════════
\echo '=== TEST 5: Clientes para Renovación (carga matutina) ==='

SELECT
  cliente,
  tipo_negocio,
  zona_negocio,
  score,
  segmento,
  TO_CHAR(monto_max_sugerido, 'FM999,990') AS "monto_max_S/",
  recomendacion,
  estado_credito,
  asesor_asignado,
  vigente_hasta
FROM public.vw_renovaciones_pendientes
LIMIT 10;

-- ════════════════════════════════════════════════════════════
-- TEST 6 — Query para Power BI (Dashboard FieldIQ)
-- ════════════════════════════════════════════════════════════
\echo '=== TEST 6: Datos para Power BI ==='

-- Colocaciones por asesor y agencia
SELECT
  ag.nombre AS agencia,
  um.nombre || ' ' || um.apellido AS asesor,
  an.especialidad,
  ma.periodo,
  ma.meta_visitas, ma.real_visitas, ma.pct_visitas,
  ma.meta_creditos, ma.real_creditos, ma.pct_creditos,
  TO_CHAR(ma.meta_monto, 'FM999,990') AS "meta_monto_S/",
  TO_CHAR(ma.real_monto, 'FM999,990') AS "real_monto_S/",
  ma.pct_monto
FROM public.metas_asesores ma
JOIN public.asesores_negocio an ON an.id = ma.asesor_id
JOIN public.usuarios_mock um    ON um.id = an.user_id
JOIN public.agencias ag         ON ag.id = an.agencia_id
ORDER BY ma.pct_monto DESC;

-- Score por zona (para mapa de calor en Power BI)
SELECT
  pc.zona_negocio,
  pc.tipo_negocio,
  COUNT(*) AS clientes,
  ROUND(AVG(st.score), 1) AS score_promedio,
  COUNT(*) FILTER (WHERE st.segmento IN ('A','B')) AS clientes_premium,
  ROUND(AVG(st.monto_max_sugerido)) AS monto_potencial_prom
FROM public.scores_transaccionales st
JOIN public.perfiles_clientes pc ON pc.user_id = st.user_id
GROUP BY pc.zona_negocio, pc.tipo_negocio
ORDER BY score_promedio DESC;

-- ════════════════════════════════════════════════════════════
-- TEST 7 — Validar fórmula de cuota (sistema francés)
-- Verificar que cuota_estimada en creditos_preaprobados es correcta
-- ════════════════════════════════════════════════════════════
\echo '=== TEST 7: Validar Cuotas Calculadas ==='

SELECT
  pc.nombres || ' ' || pc.apellidos AS cliente,
  cp.monto_preaprobado,
  cp.plazo_meses,
  cp.tasa_mensual || '%' AS TEM,
  cp.cuota_estimada       AS cuota_calculada_SQL,
  -- Verificación manual: C = M * [i*(1+i)^n / ((1+i)^n - 1)]
  ROUND(
    cp.monto_preaprobado
    * ((cp.tasa_mensual/100) * POWER(1 + cp.tasa_mensual/100, cp.plazo_meses))
    / (POWER(1 + cp.tasa_mensual/100, cp.plazo_meses) - 1)
  , 2) AS cuota_verificacion,
  cp.score_aprobacion,
  cp.estado,
  cp.vigente_hasta
FROM public.creditos_preaprobados cp
JOIN public.perfiles_clientes pc ON pc.user_id = cp.cliente_user_id
ORDER BY cp.score_aprobacion DESC;

-- ════════════════════════════════════════════════════════════
-- RESUMEN DE VALIDACIÓN
-- ════════════════════════════════════════════════════════════
\echo '=== RESUMEN FINAL: Estado de la BD FieldIQ Local ==='

WITH resumen AS (
  SELECT 'Usuarios totales'      AS metrica, COUNT(*)::TEXT AS valor FROM public.usuarios_mock
  UNION ALL SELECT 'Asesores activos',    COUNT(*)::TEXT FROM public.asesores_negocio WHERE activo
  UNION ALL SELECT 'Agencias activas',    COUNT(*)::TEXT FROM public.agencias WHERE activa
  UNION ALL SELECT 'Clientes con perfil', COUNT(*)::TEXT FROM public.perfiles_clientes
  UNION ALL SELECT 'Clientes con score',  COUNT(*)::TEXT FROM public.scores_transaccionales
  UNION ALL SELECT 'Fichas de campo',     COUNT(*)::TEXT FROM public.fichas_campo
  UNION ALL SELECT 'Fichas offline sync', COUNT(*)::TEXT FROM public.fichas_campo WHERE creada_offline
  UNION ALL SELECT 'Pre-aprobados',       COUNT(*)::TEXT FROM public.creditos_preaprobados
  UNION ALL SELECT 'Rutas hoy',           COUNT(*)::TEXT FROM public.rutas_planificadas WHERE fecha_ruta = CURRENT_DATE
  UNION ALL SELECT 'Movim. históricos',   COUNT(*)::TEXT FROM public.movimientos_mensuales
)
SELECT metrica, valor FROM resumen;

-- ============================================================
-- FIN — 04_test_scoring_local.sql · v1.0
--
-- ✅ Si todos los tests retornan filas: BD lista para la app móvil
-- 📱 Conectar desde la app usando credenciales de postgresql local
--    Host: localhost  |  Puerto: 5432  |  DB: bd_appmovil_fventas
--    User: postgres   |  Tablas clave: fichas_campo, asesores_negocio
-- ============================================================

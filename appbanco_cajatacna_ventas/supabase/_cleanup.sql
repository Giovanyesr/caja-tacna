-- Cleanup all objects from public schema
DROP VIEW IF EXISTS public.vw_dashboard_asesor CASCADE;
DROP VIEW IF EXISTS public.vw_renovaciones_pendientes CASCADE;
DROP VIEW IF EXISTS public.vw_embudo_colocacion CASCADE;
DROP VIEW IF EXISTS public.vw_agenda_asesor CASCADE;

DROP FUNCTION IF EXISTS public.evaluar_credito_campo(UUID, NUMERIC, INT) CASCADE;
DROP FUNCTION IF EXISTS public.calcular_score_transaccional(UUID) CASCADE;
DROP FUNCTION IF EXISTS public.calcular_features_scoring(UUID) CASCADE;

DROP TABLE IF EXISTS public.rutas_planificadas CASCADE;
DROP TABLE IF EXISTS public.metas_asesores CASCADE;
DROP TABLE IF EXISTS public.creditos_preaprobados CASCADE;
DROP TABLE IF EXISTS public.fichas_campo CASCADE;
DROP TABLE IF EXISTS public.scores_transaccionales CASCADE;
DROP TABLE IF EXISTS public.features_scoring CASCADE;
DROP TABLE IF EXISTS public.movimientos_mensuales CASCADE;
DROP TABLE IF EXISTS public.perfiles_clientes CASCADE;
DROP TABLE IF EXISTS public.asesores_negocio CASCADE;
DROP TABLE IF EXISTS public.agencias CASCADE;

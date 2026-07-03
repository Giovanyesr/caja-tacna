-- Migration 00023: Fix RPC grants - restrict crear_solicitud_cliente to authenticated users only
-- Also ensure registrar_decision_comite is accessible to authenticated (admin web)
-- Apply via Supabase Dashboard > SQL Editor

-- ═══════════════════════════════════════════════
-- 1. crear_solicitud_cliente: solo usuarios autenticados
-- ═══════════════════════════════════════════════
REVOKE EXECUTE ON FUNCTION public.crear_solicitud_cliente FROM anon, public;
GRANT EXECUTE ON FUNCTION public.crear_solicitud_cliente TO authenticated;

-- ═══════════════════════════════════════════════
-- 2. registrar_decision_comite: solo admin/supervisor autenticado
-- ═══════════════════════════════════════════════
REVOKE EXECUTE ON FUNCTION public.registrar_decision_comite FROM anon, public;
GRANT EXECUTE ON FUNCTION public.registrar_decision_comite TO authenticated;

-- ═══════════════════════════════════════════════
-- 3. registrar_desembolso: solo autenticados
-- ═══════════════════════════════════════════════
REVOKE EXECUTE ON FUNCTION public.registrar_desembolso FROM anon, public;
GRANT EXECUTE ON FUNCTION public.registrar_desembolso TO authenticated;

-- ═══════════════════════════════════════════════
-- 4. Verificar funciones sensibles adicionales
-- ═══════════════════════════════════════════════
-- Las siguientes funciones DEBEN seguir accesibles a anon (login flow):
--   - get_email_by_identificador  (login cliente DNI/tarjeta)
--   - get_email_by_codigo         (login ventas código asesor)
--   - get_agencias                (lectura pública)
--   - get_tipos_cambio            (lectura pública)
--   - get_servicios_disponibles   (lectura pública)

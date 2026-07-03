-- Fix RLS policies for Admin Web
-- Admin users (rol = 'administrador' or 'supervisor') need to see ALL data
-- Previously only service_role could see all data, anon+auth users were blocked
-- Solution: set app_metadata.is_admin on admin user + check in RLS policies

-- Set admin flag on user metadata (JWT will include this)
UPDATE auth.users
SET raw_app_meta_data = raw_app_meta_data || '{"is_admin":true}'::jsonb
WHERE email = 'admin@fieldiq.pe';

-- Core tables used by Admin Web
DROP POLICY IF EXISTS "Admin full solicitudes" ON public.solicitudes_credito;
DROP POLICY IF EXISTS "Admin all solicitudes" ON public.solicitudes_credito;
CREATE POLICY "Admin all solicitudes" ON public.solicitudes_credito FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full asesores" ON public.asesores_negocio;
DROP POLICY IF EXISTS "Admin all asesores" ON public.asesores_negocio;
CREATE POLICY "Admin all asesores" ON public.asesores_negocio FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true) OR
  (user_id = auth.uid())
);

DROP POLICY IF EXISTS "Admin full perfiles" ON public.perfiles_clientes;
DROP POLICY IF EXISTS "Admin all perfiles" ON public.perfiles_clientes;
CREATE POLICY "Admin all perfiles" ON public.perfiles_clientes FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full agencias" ON public.agencias;
DROP POLICY IF EXISTS "Admin all agencias" ON public.agencias;
CREATE POLICY "Admin all agencias" ON public.agencias FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full cartera" ON public.cartera_vencida;
DROP POLICY IF EXISTS "Admin all cartera" ON public.cartera_vencida;
CREATE POLICY "Admin all cartera" ON public.cartera_vencida FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true) OR
  (asesor_id = auth.uid())
);

-- Other tables (for future Admin Web features)
DROP POLICY IF EXISTS "Admin full adelantos" ON public.adelantos_sueldo;
DROP POLICY IF EXISTS "Admin all adelantos" ON public.adelantos_sueldo;
CREATE POLICY "Admin all adelantos" ON public.adelantos_sueldo FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full alertas" ON public.alertas_cartera;
DROP POLICY IF EXISTS "Admin all alertas" ON public.alertas_cartera;
CREATE POLICY "Admin all alertas" ON public.alertas_cartera FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full campanas" ON public.campanas_activas;
DROP POLICY IF EXISTS "Admin all campanas" ON public.campanas_activas;
CREATE POLICY "Admin all campanas" ON public.campanas_activas FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full desertores" ON public.clientes_desertores;
DROP POLICY IF EXISTS "Admin all desertores" ON public.clientes_desertores;
CREATE POLICY "Admin all desertores" ON public.clientes_desertores FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full buro" ON public.consultas_buro;
DROP POLICY IF EXISTS "Admin all buro" ON public.consultas_buro;
CREATE POLICY "Admin all buro" ON public.consultas_buro FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full cuentas" ON public.cuentas_ahorro;
DROP POLICY IF EXISTS "Admin all cuentas" ON public.cuentas_ahorro;
CREATE POLICY "Admin all cuentas" ON public.cuentas_ahorro FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full fichas" ON public.fichas_campo;
DROP POLICY IF EXISTS "Admin all fichas" ON public.fichas_campo;
CREATE POLICY "Admin all fichas" ON public.fichas_campo FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full pagos" ON public.pagos_servicios;
DROP POLICY IF EXISTS "Admin all pagos" ON public.pagos_servicios;
CREATE POLICY "Admin all pagos" ON public.pagos_servicios FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full documentos" ON public.solicitudes_documentos;
DROP POLICY IF EXISTS "Admin all documentos" ON public.solicitudes_documentos;
CREATE POLICY "Admin all documentos" ON public.solicitudes_documentos FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full tarjetas" ON public.tarjetas_credito;
DROP POLICY IF EXISTS "Admin all tarjetas" ON public.tarjetas_credito;
CREATE POLICY "Admin all tarjetas" ON public.tarjetas_credito FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

DROP POLICY IF EXISTS "Admin full transferencias" ON public.transferencias;
DROP POLICY IF EXISTS "Admin all transferencias" ON public.transferencias;
CREATE POLICY "Admin all transferencias" ON public.transferencias FOR ALL USING (
  (auth.jwt()->>'role' = 'service_role') OR
  ((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean = true)
);

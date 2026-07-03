CREATE OR REPLACE FUNCTION public.get_email_by_codigo(p_codigo TEXT)
RETURNS TEXT
LANGUAGE sql
SECURITY DEFINER
AS $$
  SELECT u.email
  FROM auth.users u
  JOIN public.asesores_negocio an ON an.user_id = u.id
  WHERE an.codigo_asesor = p_codigo AND an.activo = TRUE
  LIMIT 1;
$$;

GRANT EXECUTE ON FUNCTION public.get_email_by_codigo TO anon, authenticated;

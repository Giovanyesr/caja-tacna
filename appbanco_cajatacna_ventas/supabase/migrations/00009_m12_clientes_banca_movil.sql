-- Migration 00009: Tablas para Banca Móvil (App Clientes)
-- Integra la app Cliente al mismo Supabase que usa Fuerza de Ventas

-- ═══════════════════════════════════════════════
-- TABLAS FINANCIERAS PARA CLIENTES
-- ═══════════════════════════════════════════════

-- 1. cuentas_ahorro
CREATE TABLE public.cuentas_ahorro (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    numero_cuenta TEXT NOT NULL UNIQUE,
    saldo NUMERIC(12,2) DEFAULT 0.00,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. tarjetas_credito
CREATE TABLE public.tarjetas_credito (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    numero_tarjeta TEXT NOT NULL UNIQUE,
    limite_credito NUMERIC(12,2) DEFAULT 0.00,
    saldo_deuda NUMERIC(12,2) DEFAULT 0.00,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════
-- RPC: Resolver DNI o número de tarjeta a email
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_email_by_identificador(p_identificador TEXT)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_email TEXT;
BEGIN
    -- Buscar por DNI en perfiles_clientes
    SELECT u.email INTO v_email
    FROM auth.users u
    JOIN public.perfiles_clientes pc ON pc.user_id = u.id
    WHERE pc.dni = p_identificador;

    IF v_email IS NOT NULL THEN
        RETURN v_email;
    END IF;

    -- Buscar por número de tarjeta de crédito
    SELECT u.email INTO v_email
    FROM auth.users u
    JOIN public.tarjetas_credito tc ON tc.user_id = u.id
    WHERE tc.numero_tarjeta = p_identificador;

    RETURN v_email;
END;
$$;

-- ═══════════════════════════════════════════════
-- RPC: Obtener dashboard del cliente
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_dashboard_cliente(p_user_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_nombre TEXT;
    v_cuentas JSONB;
    v_tarjetas JSONB;
BEGIN
    SELECT COALESCE(pc.nombres || ' ' || pc.apellidos, u.raw_user_meta_data ->> 'full_name', 'Cliente')
    INTO v_nombre
    FROM auth.users u
    LEFT JOIN public.perfiles_clientes pc ON pc.user_id = u.id
    WHERE u.id = p_user_id;

    SELECT COALESCE(
        jsonb_agg(jsonb_build_object(
            'numero_cuenta', ca.numero_cuenta,
            'saldo', ca.saldo
        ) ORDER BY ca.created_at),
        '[]'::jsonb
    ) INTO v_cuentas
    FROM public.cuentas_ahorro ca
    WHERE ca.user_id = p_user_id;

    SELECT COALESCE(
        jsonb_agg(jsonb_build_object(
            'numero_tarjeta', tc.numero_tarjeta,
            'limite_credito', tc.limite_credito,
            'saldo_deuda', tc.saldo_deuda
        ) ORDER BY tc.created_at),
        '[]'::jsonb
    ) INTO v_tarjetas
    FROM public.tarjetas_credito tc
    WHERE tc.user_id = p_user_id;

    RETURN jsonb_build_object(
        'nombre', v_nombre,
        'cuentas_ahorro', v_cuentas,
        'tarjetas_credito', v_tarjetas
    );
END;
$$;

-- ═══════════════════════════════════════════════
-- ÍNDICES
-- ═══════════════════════════════════════════════
CREATE INDEX idx_cuentas_ahorro_user ON public.cuentas_ahorro(user_id);
CREATE INDEX idx_tarjetas_credito_user ON public.tarjetas_credito(user_id);
CREATE INDEX idx_tarjetas_credito_numero ON public.tarjetas_credito(numero_tarjeta);

-- ═══════════════════════════════════════════════
-- RLS POLICIES
-- ═══════════════════════════════════════════════
ALTER TABLE public.cuentas_ahorro ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tarjetas_credito ENABLE ROW LEVEL SECURITY;

-- Clientes: solo ven sus propias cuentas y tarjetas
CREATE POLICY "Clientes ven sus cuentas" ON public.cuentas_ahorro FOR SELECT USING (
    user_id = auth.uid()
);

CREATE POLICY "Clientes ven sus tarjetas" ON public.tarjetas_credito FOR SELECT USING (
    user_id = auth.uid()
);

-- Admin/asistente full access (service_role)
CREATE POLICY "Admin full cuentas" ON public.cuentas_ahorro FOR ALL USING (
    auth.jwt() ->> 'role' = 'service_role'
);

CREATE POLICY "Admin full tarjetas" ON public.tarjetas_credito FOR ALL USING (
    auth.jwt() ->> 'role' = 'service_role'
);

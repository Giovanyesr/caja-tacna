-- Migration 00010: Tablas Transaccionales para Banca Móvil (App Clientes)
-- Agrega funcionalidades: transferencias, pago servicios, tipo de cambio, adelanto sueldo

-- ═══════════════════════════════════════════════
-- 1. CATÁLOGO DE SERVICIOS PARA PAGO
-- ═══════════════════════════════════════════════
CREATE TABLE IF NOT EXISTS public.servicios_catalogo (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo TEXT NOT NULL UNIQUE,
    nombre TEXT NOT NULL,
    tipo TEXT NOT NULL CHECK (tipo IN ('luz', 'agua', 'telefono', 'internet', 'tv_cable', 'seguro', 'impuesto', 'otro')),
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════
-- 2. PAGOS DE SERVICIOS
-- ═══════════════════════════════════════════════
CREATE TABLE IF NOT EXISTS public.pagos_servicios (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    servicio_id UUID NOT NULL REFERENCES public.servicios_catalogo(id),
    codigo_suministro TEXT NOT NULL,
    monto NUMERIC(12,2) NOT NULL,
    cuenta_origen_id UUID REFERENCES public.cuentas_ahorro(id),
    estado TEXT NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente', 'exitoso', 'fallido', 'reversado')),
    referencia TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════
-- 3. TRANSFERENCIAS
-- ═══════════════════════════════════════════════
CREATE TABLE IF NOT EXISTS public.transferencias (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    cuenta_origen_id UUID NOT NULL REFERENCES public.cuentas_ahorro(id),
    cuenta_destino_numero TEXT NOT NULL,
    cuenta_destino_titular TEXT,
    banco_destino TEXT DEFAULT 'CAJA TACNA',
    monto NUMERIC(12,2) NOT NULL,
    tipo TEXT NOT NULL CHECK (tipo IN ('propia', 'terceros', 'interbancaria')),
    estado TEXT NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente', 'exitoso', 'fallido', 'reversado')),
    descripcion TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════
-- 4. TIPOS DE CAMBIO
-- ═══════════════════════════════════════════════
CREATE TABLE IF NOT EXISTS public.tipos_cambio (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    moneda_origen TEXT NOT NULL DEFAULT 'USD',
    moneda_destino TEXT NOT NULL DEFAULT 'PEN',
    tipo_compra NUMERIC(10,4) NOT NULL,
    tipo_venta NUMERIC(10,4) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════
-- 5. ADELANTOS DE SUELDO
-- ═══════════════════════════════════════════════
CREATE TABLE IF NOT EXISTS public.adelantos_sueldo (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    monto_solicitado NUMERIC(12,2) NOT NULL,
    monto_aprobado NUMERIC(12,2),
    cuenta_destino_id UUID REFERENCES public.cuentas_ahorro(id),
    estado TEXT NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente', 'aprobado', 'rechazado', 'desembolsado', 'pagado')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════
-- ÍNDICES (idempotentes)
-- ═══════════════════════════════════════════════
CREATE INDEX IF NOT EXISTS idx_pagos_servicios_user ON public.pagos_servicios(user_id);
CREATE INDEX IF NOT EXISTS idx_pagos_servicios_estado ON public.pagos_servicios(estado);
CREATE INDEX IF NOT EXISTS idx_transferencias_user ON public.transferencias(user_id);
CREATE INDEX IF NOT EXISTS idx_transferencias_origen ON public.transferencias(cuenta_origen_id);
CREATE INDEX IF NOT EXISTS idx_transferencias_estado ON public.transferencias(estado);
CREATE INDEX IF NOT EXISTS idx_adelantos_sueldo_user ON public.adelantos_sueldo(user_id);
CREATE INDEX IF NOT EXISTS idx_adelantos_sueldo_estado ON public.adelantos_sueldo(estado);

-- ═══════════════════════════════════════════════
-- RLS (idempotente vía DO blocks)
-- ═══════════════════════════════════════════════
ALTER TABLE public.servicios_catalogo ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pagos_servicios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transferencias ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tipos_cambio ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.adelantos_sueldo ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
  CREATE POLICY "Todos ven servicios activos" ON public.servicios_catalogo FOR SELECT USING (activo = TRUE);
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE POLICY "Clientes ven sus pagos" ON public.pagos_servicios FOR SELECT USING (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE POLICY "Clientes insertan sus pagos" ON public.pagos_servicios FOR INSERT WITH CHECK (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE POLICY "Clientes ven sus transferencias" ON public.transferencias FOR SELECT USING (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE POLICY "Clientes insertan sus transferencias" ON public.transferencias FOR INSERT WITH CHECK (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE POLICY "Todos ven tipo cambio" ON public.tipos_cambio FOR SELECT USING (TRUE);
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE POLICY "Clientes ven sus adelantos" ON public.adelantos_sueldo FOR SELECT USING (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE POLICY "Clientes insertan adelantos" ON public.adelantos_sueldo FOR INSERT WITH CHECK (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE POLICY "Admin full pagos" ON public.pagos_servicios FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE POLICY "Admin full transferencias" ON public.transferencias FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE POLICY "Admin full adelantos" ON public.adelantos_sueldo FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- ═══════════════════════════════════════════════
-- FIX: RLS para solicitudes_credito (clientes pueden leer las suyas)
-- ═══════════════════════════════════════════════
DO $$ BEGIN
  CREATE POLICY "Clientes ven sus solicitudes" ON public.solicitudes_credito
    FOR SELECT USING (documento IN (SELECT dni FROM public.perfiles_clientes WHERE user_id = auth.uid()));
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- ═══════════════════════════════════════════════
-- FIX: RLS para perfiles_clientes (clientes pueden leer su perfil)
-- ═══════════════════════════════════════════════
DO $$ BEGIN
  CREATE POLICY "Clientes ven su perfil" ON public.perfiles_clientes FOR SELECT USING (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- ═══════════════════════════════════════════════
-- FIX: RLS para movimientos_mensuales
-- ═══════════════════════════════════════════════
DO $$ BEGIN
  CREATE POLICY "Clientes ven sus movimientos" ON public.movimientos_mensuales FOR SELECT USING (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- ═══════════════════════════════════════════════
-- RPC: Realizar transferencia entre cuentas propias
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.realizar_transferencia(
    p_user_id UUID,
    p_cuenta_origen_id UUID,
    p_cuenta_destino_numero TEXT,
    p_monto NUMERIC,
    p_tipo TEXT DEFAULT 'propia',
    p_descripcion TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_saldo_origen NUMERIC;
    v_cuenta_destino_id UUID;
    v_transferencia_id UUID;
BEGIN
    -- Validar saldo suficiente
    SELECT saldo INTO v_saldo_origen
    FROM public.cuentas_ahorro
    WHERE id = p_cuenta_origen_id AND user_id = p_user_id
    FOR UPDATE;

    IF v_saldo_origen IS NULL THEN
        RETURN jsonb_build_object('success', FALSE, 'error', 'Cuenta origen no encontrada');
    END IF;

    IF v_saldo_origen < p_monto THEN
        RETURN jsonb_build_object('success', FALSE, 'error', 'Saldo insuficiente');
    END IF;

    -- Buscar cuenta destino
    SELECT id INTO v_cuenta_destino_id
    FROM public.cuentas_ahorro
    WHERE numero_cuenta = p_cuenta_destino_numero;

    IF v_cuenta_destino_id IS NULL THEN
        RETURN jsonb_build_object('success', FALSE, 'error', 'Cuenta destino no encontrada');
    END IF;

    -- Ejecutar transferencia atómica
    UPDATE public.cuentas_ahorro SET saldo = saldo - p_monto WHERE id = p_cuenta_origen_id;
    UPDATE public.cuentas_ahorro SET saldo = saldo + p_monto WHERE id = v_cuenta_destino_id;

    -- Registrar transferencia
    INSERT INTO public.transferencias (user_id, cuenta_origen_id, cuenta_destino_numero, monto, tipo, estado, descripcion)
    VALUES (p_user_id, p_cuenta_origen_id, p_cuenta_destino_numero, p_monto, p_tipo, 'exitoso', p_descripcion)
    RETURNING id INTO v_transferencia_id;

    RETURN jsonb_build_object(
        'success', TRUE,
        'transferencia_id', v_transferencia_id,
        'nuevo_saldo', (SELECT saldo FROM public.cuentas_ahorro WHERE id = p_cuenta_origen_id)
    );
END;
$$;

-- ═══════════════════════════════════════════════
-- RPC: Pagar servicio
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.pagar_servicio(
    p_user_id UUID,
    p_servicio_id UUID,
    p_codigo_suministro TEXT,
    p_monto NUMERIC,
    p_cuenta_origen_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_saldo NUMERIC;
    v_pago_id UUID;
BEGIN
    SELECT saldo INTO v_saldo
    FROM public.cuentas_ahorro
    WHERE id = p_cuenta_origen_id AND user_id = p_user_id
    FOR UPDATE;

    IF v_saldo IS NULL THEN
        RETURN jsonb_build_object('success', FALSE, 'error', 'Cuenta no encontrada');
    END IF;

    IF v_saldo < p_monto THEN
        RETURN jsonb_build_object('success', FALSE, 'error', 'Saldo insuficiente');
    END IF;

    UPDATE public.cuentas_ahorro SET saldo = saldo - p_monto WHERE id = p_cuenta_origen_id;

    INSERT INTO public.pagos_servicios (user_id, servicio_id, codigo_suministro, monto, cuenta_origen_id, estado)
    VALUES (p_user_id, p_servicio_id, p_codigo_suministro, p_monto, p_cuenta_origen_id, 'exitoso')
    RETURNING id INTO v_pago_id;

    RETURN jsonb_build_object(
        'success', TRUE,
        'pago_id', v_pago_id,
        'nuevo_saldo', (SELECT saldo FROM public.cuentas_ahorro WHERE id = p_cuenta_origen_id)
    );
END;
$$;

-- ═══════════════════════════════════════════════
-- RPC: Obtener tipo de cambio actual
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_tipos_cambio()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_result JSONB;
BEGIN
    SELECT jsonb_agg(jsonb_build_object(
        'moneda_origen', tc.moneda_origen,
        'moneda_destino', tc.moneda_destino,
        'compra', tc.tipo_compra,
        'venta', tc.tipo_venta,
        'actualizado', tc.updated_at
    )) INTO v_result
    FROM public.tipos_cambio tc
    ORDER BY tc.moneda_origen;

    RETURN COALESCE(v_result, '[]'::jsonb);
END;
$$;

-- ═══════════════════════════════════════════════
-- RPC: Solicitar adelanto de sueldo
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.solicitar_adelanto_sueldo(
    p_user_id UUID,
    p_monto NUMERIC,
    p_cuenta_destino_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_adelanto_id UUID;
BEGIN
    IF p_monto <= 0 OR p_monto > 5000 THEN
        RETURN jsonb_build_object('success', FALSE, 'error', 'Monto debe ser entre S/ 1 y S/ 5,000');
    END IF;

    INSERT INTO public.adelantos_sueldo (user_id, monto_solicitado, cuenta_destino_id, estado)
    VALUES (p_user_id, p_monto, p_cuenta_destino_id, 'pendiente')
    RETURNING id INTO v_adelanto_id;

    RETURN jsonb_build_object('success', TRUE, 'adelanto_id', v_adelanto_id, 'estado', 'pendiente');
END;
$$;

-- ═══════════════════════════════════════════════
-- RPC: Obtener historial de transferencias
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_historial_transferencias(p_user_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_result JSONB;
BEGIN
    SELECT jsonb_agg(jsonb_build_object(
        'id', t.id,
        'cuenta_origen', ca.numero_cuenta,
        'cuenta_destino', t.cuenta_destino_numero,
        'titular_destino', t.cuenta_destino_titular,
        'banco_destino', t.banco_destino,
        'monto', t.monto,
        'tipo', t.tipo,
        'estado', t.estado,
        'descripcion', t.descripcion,
        'fecha', t.created_at
    ) ORDER BY t.created_at DESC)
    INTO v_result
    FROM public.transferencias t
    LEFT JOIN public.cuentas_ahorro ca ON ca.id = t.cuenta_origen_id
    WHERE t.user_id = p_user_id;

    RETURN COALESCE(v_result, '[]'::jsonb);
END;
$$;

-- ═══════════════════════════════════════════════
-- RPC: Obtener historial de pagos de servicios
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_historial_pagos(p_user_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_result JSONB;
BEGIN
    SELECT jsonb_agg(jsonb_build_object(
        'id', ps.id,
        'servicio', sc.nombre,
        'codigo_suministro', ps.codigo_suministro,
        'monto', ps.monto,
        'estado', ps.estado,
        'referencia', ps.referencia,
        'fecha', ps.created_at
    ) ORDER BY ps.created_at DESC)
    INTO v_result
    FROM public.pagos_servicios ps
    JOIN public.servicios_catalogo sc ON sc.id = ps.servicio_id
    WHERE ps.user_id = p_user_id;

    RETURN COALESCE(v_result, '[]'::jsonb);
END;
$$;

-- ═══════════════════════════════════════════════
-- RPC: Obtener servicios disponibles
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_servicios_disponibles()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_result JSONB;
BEGIN
    SELECT jsonb_agg(jsonb_build_object(
        'id', sc.id,
        'codigo', sc.codigo,
        'nombre', sc.nombre,
        'tipo', sc.tipo
    ) ORDER BY sc.tipo, sc.nombre)
    INTO v_result
    FROM public.servicios_catalogo sc
    WHERE sc.activo = TRUE;

    RETURN COALESCE(v_result, '[]'::jsonb);
END;
$$;

-- ═══════════════════════════════════════════════
-- Actualizar get_dashboard_cliente: incluir más datos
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
    v_tipos_cambio JSONB;
    v_ultimas_transferencias JSONB;
    v_ultimos_pagos JSONB;
BEGIN
    SELECT COALESCE(pc.nombres || ' ' || pc.apellidos, u.raw_user_meta_data ->> 'full_name', 'Cliente')
    INTO v_nombre
    FROM auth.users u
    LEFT JOIN public.perfiles_clientes pc ON pc.user_id = u.id
    WHERE u.id = p_user_id;

    SELECT COALESCE(
        jsonb_agg(jsonb_build_object(
            'id', ca.id,
            'numero_cuenta', ca.numero_cuenta,
            'saldo', ca.saldo
        ) ORDER BY ca.created_at),
        '[]'::jsonb
    ) INTO v_cuentas
    FROM public.cuentas_ahorro ca
    WHERE ca.user_id = p_user_id;

    SELECT COALESCE(
        jsonb_agg(jsonb_build_object(
            'id', tc.id,
            'numero_tarjeta', tc.numero_tarjeta,
            'limite_credito', tc.limite_credito,
            'saldo_deuda', tc.saldo_deuda
        ) ORDER BY tc.created_at),
        '[]'::jsonb
    ) INTO v_tarjetas
    FROM public.tarjetas_credito tc
    WHERE tc.user_id = p_user_id;

    SELECT jsonb_agg(jsonb_build_object(
        'moneda_origen', tc.moneda_origen,
        'compra', tc.tipo_compra,
        'venta', tc.tipo_venta
    )) INTO v_tipos_cambio
    FROM (SELECT * FROM public.tipos_cambio tc LIMIT 1) tc;

    SELECT jsonb_agg(sub.r) INTO v_ultimas_transferencias
    FROM (
        SELECT jsonb_build_object(
            'tipo', t.tipo,
            'monto', t.monto,
            'estado', t.estado,
            'fecha', t.created_at
        ) AS r
        FROM public.transferencias t
        WHERE t.user_id = p_user_id
        ORDER BY t.created_at DESC LIMIT 5
    ) sub;

    SELECT jsonb_agg(sub.r) INTO v_ultimos_pagos
    FROM (
        SELECT jsonb_build_object(
            'servicio', sc.nombre,
            'monto', ps.monto,
            'estado', ps.estado,
            'fecha', ps.created_at
        ) AS r
        FROM public.pagos_servicios ps
        JOIN public.servicios_catalogo sc ON sc.id = ps.servicio_id
        WHERE ps.user_id = p_user_id
        ORDER BY ps.created_at DESC LIMIT 5
    ) sub;

    RETURN jsonb_build_object(
        'nombre', v_nombre,
        'cuentas_ahorro', v_cuentas,
        'tarjetas_credito', v_tarjetas,
        'tipos_cambio', COALESCE(v_tipos_cambio, '[]'::jsonb),
        'ultimas_transferencias', COALESCE(v_ultimas_transferencias, '[]'::jsonb),
        'ultimos_pagos', COALESCE(v_ultimos_pagos, '[]'::jsonb)
    );
END;
$$;

-- ═══════════════════════════════════════════════
-- RPC: Pagar tarjeta de crédito
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.pagar_tarjeta_credito(
    p_user_id UUID,
    p_tarjeta_id UUID,
    p_cuenta_origen_id UUID,
    p_monto NUMERIC
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_saldo NUMERIC;
    v_deuda_actual NUMERIC;
BEGIN
    SELECT saldo INTO v_saldo
    FROM public.cuentas_ahorro
    WHERE id = p_cuenta_origen_id AND user_id = p_user_id
    FOR UPDATE;

    IF v_saldo IS NULL THEN
        RETURN jsonb_build_object('success', FALSE, 'error', 'Cuenta no encontrada');
    END IF;

    SELECT saldo_deuda INTO v_deuda_actual
    FROM public.tarjetas_credito
    WHERE id = p_tarjeta_id AND user_id = p_user_id
    FOR UPDATE;

    IF v_deuda_actual IS NULL THEN
        RETURN jsonb_build_object('success', FALSE, 'error', 'Tarjeta no encontrada');
    END IF;

    IF p_monto > v_deuda_actual THEN
        RETURN jsonb_build_object('success', FALSE, 'error', 'El monto excede la deuda actual');
    END IF;

    IF v_saldo < p_monto THEN
        RETURN jsonb_build_object('success', FALSE, 'error', 'Saldo insuficiente en cuenta');
    END IF;

    UPDATE public.cuentas_ahorro SET saldo = saldo - p_monto WHERE id = p_cuenta_origen_id;
    UPDATE public.tarjetas_credito SET saldo_deuda = saldo_deuda - p_monto WHERE id = p_tarjeta_id;

    RETURN jsonb_build_object(
        'success', TRUE,
        'nuevo_saldo', (SELECT saldo FROM public.cuentas_ahorro WHERE id = p_cuenta_origen_id),
        'nueva_deuda', (SELECT saldo_deuda FROM public.tarjetas_credito WHERE id = p_tarjeta_id)
    );
END;
$$;

-- ═══════════════════════════════════════════════
-- RPC: Obtener agencias/sucursales
-- ═══════════════════════════════════════════════
CREATE OR REPLACE FUNCTION public.get_agencias()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_result JSONB;
BEGIN
    SELECT jsonb_agg(jsonb_build_object(
        'id', a.id,
        'codigo', a.codigo,
        'nombre', a.nombre,
        'tipo', a.tipo,
        'departamento', a.departamento,
        'provincia', a.provincia,
        'distrito', a.distrito,
        'direccion', a.direccion,
        'latitud', a.latitud,
        'longitud', a.longitud
    ) ORDER BY a.nombre)
    INTO v_result
    FROM public.agencias a;

    RETURN COALESCE(v_result, '[]'::jsonb);
END;
$$;

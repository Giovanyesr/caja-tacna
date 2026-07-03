-- Seed: Casos 1-5 del documento ENUNCIADOS_30_CASOS_CREDITO_FLUJO_MOVIL
-- EJECUTAR DESPUÉS de: node backend/seed_casos_001_005.js
-- Luego: supabase db query --linked -f supabase/seed_casos_001_005.sql

-- ════════════════════════════════════════════════════════════
-- 1. PERFILES DE CLIENTES
-- ════════════════════════════════════════════════════════════
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Anaximandro', 'Quispe', '40118120', 'bodega', 48, 'urbano', 2200, 900, 4500, 1, 'activo'
FROM auth.users u WHERE u.email = 'anaximandro.quispe@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Eulalia', 'Mamani', '41223341', 'restaurante', 36, 'urbano', 3000, 1400, 12000, 2, 'activo'
FROM auth.users u WHERE u.email = 'eulalia.mamani@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Teófilo', 'Huaman', '42330336', 'carpinteria', 60, 'urbano', 4200, 1800, 6000, 1, 'activo'
FROM auth.users u WHERE u.email = 'teofilo.huaman@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Casandra', 'Flores', '43440349', 'abarrotes', 84, 'urbano', 7000, 2600, 14000, 2, 'activo'
FROM auth.users u WHERE u.email = 'casandra.flores@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Demóstenes', 'Rojas', '40556071', 'ferreteria', 30, 'periurbano', 5200, 2100, 12000, 2, 'activo'
FROM auth.users u WHERE u.email = 'demostenes.rojas@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- ════════════════════════════════════════════════════════════
-- 2. CUENTAS DE AHORRO
-- ════════════════════════════════════════════════════════════
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-40118120-01', 1500.00
FROM auth.users u WHERE u.email = 'anaximandro.quispe@cajatacna.pe'
ON CONFLICT (numero_cuenta) DO NOTHING;

INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41223341-01', 3200.00
FROM auth.users u WHERE u.email = 'eulalia.mamani@cajatacna.pe'
ON CONFLICT (numero_cuenta) DO NOTHING;

INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-42330336-01', 5800.00
FROM auth.users u WHERE u.email = 'teofilo.huaman@cajatacna.pe'
ON CONFLICT (numero_cuenta) DO NOTHING;

INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-43440349-01', 9200.00
FROM auth.users u WHERE u.email = 'casandra.flores@cajatacna.pe'
ON CONFLICT (numero_cuenta) DO NOTHING;

INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-40556071-01', 4500.00
FROM auth.users u WHERE u.email = 'demostenes.rojas@cajatacna.pe'
ON CONFLICT (numero_cuenta) DO NOTHING;

-- ════════════════════════════════════════════════════════════
-- 3. MOVIMIENTOS MENSUALES (6 meses para scoring)
-- ════════════════════════════════════════════════════════════
DO $$
DECLARE
  v_uid UUID;
BEGIN
  -- Caso 1: Anaximandro
  SELECT id INTO v_uid FROM auth.users WHERE email = 'anaximandro.quispe@cajatacna.pe';
  FOR n IN 1..6 LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'), 2200+(random()*300)::INT, 900+(random()*200)::INT, 1100+(random()*300)::INT, 15+(random()*5)::INT, 3, 0)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;

  -- Caso 2: Eulalia
  SELECT id INTO v_uid FROM auth.users WHERE email = 'eulalia.mamani@cajatacna.pe';
  FOR n IN 1..6 LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'), 3000+(random()*500)::INT, 1400+(random()*300)::INT, 1500+(random()*400)::INT, 20+(random()*6)::INT, 3, 0)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;

  -- Caso 3: Teófilo
  SELECT id INTO v_uid FROM auth.users WHERE email = 'teofilo.huaman@cajatacna.pe';
  FOR n IN 1..6 LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'), 4200+(random()*600)::INT, 1800+(random()*300)::INT, 2200+(random()*500)::INT, 22+(random()*5)::INT, 4, 0)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;

  -- Caso 4: Casandra
  SELECT id INTO v_uid FROM auth.users WHERE email = 'casandra.flores@cajatacna.pe';
  FOR n IN 1..6 LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'), 7000+(random()*1000)::INT, 2600+(random()*400)::INT, 4000+(random()*800)::INT, 28+(random()*8)::INT, 4, 0)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;

  -- Caso 5: Demóstenes
  SELECT id INTO v_uid FROM auth.users WHERE email = 'demostenes.rojas@cajatacna.pe';
  FOR n IN 1..6 LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'), 5200+(random()*800)::INT, 2100+(random()*400)::INT, 2800+(random()*600)::INT, 25+(random()*6)::INT, 3, 0)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;
END;
$$;

-- ════════════════════════════════════════════════════════════
-- 4. CALCULAR SCORE TRANSACCIONAL para los 5 casos
-- ════════════════════════════════════════════════════════════
DO $$
DECLARE
  v_uid UUID;
BEGIN
  FOR v_uid IN (SELECT id FROM auth.users WHERE email LIKE '%.quispe@cajatacna.pe' OR email LIKE '%.mamani@cajatacna.pe' OR email LIKE '%.huaman@cajatacna.pe' OR email LIKE '%.flores@cajatacna.pe' OR email LIKE '%.rojas@cajatacna.pe') LOOP
    PERFORM public.calcular_score_transaccional(v_uid);
  END LOOP;
END;
$$;

-- ════════════════════════════════════════════════════════════
-- 5. SOLICITUDES DE CRÉDITO (casos 1-5)
-- ════════════════════════════════════════════════════════════

-- Caso 1: Anaximandro Quispe - APROBADO
-- Monto S/1,000 | 12 meses | TEA 43.92% | sin garantía | Capital trabajo
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
SELECT u.id, 'Anaximandro', 'Quispe', '40118120', '964110201', 'comercio', 'Bodega Don Anaxi', 'El Tambo', 4, 0, 2200, 900, 'Capital de trabajo: compra de mercadería', 1000.00, 12, 'PEN', 'mensual', 'sin_garantia', 3.075, 100.95, 1211.40, 211.40, 'enviado', 'EXP-C001', 4, 'Caso 1 - Buró NORMAL 1 entidad - APROBADO'
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe';

-- Caso 2: Eulalia Mamani - APROBADO
-- Monto S/3,000 | 12 meses | TEA 40.92% | sin garantía | Compra cocina
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
SELECT u.id, 'Eulalia', 'Mamani', '41223341', '964110202', 'servicios', 'Picanteria La Eulalia', 'Chilca', 3, 0, 3000, 1400, 'Compra de cocina industrial', 3000.00, 12, 'PEN', 'mensual', 'sin_garantia', 2.897, 299.59, 3595.08, 595.08, 'enviado', 'EXP-C002', 4, 'Caso 2 - Buró NORMAL 2 entidades - APROBADO'
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe';

-- Caso 3: Teófilo Huaman - APROBADO
-- Monto S/5,000 | 18 meses | TEA 43.92% | sin garantía | Maquinaria
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
SELECT u.id, 'Teófilo', 'Huaman', '42330336', '964110203', 'produccion', 'Maderas Huaman', 'Pilcomayo', 5, 0, 4200, 1800, 'Maquinaria: sierra y cepillo', 5000.00, 18, 'PEN', 'mensual', 'sin_garantia', 3.075, 366.02, 6588.36, 1588.36, 'enviado', 'EXP-C003', 4, 'Caso 3 - Buró NORMAL 1 entidad - APROBADO'
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe';

-- Caso 4: Casandra Flores - APROBADO
-- Monto S/8,000 | 6 meses | TEA 43.92% | sin garantía | Reposición stock
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
SELECT u.id, 'Casandra', 'Flores', '43440349', '964110204', 'comercio', 'Distribuidora Casandra', 'Huancayo', 7, 0, 7000, 2600, 'Reposición de stock por campaña', 8000.00, 6, 'PEN', 'mensual', 'sin_garantia', 3.075, 1480.73, 8884.38, 884.38, 'enviado', 'EXP-C004', 4, 'Caso 4 - Buró NORMAL 2 entidades - APROBADO'
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe';

-- Caso 5: Demóstenes Rojas - APROBADO
-- Monto S/10,000 | 12 meses | TEA 43.92% | hipotecaria | Ampliación local
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
SELECT u.id, 'Demóstenes', 'Rojas', '40556071', '964110205', 'comercio', 'Ferreteria El Constructor', 'San Agustín de Cajas', 2, 6, 5200, 2100, 'Ampliación de local', 10000.00, 12, 'PEN', 'mensual', 'hipotecaria', 3.075, 1009.46, 12113.52, 2113.52, 'enviado', 'EXP-C005', 4, 'Caso 5 - Buró NORMAL 2 entidades - APROBADO'
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe';

-- ════════════════════════════════════════════════════════════
-- 6. CONSULTAS BURÓ SIMULADAS
-- ════════════════════════════════════════════════════════════
INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT u.id, '40118120', 'Anaximandro Quispe', 'A', 1, 4500, 2700, 0, 'NORMAL - 1 entidad, deuda S/4,500, 0 días mora', FALSE, TRUE
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe';

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT u.id, '41223341', 'Eulalia Mamani', 'A', 2, 12000, 7200, 0, 'NORMAL - 2 entidades, deuda S/12,000, 0 días mora', FALSE, TRUE
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe';

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT u.id, '42330336', 'Teófilo Huaman', 'A', 1, 6000, 3600, 0, 'NORMAL - 1 entidad, deuda S/6,000, 0 días mora', FALSE, TRUE
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe';

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT u.id, '43440349', 'Casandra Flores', 'A', 2, 14000, 8400, 0, 'NORMAL - 2 entidades, deuda S/14,000, 0 días mora', FALSE, TRUE
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe';

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT u.id, '40556071', 'Demóstenes Rojas', 'A', 2, 12000, 7200, 0, 'NORMAL - 2 entidades, deuda S/12,000, 0 días mora', FALSE, TRUE
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe';

-- ════════════════════════════════════════════════════════════
-- VERIFICACIÓN
-- ════════════════════════════════════════════════════════════
SELECT 'perfiles_clientes' AS tabla, COUNT(*) AS registros FROM public.perfiles_clientes
WHERE dni IN ('40118120','41223341','42330336','43440349','40556071')
UNION ALL
SELECT 'cuentas_ahorro', COUNT(*) FROM public.cuentas_ahorro
WHERE numero_cuenta LIKE 'CTA-4%'
UNION ALL
SELECT 'movimientos_mensuales', COUNT(*) FROM public.movimientos_mensuales mm
WHERE EXISTS (SELECT 1 FROM auth.users u WHERE u.id = mm.user_id AND u.email LIKE '%@cajatacna.pe')
UNION ALL
SELECT 'solicitudes_credito', COUNT(*) FROM public.solicitudes_credito
WHERE numero_expediente LIKE 'EXP-C00%'
UNION ALL
SELECT 'consultas_buro', COUNT(*) FROM public.consultas_buro
WHERE documento IN ('40118120','41223341','42330336','43440349','40556071')
ORDER BY tabla;

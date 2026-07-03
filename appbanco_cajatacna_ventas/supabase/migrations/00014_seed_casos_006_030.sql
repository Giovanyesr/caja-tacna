-- Migration 00014: Seed data casos 6-30 + constraint fixes
-- NOTA: Las migraciones 00011-00013 deben aplicarse primero

-- ════════════════════════════════════════════════════════════
-- 0. FIX: tipo_negocio constraint (agregar tipos faltantes)
-- ════════════════════════════════════════════════════════════
ALTER TABLE public.solicitudes_credito
  DROP CONSTRAINT IF EXISTS solicitudes_credito_tipo_negocio_check;

ALTER TABLE public.solicitudes_credito
  ADD CONSTRAINT solicitudes_credito_tipo_negocio_check
  CHECK (tipo_negocio IN ('comercio','servicios','produccion','agropecuario','textil','transporte','bodega','taller','restaurante','ferreteria'));

-- ════════════════════════════════════════════════════════════
-- 1. ASEGURAR ASESOR DE NEGOCIO (Jessica Quispe, ASE-001)
-- ════════════════════════════════════════════════════════════
INSERT INTO public.asesores_negocio (id, user_id, agencia_id, codigo_asesor, especialidad, zona_asignada, meta_visitas_mes, meta_creditos_mes, meta_monto_mes, activo)
SELECT 'dddddddd-0001-0001-0001-000000000001', u.id, 'aaaaaaaa-0001-0001-0001-000000000001', 'ASE-001', 'microempresa', 'Huancayo centro, Cercado, San Carlos', 80, 25, 180000, TRUE
FROM auth.users u WHERE u.email = 'jessica.quispe@fieldiq.pe'
ON CONFLICT (id) DO NOTHING;

-- ════════════════════════════════════════════════════════════
-- 1. PERFILES DE CLIENTES (casos 6-30)
-- ════════════════════════════════════════════════════════════
-- Cada INSERT usa SELECT con el email para obtener el user_id desde auth.users

-- Caso 6: Hipatia Condori - DNI 41669066 - Textil - 54 meses - S/6,800 ingreso - S/2,900 gasto - S/6,000 deuda - 1 entidad
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Hipatia', 'Condori', '41669066', 'textil', 54, 'urbano', 6800, 2900, 6000, 1, 'activo'
FROM auth.users u WHERE u.email = 'hipatia.condori@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 7: Aníbal Vargas - DNI 43773379 - Transporte - 42 meses - S/9,500 ingreso - S/4,200 gasto - S/14,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Aníbal', 'Vargas', '43773379', 'transporte', 42, 'urbano', 9500, 4200, 14000, 2, 'activo'
FROM auth.users u WHERE u.email = 'anibal.vargas@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 8: Penélope Apaza - DNI 40886086 - Avícola - 72 meses - S/8,800 ingreso - S/3,600 gasto - S/6,000 deuda - 1 entidad
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Penélope', 'Apaza', '40886086', 'agropecuario', 72, 'rural', 8800, 3600, 6000, 1, 'activo'
FROM auth.users u WHERE u.email = 'penelope.apaza@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 9: Heráclito Ccahua - DNI 41990091 - Comercio - 96 meses - S/12,000 ingreso - S/5,000 gasto - S/12,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Heráclito', 'Ccahua', '41990091', 'comercio', 96, 'urbano', 12000, 5000, 12000, 2, 'activo'
FROM auth.users u WHERE u.email = 'heraclito.ccahua@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 10: Cleopatra Soto - DNI 43003039 - Farmacia - 66 meses - S/11,000 ingreso - S/4,400 gasto - S/14,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Cleopatra', 'Soto', '43003039', 'comercio', 66, 'urbano', 11000, 4400, 14000, 2, 'activo'
FROM auth.users u WHERE u.email = 'cleopatra.soto@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 11: Esquilo Ramos - DNI 40110010 - Bodega - 24 meses - S/1,900 ingreso - S/800 gasto - S/4,500 deuda - 1 entidad
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Esquilo', 'Ramos', '40110010', 'bodega', 24, 'urbano', 1900, 800, 4500, 1, 'activo'
FROM auth.users u WHERE u.email = 'esquilo.ramos@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 12: Ariadna Quispe - DNI 41226021 - Peluquería - 40 meses - S/3,300 ingreso - S/1,300 gasto - S/12,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Ariadna', 'Quispe', '41226021', 'servicios', 40, 'urbano', 3300, 1300, 12000, 2, 'activo'
FROM auth.users u WHERE u.email = 'ariadna.quispe@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 13: Sófocles Huanca - DNI 43336033 - Panadería - 58 meses - S/5,600 ingreso - S/2,300 gasto - S/0 deuda - 0 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Sófocles', 'Huanca', '43336033', 'produccion', 58, 'urbano', 5600, 2300, 0, 0, 'activo'
FROM auth.users u WHERE u.email = 'sofocles.huanca@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 14: Casiopea Torres - DNI 40550055 - Mecánica - 50 meses - S/7,400 ingreso - S/3,000 gasto - S/16,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Casiopea', 'Torres', '40550055', 'taller', 50, 'urbano', 7400, 3000, 16000, 2, 'activo'
FROM auth.users u WHERE u.email = 'casiopea.torres@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 15: Aristófanes Cruz - DNI 41669166 - Agropecuario - 78 meses - S/8,200 ingreso - S/3,300 gasto - S/6,000 deuda - 1 entidad
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Aristófanes', 'Cruz', '41669166', 'agropecuario', 78, 'rural', 8200, 3300, 6000, 1, 'activo'
FROM auth.users u WHERE u.email = 'aristofanes.cruz@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 16: Calipso Mendoza - DNI 43880088 - Calzado - 62 meses - S/7,900 ingreso - S/3,100 gasto - S/9,000 deuda - 1 entidad
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Calipso', 'Mendoza', '43880088', 'produccion', 62, 'urbano', 7900, 3100, 9000, 1, 'activo'
FROM auth.users u WHERE u.email = 'calipso.mendoza@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 17: Demetrio Quispe - DNI 40119020 - Comercio - 90 meses - S/11,500 ingreso - S/4,700 gasto - S/14,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Demetrio', 'Quispe', '40119020', 'comercio', 90, 'urbano', 11500, 4700, 14000, 2, 'activo'
FROM auth.users u WHERE u.email = 'demetrio.quispe2@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 18: Antígona Flores - DNI 41226126 - Restaurante - 70 meses - S/9,200 ingreso - S/3,900 gasto - S/6,000 deuda - 1 entidad
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Antígona', 'Flores', '41226126', 'restaurante', 70, 'urbano', 9200, 3900, 6000, 1, 'activo'
FROM auth.users u WHERE u.email = 'antigona.flores@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 19: Pitágoras Rojas - DNI 43339033 - Ferretería - 100 meses - S/13,000 ingreso - S/5,200 gasto - S/0 deuda - 0 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Pitágoras', 'Rojas', '43339033', 'ferreteria', 100, 'urbano', 13000, 5200, 0, 0, 'activo'
FROM auth.users u WHERE u.email = 'pitagoras.rojas@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 20: Berenice Apaza - DNI 40556056 - Textil - 46 meses - S/8,600 ingreso - S/3,500 gasto - S/6,000 deuda - 1 entidad
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Berenice', 'Apaza', '40556056', 'textil', 46, 'urbano', 8600, 3500, 6000, 1, 'activo'
FROM auth.users u WHERE u.email = 'berenice.apaza@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 21: Anaxágoras Huaman - DNI 43889089 - Transporte - 84 meses - S/14,000 ingreso - S/5,800 gasto - S/14,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Anaxágoras', 'Huaman', '43889089', 'transporte', 84, 'urbano', 14000, 5800, 14000, 2, 'activo'
FROM auth.users u WHERE u.email = 'anaxagoras.huaman@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 22: Clímene Vargas - DNI 41003001 - Avícola - 76 meses - S/13,500 ingreso - S/5,500 gasto - S/12,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Clímene', 'Vargas', '41003001', 'agropecuario', 76, 'rural', 13500, 5500, 12000, 2, 'activo'
FROM auth.users u WHERE u.email = 'climene.vargas@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 23: Epaminondas Soto - DNI 40115011 - Bodega - 28 meses - S/2,600 ingreso - S/1,000 gasto - S/12,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Epaminondas', 'Soto', '40115011', 'bodega', 28, 'urbano', 2600, 1000, 12000, 2, 'activo'
FROM auth.users u WHERE u.email = 'epaminondas.soto@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 24: Lisístrata Ramos - DNI 41336036 - Comercio - 52 meses - S/4,100 ingreso - S/1,700 gasto - S/6,000 deuda - 1 entidad
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Lisístrata', 'Ramos', '41336036', 'comercio', 52, 'urbano', 4100, 1700, 6000, 1, 'activo'
FROM auth.users u WHERE u.email = 'lisistrata.ramos@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 25: Filoctetes Cruz - DNI 41552052 - Restaurante - 18 meses - S/3,800 ingreso - S/2,200 gasto - S/18,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Filoctetes', 'Cruz', '41552052', 'restaurante', 18, 'urbano', 3800, 2200, 18000, 2, 'activo'
FROM auth.users u WHERE u.email = 'filoctetes.cruz@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 26: Calírroe Mendoza - DNI 41888088 - Calzado - 34 meses - S/5,000 ingreso - S/2,600 gasto - S/9,000 deuda - 1 entidad
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Calírroe', 'Mendoza', '41888088', 'produccion', 34, 'urbano', 5000, 2600, 9000, 1, 'activo'
FROM auth.users u WHERE u.email = 'calirroe.mendoza@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 27: Tucídides Quispe - DNI 42220022 - Ferretería - 40 meses - S/6,200 ingreso - S/2,900 gasto - S/18,000 deuda - 2 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Tucídides', 'Quispe', '42220022', 'ferreteria', 40, 'urbano', 6200, 2900, 18000, 2, 'activo'
FROM auth.users u WHERE u.email = 'tucidides.quispe@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 28: Aquiles Mamani - DNI 43337037 - Comercio - 60 meses - S/9,000 ingreso - S/3,600 gasto - S/40,000 deuda - 4 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Aquiles', 'Mamani', '43337037', 'comercio', 60, 'urbano', 9000, 3600, 40000, 4, 'activo'
FROM auth.users u WHERE u.email = 'aquiles.mamani@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 29: Medea Apaza - DNI 41884084 - Bodega - 22 meses - S/1,800 ingreso - S/1,100 gasto - S/25,000 deuda - 3 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Medea', 'Apaza', '41884084', 'bodega', 22, 'urbano', 1800, 1100, 25000, 3, 'activo'
FROM auth.users u WHERE u.email = 'medea.apaza@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- Caso 30: Esquines Rojas - DNI 43334034 - Transporte - 30 meses - S/7,000 ingreso - S/3,200 gasto - S/25,000 deuda - 3 entidades
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
SELECT u.id, 'Esquines', 'Rojas', '43334034', 'transporte', 30, 'urbano', 7000, 3200, 25000, 3, 'activo'
FROM auth.users u WHERE u.email = 'esquines.rojas@cajatacna.pe'
ON CONFLICT (user_id) DO NOTHING;

-- ════════════════════════════════════════════════════════════
-- 2. CUENTAS DE AHORRO (casos 6-30)
-- ════════════════════════════════════════════════════════════
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41669066-01', 5200 FROM auth.users u WHERE u.email = 'hipatia.condori@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-43773379-01', 8300 FROM auth.users u WHERE u.email = 'anibal.vargas@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-40886086-01', 7200 FROM auth.users u WHERE u.email = 'penelope.apaza@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41990091-01', 15000 FROM auth.users u WHERE u.email = 'heraclito.ccahua@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-43003039-01', 12800 FROM auth.users u WHERE u.email = 'cleopatra.soto@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-40110010-01', 800 FROM auth.users u WHERE u.email = 'esquilo.ramos@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41226021-01', 2800 FROM auth.users u WHERE u.email = 'ariadna.quispe@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-43336033-01', 6200 FROM auth.users u WHERE u.email = 'sofocles.huanca@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-40550055-01', 5800 FROM auth.users u WHERE u.email = 'casiopea.torres@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41669166-01', 9500 FROM auth.users u WHERE u.email = 'aristofanes.cruz@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-43880088-01', 6800 FROM auth.users u WHERE u.email = 'calipso.mendoza@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-40119020-01', 13500 FROM auth.users u WHERE u.email = 'demetrio.quispe2@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41226126-01', 7800 FROM auth.users u WHERE u.email = 'antigona.flores@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-43339033-01', 18000 FROM auth.users u WHERE u.email = 'pitagoras.rojas@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-40556056-01', 7200 FROM auth.users u WHERE u.email = 'berenice.apaza@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-43889089-01', 16200 FROM auth.users u WHERE u.email = 'anaxagoras.huaman@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41003001-01', 14800 FROM auth.users u WHERE u.email = 'climene.vargas@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-40115011-01', 2200 FROM auth.users u WHERE u.email = 'epaminondas.soto@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41336036-01', 3800 FROM auth.users u WHERE u.email = 'lisistrata.ramos@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41552052-01', 2500 FROM auth.users u WHERE u.email = 'filoctetes.cruz@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41888088-01', 4200 FROM auth.users u WHERE u.email = 'calirroe.mendoza@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-42220022-01', 7200 FROM auth.users u WHERE u.email = 'tucidides.quispe@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-43337037-01', 5800 FROM auth.users u WHERE u.email = 'aquiles.mamani@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-41884084-01', 1200 FROM auth.users u WHERE u.email = 'medea.apaza@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;
INSERT INTO public.cuentas_ahorro (user_id, numero_cuenta, saldo)
SELECT u.id, 'CTA-43334034-01', 8500 FROM auth.users u WHERE u.email = 'esquines.rojas@cajatacna.pe' ON CONFLICT (numero_cuenta) DO NOTHING;

-- ════════════════════════════════════════════════════════════
-- 3. MOVIMIENTOS MENSUALES (6 meses para scoring, casos 6-30)
-- ════════════════════════════════════════════════════════════
DO $$
DECLARE
  v_uid UUID;
  v_ingreso INT;
  v_gasto INT;
  v_trans INT;
  v_pp INT;
  v_pt INT;
BEGIN
  FOR v_uid, v_ingreso, v_gasto, v_trans, v_pp, v_pt IN
    SELECT pc.user_id,
      CASE pc.dni
        WHEN '41669066' THEN 6800 WHEN '43773379' THEN 9500 WHEN '40886086' THEN 8800
        WHEN '41990091' THEN 12000 WHEN '43003039' THEN 11000 WHEN '40110010' THEN 1900
        WHEN '41226021' THEN 3300 WHEN '43336033' THEN 5600 WHEN '40550055' THEN 7400
        WHEN '41669166' THEN 8200 WHEN '43880088' THEN 7900 WHEN '40119020' THEN 11500
        WHEN '41226126' THEN 9200 WHEN '43339033' THEN 13000 WHEN '40556056' THEN 8600
        WHEN '43889089' THEN 14000 WHEN '41003001' THEN 13500 WHEN '40115011' THEN 2600
        WHEN '41336036' THEN 4100 WHEN '41552052' THEN 3800 WHEN '41888088' THEN 5000
        WHEN '42220022' THEN 6200 WHEN '43337037' THEN 9000 WHEN '41884084' THEN 1800
        WHEN '43334034' THEN 7000
      END,
      CASE pc.dni
        WHEN '41669066' THEN 2900 WHEN '43773379' THEN 4200 WHEN '40886086' THEN 3600
        WHEN '41990091' THEN 5000 WHEN '43003039' THEN 4400 WHEN '40110010' THEN 800
        WHEN '41226021' THEN 1300 WHEN '43336033' THEN 2300 WHEN '40550055' THEN 3000
        WHEN '41669166' THEN 3300 WHEN '43880088' THEN 3100 WHEN '40119020' THEN 4700
        WHEN '41226126' THEN 3900 WHEN '43339033' THEN 5200 WHEN '40556056' THEN 3500
        WHEN '43889089' THEN 5800 WHEN '41003001' THEN 5500 WHEN '40115011' THEN 1000
        WHEN '41336036' THEN 1700 WHEN '41552052' THEN 2200 WHEN '41888088' THEN 2600
        WHEN '42220022' THEN 2900 WHEN '43337037' THEN 3600 WHEN '41884084' THEN 1100
        WHEN '43334034' THEN 3200
      END,
      CASE pc.dni
        WHEN '41669066' THEN 25 WHEN '43773379' THEN 30 WHEN '40886086' THEN 28
        WHEN '41990091' THEN 35 WHEN '43003039' THEN 32 WHEN '40110010' THEN 12
        WHEN '41226021' THEN 18 WHEN '43336033' THEN 22 WHEN '40550055' THEN 26
        WHEN '41669166' THEN 28 WHEN '43880088' THEN 26 WHEN '40119020' THEN 33
        WHEN '41226126' THEN 29 WHEN '43339033' THEN 36 WHEN '40556056' THEN 28
        WHEN '43889089' THEN 38 WHEN '41003001' THEN 36 WHEN '40115011' THEN 14
        WHEN '41336036' THEN 20 WHEN '41552052' THEN 18 WHEN '41888088' THEN 22
        WHEN '42220022' THEN 24 WHEN '43337037' THEN 28 WHEN '41884084' THEN 10
        WHEN '43334034' THEN 24
      END,
      CASE pc.dni
        WHEN '41669066' THEN 3 WHEN '43773379' THEN 3 WHEN '40886086' THEN 4
        WHEN '41990091' THEN 4 WHEN '43003039' THEN 3 WHEN '40110010' THEN 2
        WHEN '41226021' THEN 3 WHEN '43336033' THEN 4 WHEN '40550055' THEN 3
        WHEN '41669166' THEN 4 WHEN '43880088' THEN 3 WHEN '40119020' THEN 4
        WHEN '41226126' THEN 4 WHEN '43339033' THEN 5 WHEN '40556056' THEN 4
        WHEN '43889089' THEN 4 WHEN '41003001' THEN 4 WHEN '40115011' THEN 3
        WHEN '41336036' THEN 3 WHEN '41552052' THEN 2 WHEN '41888088' THEN 3
        WHEN '42220022' THEN 3 WHEN '43337037' THEN 3 WHEN '41884084' THEN 1
        WHEN '43334034' THEN 3
      END,
      CASE pc.dni
        WHEN '41669066' THEN 0 WHEN '43773379' THEN 1 WHEN '40886086' THEN 0
        WHEN '41990091' THEN 0 WHEN '43003039' THEN 1 WHEN '40110010' THEN 0
        WHEN '41226021' THEN 0 WHEN '43336033' THEN 0 WHEN '40550055' THEN 1
        WHEN '41669166' THEN 0 WHEN '43880088' THEN 1 WHEN '40119020' THEN 0
        WHEN '41226126' THEN 0 WHEN '43339033' THEN 0 WHEN '40556056' THEN 0
        WHEN '43889089' THEN 1 WHEN '41003001' THEN 0 WHEN '40115011' THEN 0
        WHEN '41336036' THEN 0 WHEN '41552052' THEN 1 WHEN '41888088' THEN 1
        WHEN '42220022' THEN 1 WHEN '43337037' THEN 2 WHEN '41884084' THEN 2
        WHEN '43334034' THEN 2
      END
    FROM public.perfiles_clientes pc
    WHERE pc.dni IN ('41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119020','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034')
  LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    SELECT v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'),
      (v_ingreso + (random()*v_ingreso*0.1)::INT),
      (v_gasto + (random()*v_gasto*0.15)::INT),
      ((v_ingreso - v_gasto) + (random()*(v_ingreso-v_gasto)*0.3)::INT),
      v_trans + (random()*5)::INT,
      v_pp, v_pt
    FROM generate_series(1,6) AS g(n)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;
END;
$$;

-- ════════════════════════════════════════════════════════════
-- 4. CALCULAR SCORE TRANSACCIONAL (casos 6-30)
-- ════════════════════════════════════════════════════════════
DO $$
DECLARE
  v_uid UUID;
BEGIN
  FOR v_uid IN
    SELECT pc.user_id FROM public.perfiles_clientes pc
    WHERE pc.dni IN ('41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119020','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034')
  LOOP
    PERFORM public.calcular_score_transaccional(v_uid);
  END LOOP;
END;
$$;

-- ════════════════════════════════════════════════════════════
-- 5. SOLICITUDES DE CRÉDITO (casos 6-30)
-- ════════════════════════════════════════════════════════════
-- asesor_id fijo = Jessica Quispe (bbbbbbbb-0001-0001-0001-000000000002)

-- Caso 6: Hipatia Condori - APROBADO - S/12,000 - 24m - TEA 40.92% - hipotecaria - Máquinas remalladoras - Cuota S/700.94
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Hipatia', 'Condori', '41669066', '964110206', 'textil', 'Confecciones Hipatia', 'El Tambo', 4, 6, 6800, 2900, 'Compra de máquinas remalladoras', 12000.00, 24, 'PEN', 'mensual', 'hipotecaria', 2.897, 700.94, 16822.56, 4822.56, 'enviado', 'EXP-C006', 4, 'Caso 6 - TEA 40.92% con seguro');

-- Caso 7: Aníbal Vargas - APROBADO - S/15,000 - 18m - TEA 43.92% - vehicular - Cuota inicial vehículo - Cuota S/1,098.07
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Aníbal', 'Vargas', '43773379', '964110207', 'transporte', 'Transportes Anibal', 'Concepción', 3, 6, 9500, 4200, 'Cuota inicial de vehículo de carga', 15000.00, 18, 'PEN', 'mensual', 'prendaria', 3.075, 1098.07, 19765.26, 4765.26, 'enviado', 'EXP-C007', 4, 'Caso 7 - TEA 43.92% sin seguro');

-- Caso 8: Penélope Apaza - APROBADO - S/18,000 - 24m - TEA 43.92% - hipotecaria - Ampliación galpón - Cuota S/1,072.10
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Penélope', 'Apaza', '40886086', '964110208', 'agropecuario', 'Granja Penélope', 'Sapallanga', 6, 0, 8800, 3600, 'Ampliación de galpón', 18000.00, 24, 'PEN', 'mensual', 'hipotecaria', 3.075, 1072.10, 25730.40, 7730.40, 'enviado', 'EXP-C008', 4, 'Caso 8 - TEA 43.92% sin seguro');

-- Caso 9: Heráclito Ccahua - APROBADO - S/20,000 - 36m - TEA 43.92% - hipotecaria - Nueva sucursal - Cuota S/927.12
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Heráclito', 'Ccahua', '41990091', '964110209', 'comercio', 'Importaciones Heraclito', 'Huancayo', 8, 0, 12000, 5000, 'Capital para nueva sucursal', 20000.00, 36, 'PEN', 'mensual', 'hipotecaria', 3.075, 927.12, 33376.32, 13376.32, 'enviado', 'EXP-C009', 4, 'Caso 9 - TEA 43.92% sin seguro');

-- Caso 10: Cleopatra Soto - APROBADO - S/25,000 - 24m - TEA 40.92% - hipotecaria - Equipamiento farmacia - Cuota S/1,460.29
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Cleopatra', 'Soto', '43003039', '964110210', 'comercio', 'Botica Cleopatra', 'Chupaca', 5, 6, 11000, 4400, 'Equipamiento y stock farmacéutico', 25000.00, 24, 'PEN', 'mensual', 'hipotecaria', 2.897, 1460.29, 35046.96, 10046.96, 'enviado', 'EXP-C010', 4, 'Caso 10 - TEA 40.92% con seguro');

-- Caso 11: Esquilo Ramos - APROBADO - S/2,000 - 12m - TEA 43.92% - sin garantía - Congeladora - Cuota S/201.89
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Esquilo', 'Ramos', '40110010', '964110211', 'bodega', 'Minimarket Esquilo', 'Huayucachi', 2, 0, 1900, 800, 'Compra de congeladora', 2000.00, 12, 'PEN', 'mensual', 'sin_garantia', 3.075, 201.89, 2422.68, 422.68, 'enviado', 'EXP-C011', 4, 'Caso 11 - TEA 43.92% sin seguro');

-- Caso 12: Ariadna Quispe - APROBADO - S/4,000 - 18m - TEA 43.92% - sin garantía - Mobiliario salón - Cuota S/292.82
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Ariadna', 'Quispe', '41226021', '964110212', 'servicios', 'Estilos Ariadna', 'El Tambo', 3, 4, 3300, 1300, 'Mobiliario y equipos de salón', 4000.00, 18, 'PEN', 'mensual', 'sin_garantia', 3.075, 292.82, 5270.76, 1270.76, 'enviado', 'EXP-C012', 4, 'Caso 12 - TEA 43.92% sin seguro');

-- Caso 13: Sófocles Huanca - APROBADO - S/6,000 - 12m - TEA 40.92% - sin garantía - Horno rotativo - Cuota S/599.17
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Sófocles', 'Huanca', '43336033', '964110213', 'produccion', 'Panaderia Sofocles', 'Sicaya', 4, 10, 5600, 2300, 'Horno rotativo', 6000.00, 12, 'PEN', 'mensual', 'sin_garantia', 2.897, 599.17, 7190.04, 1190.04, 'enviado', 'EXP-C013', 4, 'Caso 13 - TEA 40.92% con seguro');

-- Caso 14: Casiopea Torres - APROBADO - S/7,500 - 6m - TEA 43.92% - sin garantía - Herramienta neumática - Cuota S/1,388.18
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Casiopea', 'Torres', '40550055', '964110214', 'taller', 'Taller Casiopea', 'Pilcomayo', 4, 2, 7400, 3000, 'Herramienta neumática', 7500.00, 6, 'PEN', 'mensual', 'sin_garantia', 3.075, 1388.18, 8329.08, 829.08, 'enviado', 'EXP-C014', 4, 'Caso 14 - Buró DEFICIENTE');

-- Caso 15: Aristófanes Cruz - APROBADO - S/9,000 - 24m - TEA 43.92% - hipotecaria - Campaña agrícola - Cuota S/536.05
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Aristófanes', 'Cruz', '41669166', '964110215', 'agropecuario', 'Insumos Aristofanes', 'Orcotuna', 6, 6, 8200, 3300, 'Capital para campaña agrícola', 9000.00, 24, 'PEN', 'mensual', 'hipotecaria', 3.075, 536.05, 12865.20, 3865.20, 'enviado', 'EXP-C015', 4, 'Caso 15 - TEA 43.92% sin seguro');

-- Caso 16: Calipso Mendoza - APROBADO - S/11,000 - 18m - TEA 40.92% - hipotecaria - Cuero y maquinaria - Cuota S/793.03
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Calipso', 'Mendoza', '43880088', '964110216', 'produccion', 'Calzados Calipso', 'Huancayo', 5, 2, 7900, 3100, 'Compra de cuero y maquinaria', 11000.00, 18, 'PEN', 'mensual', 'hipotecaria', 2.897, 793.03, 14274.54, 3274.54, 'enviado', 'EXP-C016', 4, 'Caso 16 - TEA 40.92% con seguro');

-- Caso 17: Demetrio Quispe - APROBADO - S/13,500 - 12m - TEA 43.92% - hipotecaria - Inventario mayorista - Cuota S/1,362.77
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Demetrio', 'Quispe', '40119020', '964110217', 'comercio', 'Mayorista Demetrio', 'Jauja', 7, 6, 11500, 4700, 'Reposición de inventario mayorista', 13500.00, 12, 'PEN', 'mensual', 'hipotecaria', 3.075, 1362.77, 16353.24, 2853.24, 'enviado', 'EXP-C017', 4, 'Caso 17 - TEA 43.92% sin seguro');

-- Caso 18: Antígona Flores - APROBADO - S/16,000 - 36m - TEA 43.92% - hipotecaria - Ampliación y remodelación - Cuota S/741.70
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Antígona', 'Flores', '41226126', '964110218', 'restaurante', 'Recreo Antigona', 'Concepción', 5, 10, 9200, 3900, 'Ampliación y remodelación', 16000.00, 36, 'PEN', 'mensual', 'hipotecaria', 3.075, 741.70, 26701.20, 10701.20, 'enviado', 'EXP-C018', 4, 'Caso 18 - TEA 43.92% sin seguro');

-- Caso 19: Pitágoras Rojas - APROBADO - S/17,000 - 24m - TEA 40.92% - hipotecaria - Stock estructural - Cuota S/993.00
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Pitágoras', 'Rojas', '43339033', '964110219', 'ferreteria', 'Ferreteria Pitagoras', 'El Tambo', 8, 4, 13000, 5200, 'Compra de stock estructural', 17000.00, 24, 'PEN', 'mensual', 'hipotecaria', 2.897, 993.00, 23832.00, 6832.00, 'enviado', 'EXP-C019', 4, 'Caso 19 - TEA 40.92% con seguro');

-- Caso 20: Berenice Apaza - APROBADO - S/19,000 - 18m - TEA 43.92% - hipotecaria - Maquinaria tejido - Cuota S/1,390.89
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Berenice', 'Apaza', '40556056', '964110220', 'textil', 'Tejidos Berenice', 'San Jerónimo de Tunan', 3, 10, 8600, 3500, 'Maquinaria de tejido plano', 19000.00, 18, 'PEN', 'mensual', 'hipotecaria', 3.075, 1390.89, 25036.02, 6036.02, 'enviado', 'EXP-C020', 4, 'Caso 20 - TEA 43.92% sin seguro');

-- Caso 21: Anaxágoras Huaman - APROBADO - S/22,000 - 36m - TEA 43.92% - vehicular - Cuota inicial camión - Cuota S/1,019.83
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Anaxágoras', 'Huaman', '43889089', '964110221', 'transporte', 'Carga Anaxagoras', 'Huancayo', 7, 0, 14000, 5800, 'Cuota inicial de camión', 22000.00, 36, 'PEN', 'mensual', 'prendaria', 3.075, 1019.83, 36713.88, 14713.88, 'enviado', 'EXP-C021', 4, 'Caso 21 - TEA 43.92% sin seguro');

-- Caso 22: Clímene Vargas - APROBADO - S/24,000 - 24m - TEA 40.92% - hipotecaria - Equipamiento planta - Cuota S/1,401.88
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Clímene', 'Vargas', '41003001', '964110222', 'agropecuario', 'Avicola Climene', 'Sapallanga', 6, 4, 13500, 5500, 'Equipamiento de planta', 24000.00, 24, 'PEN', 'mensual', 'hipotecaria', 2.897, 1401.88, 33645.12, 9645.12, 'enviado', 'EXP-C022', 4, 'Caso 22 - TEA 40.92% con seguro');

-- Caso 23: Epaminondas Soto - APROBADO - S/1,500 - 6m - TEA 43.92% - sin garantía - Vitrinas - Cuota S/277.64
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Epaminondas', 'Soto', '40115011', '964110223', 'bodega', 'Bodega Epaminondas', 'Pucara', 2, 4, 2600, 1000, 'Compra de vitrinas', 1500.00, 6, 'PEN', 'mensual', 'sin_garantia', 3.075, 277.64, 1665.84, 165.84, 'enviado', 'EXP-C023', 4, 'Caso 23 - TEA 43.92% sin seguro');

-- Caso 24: Lisístrata Ramos - APROBADO - S/3,500 - 12m - TEA 43.92% - sin garantía - Capital trabajo - Cuota S/353.31
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Lisístrata', 'Ramos', '41336036', '964110224', 'comercio', 'Variedades Lisistrata', 'Huancayo', 4, 4, 4100, 1700, 'Capital de trabajo', 3500.00, 12, 'PEN', 'mensual', 'sin_garantia', 3.075, 353.31, 4239.72, 739.72, 'enviado', 'EXP-C024', 4, 'Caso 24 - TEA 43.92% sin seguro');

-- Caso 25: Filoctetes Cruz - CONDICIONADO - S/11,000 solicita (aprobado S/7,000) - 18m - TEA 40.92% - sin garantía - Ampliación local - Cuota S/793.03 (S/504.66 con monto condicionado)
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Filoctetes', 'Cruz', '41552052', '964110225', 'restaurante', 'Cevicheria Filoctetes', 'Chilca', 1, 6, 3800, 2200, 'Ampliación de local nuevo', 11000.00, 18, 'PEN', 'mensual', 'sin_garantia', 2.897, 793.03, 14274.54, 3274.54, 'enviado', 'EXP-C025', 4, 'Caso 25 - CONDICIONADO - Monto aprobado S/7,000 - Cuota S/504.66');

-- Caso 26: Calírroe Mendoza - CONDICIONADO - S/16,000 solicita (aprobado S/10,000) - 24m - TEA 43.92% - hipotecaria - Maquinaria - Cuota S/952.98 (S/595.61 condicionado)
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Calírroe', 'Mendoza', '41888088', '964110226', 'produccion', 'Calzados Calirroe', 'El Tambo', 2, 10, 5000, 2600, 'Maquinaria de mayor capacidad', 16000.00, 24, 'PEN', 'mensual', 'hipotecaria', 3.075, 952.98, 22871.52, 6871.52, 'enviado', 'EXP-C026', 4, 'Caso 26 - CONDICIONADO - Monto aprobado S/10,000 - Cuota S/595.61');

-- Caso 27: Tucídides Quispe - CONDICIONADO - S/20,000 solicita (aprobado S/14,000) - 24m - TEA 40.92% - hipotecaria - Stock y montacarga - Cuota S/1,168.23 (S/817.76 condicionado)
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Tucídides', 'Quispe', '42220022', '964110227', 'ferreteria', 'Ferreteria Tucidides', 'Concepción', 3, 4, 6200, 2900, 'Compra de stock y montacarga', 20000.00, 24, 'PEN', 'mensual', 'hipotecaria', 2.897, 1168.23, 28037.52, 8037.52, 'enviado', 'EXP-C027', 4, 'Caso 27 - CONDICIONADO - Monto aprobado S/14,000 - Cuota S/817.76');

-- Caso 28: Aquiles Mamani - RECHAZADO (lista de inhabilitados) - S/15,000 - 24m - TEA 43.92% - hipotecaria - Capital trabajo - Cuota S/893.42
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Aquiles', 'Mamani', '43337037', '964110228', 'comercio', 'Comercial Aquiles', 'Huancayo', 5, 0, 9000, 3600, 'Capital de trabajo', 15000.00, 24, 'PEN', 'mensual', 'hipotecaria', 3.075, 893.42, 21442.08, 6442.08, 'enviado', 'EXP-C028', 4, 'Caso 28 - RECHAZADO - Lista de inhabilitados - Buró PÉRDIDA');

-- Caso 29: Medea Apaza - RECHAZADO (pre-evaluación NO_PROCEDE) - S/14,000 - 18m - TEA 43.92% - sin garantía - Camioneta reparto - Cuota S/1,024.87
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Medea', 'Apaza', '41884084', '964110229', 'bodega', 'Bodega Medea', 'Pilcomayo', 1, 10, 1800, 1100, 'Compra de camioneta para reparto', 14000.00, 18, 'PEN', 'mensual', 'sin_garantia', 3.075, 1024.87, 18447.66, 4447.66, 'enviado', 'EXP-C029', 4, 'Caso 29 - RECHAZADO - Pre-evaluación NO_PROCEDE - Buró DUDOSO');

-- Caso 30: Esquines Rojas - RECHAZADO (buró DUDOSO) - S/30,000 - 24m - TEA 43.92% - vehicular - Unidad transporte - Cuota S/1,786.83
INSERT INTO public.solicitudes_credito (asesor_id, nombres, apellidos, documento, telefono, tipo_negocio, nombre_negocio, direccion_negocio, antiguedad_anos, antiguedad_meses, ingresos_estimados, gastos_mensuales, destino_credito, monto_solicitado, plazo_meses, moneda, tipo_cuota, garantia, tasa_mensual, cuota_estimada, total_pagar, costo_financiero, estado, numero_expediente, paso_alcanzado, observaciones)
VALUES ('bbbbbbbb-0001-0001-0001-000000000002', 'Esquines', 'Rojas', '43334034', '964110230', 'transporte', 'Fletes Esquines', 'Jauja', 2, 6, 7000, 3200, 'Compra de unidad de transporte', 30000.00, 24, 'PEN', 'mensual', 'prendaria', 3.075, 1786.83, 42883.92, 12883.92, 'enviado', 'EXP-C030', 4, 'Caso 30 - RECHAZADO - Buró DUDOSO 95 días mora');

-- ════════════════════════════════════════════════════════════
-- 6. RUTAS PLANIFICADAS (para que aparezcan en cartera del día)
-- ════════════════════════════════════════════════════════════
INSERT INTO public.rutas_planificadas (asesor_id, fecha_ruta, cliente_user_id, tipo_visita, estado, solicitud_id, monto_estimado)
SELECT (SELECT an.id FROM public.asesores_negocio an JOIN auth.users au ON au.id = an.user_id AND au.email = 'jessica.quispe@fieldiq.pe'), CURRENT_DATE, pc.user_id, 'nueva_solicitud', 'pendiente', sc.id, sc.monto_solicitado
FROM public.perfiles_clientes pc
JOIN public.solicitudes_credito sc ON sc.documento = pc.dni
WHERE sc.estado = 'enviado'
AND NOT EXISTS (SELECT 1 FROM public.rutas_planificadas rp WHERE rp.solicitud_id = sc.id);

-- ════════════════════════════════════════════════════════════
-- 7. CONSULTAS BURÓ SIMULADAS (pre-creadas para agilizar)
-- ════════════════════════════════════════════════════════════
-- Solo para casos que no las tengan ya
INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '41669066', 'Hipatia Condori', 'A', 1, 6000, 3600, 0, 'NORMAL - 1 entidad, deuda S/6,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '41669066');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '43773379', 'Aníbal Vargas', 'A', 2, 14000, 8400, 0, 'NORMAL - 2 entidades, deuda S/14,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '43773379');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '40886086', 'Penélope Apaza', 'A', 1, 6000, 3600, 0, 'NORMAL - 1 entidad, deuda S/6,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '40886086');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '41990091', 'Heráclito Ccahua', 'A', 2, 12000, 7200, 0, 'NORMAL - 2 entidades, deuda S/12,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '41990091');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '43003039', 'Cleopatra Soto', 'A', 2, 14000, 8400, 0, 'NORMAL - 2 entidades, deuda S/14,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '43003039');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '40110010', 'Esquilo Ramos', 'A', 1, 4500, 2700, 0, 'NORMAL - 1 entidad, deuda S/4,500, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '40110010');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '41226021', 'Ariadna Quispe', 'A', 2, 12000, 7200, 0, 'NORMAL - 2 entidades, deuda S/12,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '41226021');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '43336033', 'Sófocles Huanca', 'A', 0, 0, 0, 0, 'NORMAL - 0 entidades, deuda S/0, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '43336033');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '40550055', 'Casiopea Torres', 'C', 2, 16000, 9600, 45, 'DEFICIENTE - 2 entidades, deuda S/16,000, 45 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '40550055');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '41669166', 'Aristófanes Cruz', 'A', 1, 6000, 3600, 0, 'NORMAL - 1 entidad, deuda S/6,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '41669166');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '43880088', 'Calipso Mendoza', 'B', 1, 9000, 5400, 20, 'CPP - 1 entidad, deuda S/9,000, 20 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '43880088');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '40119020', 'Demetrio Quispe', 'A', 2, 14000, 8400, 0, 'NORMAL - 2 entidades, deuda S/14,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '40119020');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '41226126', 'Antígona Flores', 'A', 1, 6000, 3600, 0, 'NORMAL - 1 entidad, deuda S/6,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '41226126');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '43339033', 'Pitágoras Rojas', 'A', 0, 0, 0, 0, 'NORMAL - 0 entidades, deuda S/0, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '43339033');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '40556056', 'Berenice Apaza', 'A', 1, 6000, 3600, 0, 'NORMAL - 1 entidad, deuda S/6,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '40556056');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '43889089', 'Anaxágoras Huaman', 'A', 2, 14000, 8400, 0, 'NORMAL - 2 entidades, deuda S/14,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '43889089');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '41003001', 'Clímene Vargas', 'A', 2, 12000, 7200, 0, 'NORMAL - 2 entidades, deuda S/12,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '41003001');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '40115011', 'Epaminondas Soto', 'A', 2, 12000, 7200, 0, 'NORMAL - 2 entidades, deuda S/12,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '40115011');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '41336036', 'Lisístrata Ramos', 'A', 1, 6000, 3600, 0, 'NORMAL - 1 entidad, deuda S/6,000, 0 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '41336036');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '41552052', 'Filoctetes Cruz', 'B', 2, 18000, 10800, 15, 'CPP - 2 entidades, deuda S/18,000, 15 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '41552052');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '41888088', 'Calírroe Mendoza', 'B', 1, 9000, 5400, 20, 'CPP - 1 entidad, deuda S/9,000, 20 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '41888088');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '42220022', 'Tucídides Quispe', 'B', 2, 18000, 10800, 15, 'CPP - 2 entidades, deuda S/18,000, 15 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '42220022');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '43337037', 'Aquiles Mamani', NULL, 4, 40000, 24000, 210, 'PERDIDA - 4 entidades, deuda S/40,000, 210 días mora - EN LISTA DE INHABILITADOS', TRUE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '43337037');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '41884084', 'Medea Apaza', 'D', 3, 25000, 15000, 95, 'DUDOSO - 3 entidades, deuda S/25,000, 95 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '41884084');

INSERT INTO public.consultas_buro (asesor_id, documento, nombre_cliente, calificacion_sbs, entidades_deuda, deuda_total, mayor_deuda, dias_mayor_mora, interpretacion, en_lista_negra, consentimiento_ok)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', '43334034', 'Esquines Rojas', 'D', 3, 25000, 15000, 95, 'DUDOSO - 3 entidades, deuda S/25,000, 95 días mora', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.consultas_buro WHERE documento = '43334034');

-- ════════════════════════════════════════════════════════════
-- 8. VERIFICACIÓN
-- ════════════════════════════════════════════════════════════
SELECT 'perfiles_clientes (6-30)' AS tabla, COUNT(*) AS registros FROM public.perfiles_clientes
WHERE dni IN ('41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119020','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034')
UNION ALL
SELECT 'solicitudes_credito (6-30)', COUNT(*) FROM public.solicitudes_credito
WHERE numero_expediente LIKE 'EXP-C0%' AND numero_expediente NOT IN ('EXP-C001','EXP-C002','EXP-C003','EXP-C004','EXP-C005')
UNION ALL
SELECT 'consultas_buro (6-30)', COUNT(*) FROM public.consultas_buro
WHERE documento IN ('41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119020','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034')
ORDER BY tabla;

-- Seed: Datos demo para Fuerza de Ventas
-- NOTA: Los usuarios auth.users se crean via Admin API (node backend/recreate_users.js),
-- NO via INSERT directo (GoTrue requiere registros internos que el INSERT directo no crea).
-- Ejecutar primero: node backend/recreate_users.js
-- Luego este seed para datos públicos.

-- ════════════════════════════════════════════════════════════
-- 2. AGENCIAS
-- ════════════════════════════════════════════════════════════
INSERT INTO public.agencias (id, codigo, nombre, tipo, departamento, provincia, distrito, direccion, latitud, longitud)
VALUES
  ('aaaaaaaa-0001-0001-0001-000000000001', 'HYO-01','Agencia Huancayo Principal','agencia','Junín','Huancayo','Huancayo','Jr. Ancash 745, Huancayo', -12.0653, -75.2049),
  ('aaaaaaaa-0001-0001-0001-000000000002', 'HYO-02','Agencia El Tambo','agencia','Junín','Huancayo','El Tambo','Av. Ferrocarril 1250, El Tambo', -12.0445, -75.2112),
  ('aaaaaaaa-0001-0001-0001-000000000003', 'HYO-03','Agencia Chilca','agencia','Junín','Huancayo','Chilca','Jr. Lima 320, Chilca', -12.0820, -75.2120),
  ('aaaaaaaa-0001-0001-0001-000000000004', 'HYO-04','Agencia Chupaca','oficina_especial','Junín','Chupaca','Chupaca','Jr. Grau 180, Chupaca', -12.0580, -75.2860),
  ('aaaaaaaa-0001-0001-0001-000000000005', 'HYO-05','Ventanilla Concepción','ventanilla','Junín','Concepción','Concepción','Jr. 9 de Julio 410, Concepción', -11.9153, -75.3142)
ON CONFLICT (id) DO NOTHING;

-- ════════════════════════════════════════════════════════════
-- 3. ASESORES DE NEGOCIO
-- ════════════════════════════════════════════════════════════
INSERT INTO public.asesores_negocio (id, user_id, agencia_id, codigo_asesor, especialidad, zona_asignada, meta_visitas_mes, meta_creditos_mes, meta_monto_mes, activo)
VALUES
  ('dddddddd-0001-0001-0001-000000000001', 'bbbbbbbb-0001-0001-0001-000000000002', 'aaaaaaaa-0001-0001-0001-000000000001', 'ASE-001', 'microempresa', 'Huancayo centro, Cercado, San Carlos', 80, 25, 180000, TRUE),
  ('dddddddd-0001-0001-0001-000000000002', 'bbbbbbbb-0001-0001-0001-000000000003', 'aaaaaaaa-0001-0001-0001-000000000002', 'ASE-002', 'microempresa', 'El Tambo, Huancán, Pilcomayo', 80, 25, 180000, TRUE),
  ('dddddddd-0001-0001-0001-000000000003', 'bbbbbbbb-0001-0001-0001-000000000004', 'aaaaaaaa-0001-0001-0001-000000000003', 'ASE-003', 'agropecuario', 'Chilca, Sicaya, Orcotuna', 60, 18, 120000, TRUE),
  ('dddddddd-0001-0001-0001-000000000004', 'bbbbbbbb-0001-0001-0001-000000000005', 'aaaaaaaa-0001-0001-0001-000000000004', 'ASE-004', 'agropecuario', 'Chupaca, Ahuac, Chongos Bajo', 60, 18, 100000, TRUE)
ON CONFLICT (id) DO NOTHING;

-- ════════════════════════════════════════════════════════════
-- 4. PERFILES DE CLIENTES
-- ════════════════════════════════════════════════════════════
INSERT INTO public.perfiles_clientes (user_id, nombres, apellidos, tipo_negocio, antiguedad_negocio, local_propio, zona_negocio, ingreso_mensual_est, gasto_mensual_est, deuda_actual, entidades_deuda, estado_cliente)
VALUES
  ('cccccccc-0001-0001-0001-000000000001','Rosa','Condori Mamani','bodega',48,TRUE,'urbano',3500,1800,5000,1,'activo'),
  ('cccccccc-0001-0001-0001-000000000002','Juan','Huanca Quispe','ferreteria',72,TRUE,'urbano',7200,3500,15000,2,'activo'),
  ('cccccccc-0001-0001-0001-000000000003','María','Paucar Flores','restaurante',36,TRUE,'urbano',4800,2500,8000,1,'activo'),
  ('cccccccc-0001-0001-0001-000000000004','Pedro','Asto Ccanto','transporte',60,FALSE,'periurbano',5500,2800,12000,2,'activo'),
  ('cccccccc-0001-0001-0001-000000000005','Luz','Ccari Huamán','confecciones',30,TRUE,'urbano',3200,1600,4000,1,'activo'),
  ('cccccccc-0001-0001-0001-000000000006','Efraín','Ramos Taipe','agro',84,TRUE,'rural',4500,2200,20000,3,'activo'),
  ('cccccccc-0001-0001-0001-000000000007','Flora','Ayala Lazo','bodega',24,FALSE,'periurbano',2800,1700,6000,2,'activo'),
  ('cccccccc-0001-0001-0001-000000000008','Clemente','Yali Quispe','agro',96,TRUE,'rural',6000,3000,18000,2,'activo'),
  ('cccccccc-0001-0001-0001-000000000009','Elvira','Sulca Condezo','comercio',18,FALSE,'periurbano',2500,1500,5000,2,'activo'),
  ('cccccccc-0001-0001-0001-000000000010','Wilmer','Ore Cuadros','taller',42,TRUE,'periurbano',4200,2100,10000,1,'activo'),
  ('cccccccc-0001-0001-0001-000000000011','Nelly','Zuñiga Pozo','bodega',12,FALSE,'periurbano',1900,1400,8000,3,'activo'),
  ('cccccccc-0001-0001-0001-000000000012','Santos','Meza Palian','agro',24,FALSE,'rural',3000,2000,15000,4,'activo'),
  ('cccccccc-0001-0001-0001-000000000013','Olinda','Taipe Cóndor','comercio',8,FALSE,'rural',2200,1800,10000,3,'prospecto'),
  ('cccccccc-0001-0001-0001-000000000014','Teófilo','Ccente Huayta','taller',15,FALSE,'periurbano',2600,2000,12000,3,'activo'),
  ('cccccccc-0001-0001-0001-000000000015','Máxima','Rojas Tello','confecciones',6,FALSE,'rural',1800,1400,5000,2,'prospecto'),
  ('cccccccc-0001-0001-0001-000000000016','Víctor','Huari Limaylla','ferreteria',36,TRUE,'urbano',5800,2800,0,0,'prospecto'),
  ('cccccccc-0001-0001-0001-000000000017','Gladys','Pumacayo Soto','restaurante',24,TRUE,'urbano',4200,2100,0,0,'prospecto'),
  ('cccccccc-0001-0001-0001-000000000018','Cirilo','Chávez Pariona','agro',48,TRUE,'rural',3800,1900,0,0,'prospecto'),
  ('cccccccc-0001-0001-0001-000000000019','Hermelinda','Llanos Matos','bodega',30,FALSE,'periurbano',2900,1700,0,0,'prospecto'),
  ('cccccccc-0001-0001-0001-000000000020','Agustín','Salcedo Hinostroza','transporte',60,TRUE,'periurbano',6500,3200,8000,1,'activo')
ON CONFLICT (user_id) DO NOTHING;

-- ════════════════════════════════════════════════════════════
-- 5. MOVIMIENTOS MENSUALES (6 meses)
-- ════════════════════════════════════════════════════════════

-- Clientes 1-5: buen historial
DO $$
DECLARE
  v_uid UUID;
  v_cred NUMERIC;
  v_deb NUMERIC;
  v_saldo NUMERIC;
  v_txn INTEGER;
  v_punt INTEGER;
  v_tard INTEGER;
BEGIN
  -- Cliente 1: Rosa
  v_uid := 'cccccccc-0001-0001-0001-000000000001';
  FOR n IN 1..6 LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'), 3500+(random()*500)::INT, 1800+(random()*300)::INT, 1200+(random()*400)::INT, 18+(random()*6)::INT, 3, 0)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;
  -- Cliente 2: Juan
  v_uid := 'cccccccc-0001-0001-0001-000000000002';
  FOR n IN 1..6 LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'), 7000+(random()*1000)::INT, 3500+(random()*500)::INT, 3500+(random()*800)::INT, 28+(random()*8)::INT, 4, 0)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;
  -- Cliente 3: María
  v_uid := 'cccccccc-0001-0001-0001-000000000003';
  FOR n IN 1..6 LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'), 4800+(random()*600)::INT, 2500+(random()*400)::INT, 2100+(random()*500)::INT, 22+(random()*6)::INT, 3, 0)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;
  -- Cliente 4: Pedro
  v_uid := 'cccccccc-0001-0001-0001-000000000004';
  FOR n IN 1..6 LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'), 5500+(random()*800)::INT, 2800+(random()*400)::INT, 2500+(random()*600)::INT, 20+(random()*5)::INT, 3, 1)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;
  -- Cliente 5: Luz
  v_uid := 'cccccccc-0001-0001-0001-000000000005';
  FOR n IN 1..6 LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'), 3200+(random()*400)::INT, 1600+(random()*300)::INT, 1400+(random()*300)::INT, 16+(random()*4)::INT, 3, 0)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;
  -- Clientes 6-10: perfil medio
  FOR v_uid IN (SELECT id FROM auth.users WHERE email IN ('efrain.ramos@gmail.com','flora.ayala@gmail.com','clemente.yali@gmail.com','elvira.sulca@gmail.com','wilmer.ore@gmail.com')) LOOP
    FOR n IN 1..6 LOOP
      INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
      VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'),
        3000+(random()*1500)::INT, 1500+(random()*1000)::INT, 800+(random()*1200)::INT,
        15+(random()*5)::INT, 2+(random()*1)::INT, 1)
      ON CONFLICT (user_id, periodo) DO NOTHING;
    END LOOP;
  END LOOP;
  -- Clientes 11-15: historial irregular
  FOR v_uid IN (SELECT id FROM auth.users WHERE email IN ('nelly.zuniga@gmail.com','santos.meza@gmail.com','olinda.taipe@gmail.com','teofilo.ccente@gmail.com','maxima.rojas@gmail.com')) LOOP
    FOR n IN 1..6 LOOP
      INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
      VALUES (v_uid, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'),
        2000+(random()*1000)::INT, 1400+(random()*600)::INT, 300+(random()*500)::INT,
        10+(random()*4)::INT, (random()*1)::INT, 2+(random()*1)::INT)
      ON CONFLICT (user_id, periodo) DO NOTHING;
    END LOOP;
  END LOOP;
END;
$$;

-- ════════════════════════════════════════════════════════════
-- 6. EJECUTAR SCORING para clientes 1-15
-- ════════════════════════════════════════════════════════════
DO $$
DECLARE
  v_uid UUID;
BEGIN
  FOR v_uid IN (
    SELECT id FROM auth.users
    WHERE raw_user_meta_data ->> 'role' = 'cliente'
    AND id NOT IN ('cccccccc-0001-0001-0001-000000000016','cccccccc-0001-0001-0001-000000000017','cccccccc-0001-0001-0001-000000000018','cccccccc-0001-0001-0001-000000000019')
    ORDER BY email
  ) LOOP
    PERFORM public.calcular_score_transaccional(v_uid);
  END LOOP;
END;
$$;

-- ════════════════════════════════════════════════════════════
-- 7. FICHAS DE CAMPO (10 visitas demo)
-- ════════════════════════════════════════════════════════════
INSERT INTO public.fichas_campo
  (id, asesor_id, cliente_user_id, latitud, longitud, distrito, tipo_visita, negocio_nombre, negocio_rubro, ingreso_declarado, gasto_declarado, estado_ficha, monto_solicitado, observaciones, creada_offline)
VALUES
  ('eeeeeeee-0001-0001-0001-000000000001','bbbbbbbb-0001-0001-0001-000000000002','cccccccc-0001-0001-0001-000000000001',-12.0653, -75.2049,'Huancayo','renovacion','Bodega Rosita','bodega',3500,1800,'completada',8000,'Cliente solicita ampliación para stock de campaña escolar',FALSE),
  ('eeeeeeee-0001-0001-0001-000000000002','bbbbbbbb-0001-0001-0001-000000000002','cccccccc-0001-0001-0001-000000000002',-12.0651, -75.2045,'Huancayo','renovacion','Ferretería Huanca','ferreteria',7200,3500,'completada',25000,'Renovación con ampliación. Nuevo local en El Tambo.',FALSE),
  ('eeeeeeee-0001-0001-0001-000000000003','bbbbbbbb-0001-0001-0001-000000000003','cccccccc-0001-0001-0001-000000000004',-12.0445, -75.2112,'El Tambo','seguimiento','Transporte Asto','transporte',5500,2800,'completada',15000,'Ampliación de flota. Cuota actual al día.',FALSE),
  ('eeeeeeee-0001-0001-0001-000000000004','bbbbbbbb-0001-0001-0001-000000000003','cccccccc-0001-0001-0001-000000000007',-12.0450, -75.2118,'El Tambo','prospeccion','Bodega Flora','bodega',2800,1700,'completada',5000,'Primera visita. Muestra interés en crédito campaña navidad.',TRUE),
  ('eeeeeeee-0001-0001-0001-000000000005','bbbbbbbb-0001-0001-0001-000000000004','cccccccc-0001-0001-0001-000000000006',-12.0820, -75.2120,'Chilca','renovacion','Negocio Agropecuario Ramos','agro',4500,2200,'completada',18000,'Campaña papa. Solicita para fertilizantes e insumos.',FALSE),
  ('eeeeeeee-0001-0001-0001-000000000006','bbbbbbbb-0001-0001-0001-000000000005','cccccccc-0001-0001-0001-000000000008',-12.0580, -75.2860,'Chupaca','renovacion','Granja Yali','agro',6000,3000,'completada',22000,'Ampliación de crianza de cuyes. Mercado en Huancayo.',FALSE),
  ('eeeeeeee-0001-0001-0001-000000000007','bbbbbbbb-0001-0001-0001-000000000004','cccccccc-0001-0001-0001-000000000018',-11.9153, -75.3142,'Concepción','prospeccion','Chacra Chávez','agro',3800,1900,'sincronizada',12000,'Zona rural sin señal. Datos tomados offline.',TRUE),
  ('eeeeeeee-0001-0001-0001-000000000008','bbbbbbbb-0001-0001-0001-000000000005','cccccccc-0001-0001-0001-000000000012',-12.0580, -75.2870,'Chupaca','cobranza','Parcela Meza','agro',3000,2000,'completada',0,'Visita de cobranza. Acuerdo de pago en cuotas.',FALSE),
  ('eeeeeeee-0001-0001-0001-000000000009','bbbbbbbb-0001-0001-0001-000000000002',NULL,-12.0660, -75.2055,'Huancayo','prospeccion','Librería Central','comercio',4500,2200,'borrador',10000,'Prospecto nuevo. DNI pendiente de verificar.',FALSE),
  ('eeeeeeee-0001-0001-0001-000000000010','bbbbbbbb-0001-0001-0001-000000000003','cccccccc-0001-0001-0001-000000000020',-12.0445, -75.2100,'El Tambo','renovacion','Transporte Salcedo','transporte',6500,3200,'completada',20000,'Tercer crédito. Historial impecable.',FALSE)
ON CONFLICT (id) DO NOTHING;

-- Fichas offline: sincronizadas hace 2 horas
UPDATE public.fichas_campo SET sincronizada_at = NOW() - INTERVAL '2 hours'
WHERE creada_offline = TRUE AND estado_ficha = 'sincronizada';

-- ════════════════════════════════════════════════════════════
-- 8. RUTAS PLANIFICADAS (hoy)
-- ════════════════════════════════════════════════════════════
INSERT INTO public.rutas_planificadas
  (asesor_id, fecha_ruta, cliente_user_id, latitud_cliente, longitud_cliente, referencia_dir, tipo_visita, monto_estimado, hora_sugerida, estado, cargado_automatico)
VALUES
  ('dddddddd-0001-0001-0001-000000000001', CURRENT_DATE, 'cccccccc-0001-0001-0001-000000000001', -12.0653, -75.2049, 'Mercado Modelo, puesto 14', 'renovacion', 8000, '08:30', 'pendiente', TRUE),
  ('dddddddd-0001-0001-0001-000000000001', CURRENT_DATE, 'cccccccc-0001-0001-0001-000000000003', -12.0658, -75.2052, 'Av. Huancavelica frente a bodega el sol', 'renovacion', 12000, '10:00', 'pendiente', TRUE),
  ('dddddddd-0001-0001-0001-000000000001', CURRENT_DATE, 'cccccccc-0001-0001-0001-000000000005', -12.0645, -75.2041, 'Jr. Loreto 240, tienda esquina', 'seguimiento', 6000, '11:30', 'pendiente', TRUE),
  ('dddddddd-0001-0001-0001-000000000002', CURRENT_DATE, 'cccccccc-0001-0001-0001-000000000004', -12.0445, -75.2112, 'Terminal El Tambo, paradero 3', 'renovacion', 15000, '08:00', 'visitado', TRUE),
  ('dddddddd-0001-0001-0001-000000000002', CURRENT_DATE, 'cccccccc-0001-0001-0001-000000000010', -12.0450, -75.2108, 'Av. Ferrocarril 890, taller mecánico', 'prospeccion', 9000, '10:00', 'pendiente', TRUE),
  ('dddddddd-0001-0001-0001-000000000003', CURRENT_DATE, 'cccccccc-0001-0001-0001-000000000006', -12.0820, -75.2120, 'Comunidad Huayucachi, chacra entrada por puente', 'renovacion', 18000, '07:30', 'visitado', TRUE),
  ('dddddddd-0001-0001-0001-000000000003', CURRENT_DATE, 'cccccccc-0001-0001-0001-000000000008', -12.0580, -75.2860, 'Carretera Chupaca km 3.5, granja cuyes', 'renovacion', 22000, '09:30', 'pendiente', TRUE)
ON CONFLICT DO NOTHING;

-- Vincular ruta visitada con ficha generada
UPDATE public.rutas_planificadas
SET estado = 'visitado', ficha_generada_id = 'eeeeeeee-0001-0001-0001-000000000003'
WHERE asesor_id = 'dddddddd-0001-0001-0001-000000000002'
  AND cliente_user_id = 'cccccccc-0001-0001-0001-000000000004'
  AND fecha_ruta = CURRENT_DATE;

-- ════════════════════════════════════════════════════════════
-- 9. METAS DEL MES
-- ════════════════════════════════════════════════════════════
INSERT INTO public.metas_asesores (asesor_id, periodo, meta_visitas, meta_creditos, meta_monto, real_visitas, real_creditos, real_monto)
VALUES
  ('dddddddd-0001-0001-0001-000000000001', TO_CHAR(NOW(), 'YYYY-MM'), 80, 25, 180000, 52, 16, 112000),
  ('dddddddd-0001-0001-0001-000000000002', TO_CHAR(NOW(), 'YYYY-MM'), 80, 25, 180000, 61, 19, 148000),
  ('dddddddd-0001-0001-0001-000000000003', TO_CHAR(NOW(), 'YYYY-MM'), 60, 18, 120000, 44, 13, 88000),
  ('dddddddd-0001-0001-0001-000000000004', TO_CHAR(NOW(), 'YYYY-MM'), 60, 18, 100000, 38, 11, 72000)
ON CONFLICT (asesor_id, periodo) DO NOTHING;

-- Sincronizar métricas en asesores_negocio
UPDATE public.asesores_negocio an
SET visitas_mes_actual = ma.real_visitas, creditos_mes_actual = ma.real_creditos, monto_mes_actual = ma.real_monto
FROM public.metas_asesores ma
WHERE ma.asesor_id = an.id AND ma.periodo = TO_CHAR(NOW(), 'YYYY-MM');

-- ════════════════════════════════════════════════════════════
-- VERIFICACIÓN
-- ════════════════════════════════════════════════════════════
SELECT 'auth.users' AS tabla, COUNT(*) AS registros FROM auth.users
UNION ALL SELECT 'agencias', COUNT(*) FROM public.agencias
UNION ALL SELECT 'asesores_negocio', COUNT(*) FROM public.asesores_negocio
UNION ALL SELECT 'perfiles_clientes', COUNT(*) FROM public.perfiles_clientes
UNION ALL SELECT 'movimientos_mensuales', COUNT(*) FROM public.movimientos_mensuales
UNION ALL SELECT 'features_scoring', COUNT(*) FROM public.features_scoring
UNION ALL SELECT 'scores_transaccionales', COUNT(*) FROM public.scores_transaccionales
UNION ALL SELECT 'fichas_campo', COUNT(*) FROM public.fichas_campo
UNION ALL SELECT 'rutas_planificadas', COUNT(*) FROM public.rutas_planificadas
UNION ALL SELECT 'metas_asesores', COUNT(*) FROM public.metas_asesores
ORDER BY tabla;

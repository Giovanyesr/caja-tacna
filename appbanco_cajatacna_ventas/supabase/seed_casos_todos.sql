-- Seed 30 casos en estado 'enviado' para procesar desde las 3 apps
-- EJECUTAR DESPUES de: node backend/seed_casos_todos.js
-- Todo en SQL plano (sin DO$$ ni funciones) para compatibilidad con Dashboard

-- 1. ALTER TABLEs
ALTER TABLE public.perfiles_clientes ADD COLUMN IF NOT EXISTS telefono TEXT;
ALTER TABLE public.solicitudes_credito DROP CONSTRAINT IF EXISTS solicitudes_credito_garantia_check;
ALTER TABLE public.solicitudes_credito ADD CONSTRAINT solicitudes_credito_garantia_check CHECK (garantia IN ('sin_garantia','aval','hipotecaria','prendaria','vehicular'));
ALTER TABLE public.solicitudes_credito DROP CONSTRAINT IF EXISTS solicitudes_credito_tipo_negocio_check;
ALTER TABLE public.solicitudes_credito ADD CONSTRAINT solicitudes_credito_tipo_negocio_check CHECK (tipo_negocio IN ('comercio','servicios','produccion','agropecuario','transporte','textil','bodega','taller','restaurante','ferreteria'));
ALTER TABLE public.perfiles_clientes DROP CONSTRAINT IF EXISTS perfiles_clientes_tipo_negocio_check;
ALTER TABLE public.solicitudes_historial ADD COLUMN IF NOT EXISTS observaciones TEXT;

-- 2. Limpieza
DELETE FROM public.consultas_buro WHERE documento IN ('40118120','41223341','42330336','43440349','40556071','41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119019','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034');
DELETE FROM public.rutas_planificadas WHERE solicitud_id IN (SELECT id FROM public.solicitudes_credito WHERE documento IN ('40118120','41223341','42330336','43440349','40556071','41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119019','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034'));
DELETE FROM public.solicitudes_historial WHERE solicitud_id IN (SELECT id FROM public.solicitudes_credito WHERE documento IN ('40118120','41223341','42330336','43440349','40556071','41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119019','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034'));
DELETE FROM public.solicitudes_credito WHERE documento IN ('40118120','41223341','42330336','43440349','40556071','41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119019','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034');
DELETE FROM public.movimientos_mensuales WHERE user_id IN (SELECT id FROM auth.users WHERE email LIKE '%@cajatacna.pe');
DELETE FROM public.cuentas_ahorro WHERE user_id IN (SELECT id FROM auth.users WHERE email LIKE '%@cajatacna.pe');
DELETE FROM public.perfiles_clientes WHERE dni IN ('40118120','41223341','42330336','43440349','40556071','41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119019','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034');

-- 3. Tabla semilla con datos de los 30 casos
DROP TABLE IF EXISTS _seed_casos;
CREATE TABLE _seed_casos (
  nro INT PRIMARY KEY, email TEXT, nombres TEXT, apellidos TEXT, dni TEXT, telefono TEXT,
  tipo_negocio TEXT, nombre_negocio TEXT, direccion_negocio TEXT, antiguedad_meses INT,
  ingreso_mensual NUMERIC, gasto_mensual NUMERIC, deuda_actual NUMERIC, entidades_deuda INT,
  monto_solicitado NUMERIC, plazo_meses INT, garantia TEXT, tea NUMERIC, destino TEXT,
  decision TEXT, monto_aprobado NUMERIC, desembolsar BOOLEAN,
  fecha_desembolso DATE, dia_pago INT, motivo_observaciones TEXT
);

INSERT INTO _seed_casos VALUES
(1,'anaximandro.quispe@cajatacna.pe','Anaximandro','Quispe','40118120','964110201','comercio','Bodega Don Anaxi','El Tambo',48,2200,900,4500,1,1000,12,'sin_garantia',43.92,'Capital de trabajo: compra de mercaderia','aprobado',1000,TRUE,'2026-02-02',3,'Caso 1 - APROBADO'),
(2,'eulalia.mamani@cajatacna.pe','Eulalia','Mamani','41223341','964110202','servicios','Picanteria La Eulalia','Chilca',36,3000,1400,12000,2,3000,12,'sin_garantia',40.92,'Compra de cocina industrial','aprobado',3000,TRUE,'2026-02-05',5,'Caso 2 - APROBADO'),
(3,'teofilo.huaman@cajatacna.pe','Teofilo','Huaman','42330336','964110203','produccion','Maderas Huaman','Pilcomayo',60,4200,1800,6000,1,5000,18,'sin_garantia',43.92,'Maquinaria: sierra y cepillo','aprobado',5000,TRUE,'2026-02-10',10,'Caso 3 - APROBADO'),
(4,'casandra.flores@cajatacna.pe','Casandra','Flores','43440349','964110204','comercio','Distribuidora Casandra','Huancayo',84,7000,2600,14000,2,8000,6,'sin_garantia',43.92,'Reposicion de stock por campana','aprobado',8000,TRUE,'2026-02-15',15,'Caso 4 - APROBADO'),
(5,'demostenes.rojas@cajatacna.pe','Demostenes','Rojas','40556071','964110205','comercio','Ferreteria El Constructor','San Agustin de Cajas',30,5200,2100,12000,2,10000,12,'hipotecaria',43.92,'Ampliacion de local','aprobado',10000,TRUE,'2026-03-01',3,'Caso 5 - APROBADO'),
(6,'hipatia.condori@cajatacna.pe','Hipatia','Condori','41669066','964110206','produccion','Confecciones Hipatia','El Tambo',54,6800,2900,6000,1,12000,24,'hipotecaria',40.92,'Compra de maquinas remalladoras','aprobado',12000,TRUE,'2026-03-05',5,'Caso 6 - APROBADO'),
(7,'anibal.vargas@cajatacna.pe','Anibal','Vargas','43773379','964110207','transporte','Transportes Anibal','Concepcion',42,9500,4200,14000,2,15000,18,'vehicular',43.92,'Cuota inicial de vehiculo de carga','aprobado',15000,TRUE,'2026-03-10',10,'Caso 7 - APROBADO'),
(8,'penelope.apaza@cajatacna.pe','Penelope','Apaza','40886086','964110208','comercio','Granja Penelope','Sapallanga',72,8800,3600,6000,1,18000,24,'hipotecaria',43.92,'Ampliacion de galpon','aprobado',18000,TRUE,'2026-03-15',15,'Caso 8 - APROBADO'),
(9,'heraclito.ccahua@cajatacna.pe','Heraclito','Ccahua','41990091','964110209','comercio','Importaciones Heraclito','Huancayo',96,12000,5000,12000,2,20000,36,'hipotecaria',43.92,'Capital para nueva sucursal','aprobado',20000,TRUE,'2026-04-02',3,'Caso 9 - APROBADO'),
(10,'cleopatra.soto@cajatacna.pe','Cleopatra','Soto','43003039','964110210','comercio','Botica Cleopatra','Chupaca',66,11000,4400,14000,2,25000,24,'hipotecaria',40.92,'Equipamiento y stock farmaceutico','aprobado',25000,TRUE,'2026-04-05',5,'Caso 10 - APROBADO'),
(11,'esquilo.ramos@cajatacna.pe','Esquilo','Ramos','40110010','964110211','comercio','Minimarket Esquilo','Huayucachi',24,1900,800,4500,1,2000,12,'sin_garantia',43.92,'Compra de congeladora','aprobado',2000,TRUE,'2026-04-10',10,'Caso 11 - APROBADO'),
(12,'ariadna.quispe@cajatacna.pe','Ariadna','Quispe','41226021','964110212','servicios','Estilos Ariadna','El Tambo',40,3300,1300,12000,2,4000,18,'sin_garantia',43.92,'Mobiliario y equipos de salon','aprobado',4000,TRUE,'2026-04-15',15,'Caso 12 - APROBADO'),
(13,'sofocles.huanca@cajatacna.pe','Sofocles','Huanca','43336033','964110213','comercio','Panaderia Sofocles','Sicaya',58,5600,2300,0,0,6000,12,'sin_garantia',40.92,'Horno rotativo','aprobado',6000,TRUE,'2026-05-02',3,'Caso 13 - APROBADO'),
(14,'casiopea.torres@cajatacna.pe','Casiopea','Torres','40550055','964110214','servicios','Taller Casiopea','Pilcomayo',50,7400,3000,16000,2,7500,6,'sin_garantia',43.92,'Herramienta neumatica','aprobado',7500,TRUE,'2026-05-05',5,'Caso 14 - APROBADO'),
(15,'aristofanes.cruz@cajatacna.pe','Aristofanes','Cruz','41669166','964110215','produccion','Insumos Aristofanes','Orcotuna',78,8200,3300,6000,1,9000,24,'hipotecaria',43.92,'Capital para campana agricola','aprobado',9000,TRUE,'2026-05-10',10,'Caso 15 - APROBADO'),
(16,'calipso.mendoza@cajatacna.pe','Calipso','Mendoza','43880088','964110216','produccion','Calzados Calipso','Huancayo',62,7900,3100,9000,1,11000,18,'hipotecaria',40.92,'Compra de cuero y maquinaria','aprobado',11000,TRUE,'2026-05-15',15,'Caso 16 - APROBADO'),
(17,'demetrio.quispe@cajatacna.pe','Demetrio','Quispe','40119019','964110217','comercio','Mayorista Demetrio','Jauja',90,11500,4700,14000,2,13500,12,'hipotecaria',43.92,'Reposicion de inventario mayorista','aprobado',13500,TRUE,'2026-06-02',3,'Caso 17 - APROBADO'),
(18,'antigona.flores@cajatacna.pe','Antigona','Flores','41226126','964110218','servicios','Recreo Antigona','Concepcion',70,9200,3900,6000,1,16000,36,'hipotecaria',43.92,'Amplacion y remodelacion','aprobado',16000,TRUE,'2026-06-05',5,'Caso 18 - APROBADO'),
(19,'pitagoras.rojas@cajatacna.pe','Pitagoras','Rojas','43339033','964110219','comercio','Ferreteria Pitagoras','El Tambo',100,13000,5200,0,0,17000,24,'hipotecaria',40.92,'Compra de stock estructural','aprobado',17000,TRUE,'2026-06-10',10,'Caso 19 - APROBADO'),
(20,'berenice.apaza@cajatacna.pe','Berenice','Apaza','40556056','964110220','produccion','Tejidos Berenice','San Jeronimo de Tunan',46,8600,3500,6000,1,19000,18,'hipotecaria',43.92,'Maquinaria de tejido plano','aprobado',19000,TRUE,'2026-06-15',15,'Caso 20 - APROBADO'),
(21,'anaxagoras.huaman@cajatacna.pe','Anaxagoras','Huaman','43889089','964110221','transporte','Carga Anaxagoras','Huancayo',84,14000,5800,14000,2,22000,36,'vehicular',43.92,'Cuota inicial de camion','aprobado',22000,TRUE,'2026-07-02',3,'Caso 21 - APROBADO'),
(22,'climene.vargas@cajatacna.pe','Climene','Vargas','41003001','964110222','comercio','Avicola Climene','Sapallanga',76,13500,5500,12000,2,24000,24,'hipotecaria',40.92,'Equipamiento de planta','aprobado',24000,TRUE,'2026-07-05',5,'Caso 22 - APROBADO'),
(23,'epaminondas.soto@cajatacna.pe','Epaminondas','Soto','40115011','964110223','comercio','Bodega Epaminondas','Pucara',28,2600,1000,12000,2,1500,6,'sin_garantia',43.92,'Compra de vitrinas','aprobado',1500,TRUE,'2026-07-10',10,'Caso 23 - APROBADO'),
(24,'lisistrata.ramos@cajatacna.pe','Lisistrata','Ramos','41336036','964110224','comercio','Variedades Lisistrata','Huancayo',52,4100,1700,6000,1,3500,12,'sin_garantia',43.92,'Capital de trabajo','aprobado',3500,TRUE,'2026-07-15',15,'Caso 24 - APROBADO'),
(25,'filoctetes.cruz@cajatacna.pe','Filoctetes','Cruz','41552052','964110225','servicios','Cevicheria Filoctetes','Chilca',18,3800,2200,18000,2,11000,18,'sin_garantia',40.92,'Ampliacion de local nuevo','condicionado',7000,TRUE,'2026-08-02',3,'Caso 25 - CONDICIONADO'),
(26,'calirroe.mendoza@cajatacna.pe','Calirroe','Mendoza','41888088','964110226','produccion','Calzados Calirroe','El Tambo',34,5000,2600,9000,1,16000,24,'hipotecaria',43.92,'Maquinaria de mayor capacidad','condicionado',10000,TRUE,'2026-08-05',5,'Caso 26 - CONDICIONADO'),
(27,'tucidides.quispe@cajatacna.pe','Tucidides','Quispe','42220022','964110227','comercio','Ferreteria Tucidides','Concepcion',40,6200,2900,18000,2,20000,24,'hipotecaria',40.92,'Compra de stock y montacarga','condicionado',14000,TRUE,'2026-08-10',10,'Caso 27 - CONDICIONADO'),
(28,'aquiles.mamani@cajatacna.pe','Aquiles','Mamani','43337037','964110228','comercio','Comercial Aquiles','Huancayo',60,9000,3600,40000,4,15000,24,'hipotecaria',43.92,'Capital de trabajo','rechazado',NULL,FALSE,NULL,0,'Caso 28 - RECHAZADO'),
(29,'medea.apaza@cajatacna.pe','Medea','Apaza','41884084','964110229','comercio','Bodega Medea','Pilcomayo',22,1800,1100,25000,3,14000,18,'sin_garantia',43.92,'Compra de camioneta para reparto','rechazado',NULL,FALSE,NULL,0,'Caso 29 - RECHAZADO'),
(30,'esquines.rojas@cajatacna.pe','Esquines','Rojas','43334034','964110230','transporte','Fletes Esquines','Jauja',30,7000,3200,25000,3,30000,24,'vehicular',43.92,'Compra de unidad de transporte','rechazado',NULL,FALSE,NULL,0,'Caso 30 - RECHAZADO');

-- 4. Perfiles cliente (bulk)
INSERT INTO public.perfiles_clientes (user_id,nombres,apellidos,dni,telefono,tipo_negocio,antiguedad_negocio,zona_negocio,ingreso_mensual_est,gasto_mensual_est,deuda_actual,entidades_deuda,estado_cliente)
SELECT u.id,s.nombres,s.apellidos,s.dni,s.telefono,s.tipo_negocio,s.antiguedad_meses,'urbano',s.ingreso_mensual,s.gasto_mensual,s.deuda_actual,s.entidades_deuda,'activo'
FROM _seed_casos s JOIN auth.users u ON u.email=s.email
ON CONFLICT (user_id) DO NOTHING;

-- 5. Cuentas ahorro (bulk)
INSERT INTO public.cuentas_ahorro (user_id,numero_cuenta,saldo)
SELECT u.id,'CTA-'||s.dni||'-01',1000+(random()*2000)::numeric
FROM _seed_casos s JOIN auth.users u ON u.email=s.email
ON CONFLICT (numero_cuenta) DO NOTHING;

-- 6. Movimientos mensuales 6 meses (bulk con generate_series)
INSERT INTO public.movimientos_mensuales (user_id,periodo,total_creditos,total_debitos,saldo_promedio,num_transacciones,num_pagos_puntual,num_pagos_tardio)
SELECT u.id,TO_CHAR(NOW()-(gs.n||' months')::INTERVAL,'YYYY-MM'),(s.ingreso_mensual+(random()*400))::INT,(s.gasto_mensual+(random()*200))::INT,(800+(random()*500))::INT,(15+(random()*6))::INT,3,0
FROM _seed_casos s JOIN auth.users u ON u.email=s.email CROSS JOIN generate_series(1,6) gs(n)
ON CONFLICT (user_id,periodo) DO NOTHING;

-- 7. Scoring transaccional (bulk)
SELECT public.calcular_score_transaccional(u.id)
FROM _seed_casos s JOIN auth.users u ON u.email=s.email;

-- 8. Solicitudes via RPC (bulk) - capturamos IDs con CTE
WITH sols AS (
  SELECT s.nro, public.crear_solicitud_cliente(u.id,s.monto_solicitado,s.plazo_meses,s.destino,s.garantia,'Credito Empresarial - Microempresa',s.tea) AS result
  FROM _seed_casos s JOIN auth.users u ON u.email=s.email
)
UPDATE public.solicitudes_credito sc
SET numero_expediente='EXP-C'||LPAD(x.nro::TEXT,3,'0')
FROM (SELECT s.nro, (sols.result->>'solicitud_id')::UUID AS sol_id FROM sols) x
WHERE sc.id=x.sol_id;

-- 9. Limpieza tabla temporal
DROP TABLE IF EXISTS _seed_casos;

-- 10. Verificacion
SELECT 'perfiles_clientes' AS tabla,COUNT(*) FROM public.perfiles_clientes
UNION ALL SELECT 'cuentas_ahorro',COUNT(*) FROM public.cuentas_ahorro
UNION ALL SELECT 'solicitudes_credito',COUNT(*) FROM public.solicitudes_credito WHERE numero_expediente LIKE 'EXP-C%'
UNION ALL SELECT 'solicitudes_enviado',COUNT(*) FROM public.solicitudes_credito WHERE estado='enviado' AND numero_expediente LIKE 'EXP-C%'
ORDER BY tabla;

SELECT numero_expediente,nombres,apellidos,estado,monto_solicitado,cuota_estimada FROM public.solicitudes_credito WHERE numero_expediente LIKE 'EXP-C%' ORDER BY numero_expediente;

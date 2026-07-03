-- Seed: Catálogo de servicios y tipo de cambio para Banca Móvil
-- Ejecutar DESPUÉS de aplicar la migración 00010_m13_banca_movil_transaccional.sql

-- ═══════════════════════════════════════════════
-- CATÁLOGO DE SERVICIOS
-- ═══════════════════════════════════════════════
INSERT INTO public.servicios_catalogo (codigo, nombre, tipo) VALUES
  ('LUZ_ELECTRO',   'Electrocentro',            'luz'),
  ('LUZ_EDELNOR',   'Edelnor',                  'luz'),
  ('LUZ_LUZDELSUR', 'Luz del Sur',              'luz'),
  ('AGUA_SEDAPAL',  'Sedapal',                  'agua'),
  ('AGUA_SEDA',     'SEDA Huancayo',            'agua'),
  ('AGUA_EMSAPA',   'EMSAPA Concepción',        'agua'),
  ('TEL_MOVISTAR',  'Movistar',                 'telefono'),
  ('TEL_CLARO',     'Claro',                    'telefono'),
  ('TEL_ENTEL',     'Entel',                    'telefono'),
  ('TEL_BITEL',     'Bitel',                    'telefono'),
  ('INT_MOVISTAR',  'Movistar Internet',        'internet'),
  ('INT_CLARO',     'Claro Internet',           'internet'),
  ('TV_MOVISTAR',   'Movistar TV',              'tv_cable'),
  ('TV_DIRECTV',    'DirecTV',                  'tv_cable'),
  ('SEG_RIMAC',     'Rímac Seguros',            'seguro'),
  ('SEG_PACIFICO',  'Pacífico Seguros',         'seguro'),
  ('SEG_MAPFRE',    'Mapfre Perú',              'seguro'),
  ('IMP_SUNAT',     'Sunat - Tributos',         'impuesto'),
  ('IMP_MPT',       'MPT - Arbitrios',          'impuesto'),
  ('OTRO_SBS',      'SBS - Consultas',          'otro')
ON CONFLICT (codigo) DO NOTHING;

-- ═══════════════════════════════════════════════
-- TIPOS DE CAMBIO
-- ═══════════════════════════════════════════════
INSERT INTO public.tipos_cambio (moneda_origen, moneda_destino, tipo_compra, tipo_venta) VALUES
  ('USD', 'PEN', 3.7250, 3.7450),
  ('EUR', 'PEN', 4.0520, 4.0820),
  ('ARS', 'PEN', 0.0038, 0.0040),
  ('COP', 'PEN', 0.0009, 0.0010)
ON CONFLICT DO NOTHING;

-- ═══════════════════════════════════════════════
-- ACTUALIZAR SALDOS DE CLIENTES PARA PRUEBAS
-- Los clientes seed tienen saldos muy bajos aún,
-- asignamos saldos más realistas
-- ═══════════════════════════════════════════════
UPDATE public.cuentas_ahorro SET saldo = 5000.00
WHERE numero_cuenta = '001-123456-0'
  AND saldo = 1250.00;

UPDATE public.cuentas_ahorro SET saldo = 3200.00
WHERE numero_cuenta = '001-234567-0'
  AND saldo = 890.00;

UPDATE public.cuentas_ahorro SET saldo = 8100.00
WHERE numero_cuenta = '001-345678-0'
  AND saldo = 2100.00;

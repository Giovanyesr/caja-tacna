-- Migration 00003: M5 - Solicitudes de credito (wizard 4 pasos)

CREATE TABLE IF NOT EXISTS public.solicitudes_credito (
  id                    UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
  asesor_id             UUID            NOT NULL REFERENCES auth.users(id),
  ficha_id              UUID            REFERENCES public.fichas_campo(id),

  -- Paso 1: Datos del solicitante
  nombres               TEXT            NOT NULL DEFAULT '',
  apellidos             TEXT            NOT NULL DEFAULT '',
  documento             TEXT,
  fecha_nacimiento      DATE,
  estado_civil          TEXT            CHECK (estado_civil IN ('soltero','casado','conviviente','divorciado','viudo')),
  grado_instruccion     TEXT            CHECK (grado_instruccion IN ('primaria','secundaria','tecnico','universitario')),
  telefono              TEXT,
  correo                TEXT,

  -- Paso 2: Datos del negocio
  tipo_negocio          TEXT            CHECK (tipo_negocio IN ('comercio','servicios','produccion','agropecuario','textil','transporte','bodega','taller','restaurante','ferreteria')),
  nombre_negocio        TEXT,
  direccion_negocio     TEXT,
  antiguedad_anos       INTEGER         DEFAULT 0,
  antiguedad_meses      INTEGER         DEFAULT 0,
  ingresos_estimados    NUMERIC(10,2)   DEFAULT 0,
  gastos_mensuales      NUMERIC(10,2)   DEFAULT 0,
  patrimonio_estimado   NUMERIC(12,2)   DEFAULT 0,
  destino_credito       TEXT,
  actividad_economica   TEXT,

  -- Paso 3: Condiciones del credito
  monto_solicitado      NUMERIC(12,2)   NOT NULL DEFAULT 0,
  plazo_meses           INTEGER         NOT NULL DEFAULT 12,
  moneda                TEXT            NOT NULL DEFAULT 'PEN'
                          CHECK (moneda IN ('PEN','USD')),
  tipo_cuota            TEXT            NOT NULL DEFAULT 'mensual'
                          CHECK (tipo_cuota IN ('mensual','quincenal','semanal')),
  garantia              TEXT            NOT NULL DEFAULT 'sin_garantia'
                          CHECK (garantia IN ('sin_garantia','aval','hipotecaria','prendaria')),

  -- Simulacion (calculados)
  tasa_mensual          NUMERIC(6,4)    DEFAULT 1.8,
  cuota_estimada        NUMERIC(10,2)   DEFAULT 0,
  total_pagar           NUMERIC(12,2)   DEFAULT 0,
  costo_financiero      NUMERIC(12,2)   DEFAULT 0,

  -- Paso 4: Firma y envio
  firma_cliente_path    TEXT,
  datos_veraces         BOOLEAN         DEFAULT FALSE,

  -- Estado
  paso_alcanzado        INTEGER         NOT NULL DEFAULT 1,
  estado                TEXT            NOT NULL DEFAULT 'borrador'
                          CHECK (estado IN (
                            'borrador','pendiente_envio','enviado',
                            'recibido_comite','en_comite','aprobado',
                            'condicionado','rechazado','desembolsado'
                          )),
  numero_expediente     TEXT,
  pendiente_sync        BOOLEAN         DEFAULT FALSE,
  observaciones         TEXT,
  created_at            TIMESTAMPTZ     DEFAULT NOW(),
  updated_at            TIMESTAMPTZ     DEFAULT NOW()
);

-- Indices
CREATE INDEX IF NOT EXISTS idx_solicitudes_asesor   ON public.solicitudes_credito(asesor_id);
CREATE INDEX IF NOT EXISTS idx_solicitudes_estado   ON public.solicitudes_credito(estado);
CREATE INDEX IF NOT EXISTS idx_solicitudes_mes      ON public.solicitudes_credito(asesor_id, created_at);
CREATE INDEX IF NOT EXISTS idx_solicitudes_pendientes ON public.solicitudes_credito(pendiente_sync) WHERE pendiente_sync = TRUE;

-- RLS
ALTER TABLE public.solicitudes_credito ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Asesores gestionan solicitudes" ON public.solicitudes_credito
  FOR ALL USING (asesor_id = auth.uid());

CREATE POLICY "Admin full solicitudes" ON public.solicitudes_credito
  FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

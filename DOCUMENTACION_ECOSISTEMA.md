# Documentación del Ecosistema Caja Tacna

## 1. Visión General del Proyecto

Sistema bancario móvil y web para **Caja Tacna** (Perú) compuesto por 3 aplicaciones Flutter que comparten una misma base de datos Supabase PostgreSQL.

| App | Plataforma | Propósito | Usuarios |
|---|---|---|---|
| `appbanco_cajatacna_cliente` | Flutter Mobile (Android/iOS) | Banca móvil para clientes | Clientes finales |
| `appbanco_cajatacna_ventas` | Flutter Mobile (Android/iOS) | Origination de créditos para asesores | Asesores de negocio |
| `cajatacna_admin_web` | Flutter Web | Panel administrativo web | Administradores/Supervisores |

**Infraestructura compartida:**
- Supabase Project: `nvzaykkcnhyyxqxzryhg`
- URL: `https://nvzaykkcnhyyxqxzryhg.supabase.co`
- Anon Key: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im52emF5a2tjbmh5eXhxeHpyeWhnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk5OTUxMjIsImV4cCI6MjA5NTU3MTEyMn0.4L_zTZswWIpRL0BqfWjpW2KjhaPF35aCde6zYm5rSrk`
- Admin Web Deploy: `https://cajatacnaadminweb.vercel.app`

---

## 2. Arquitectura del Sistema

```
┌─────────────────────┐  ┌─────────────────────┐  ┌─────────────────────┐
│  Cliente App        │  │  Ventas App         │  │  Admin Web          │
│  (Flutter Mobile)   │  │  (Flutter Mobile)   │  │  (Flutter Web)      │
│                     │  │                     │  │                     │
│  Provider MVVM      │  │  Provider MVVM      │  │  Provider MVVM      │
│  Supabase SDK       │  │  Supabase SDK       │  │  Supabase SDK       │
└────────┬────────────┘  └────────┬────────────┘  └────────┬────────────┘
         │                        │                        │
         └────────────┬───────────┴────────────┬───────────┘
                      │                        │
              ┌───────▼────────────────────────▼───────┐
              │         Supabase Project               │
              │   nvzaykkcnhyyxqxzryhg                 │
              │                                        │
              │  ┌────────────┐  ┌──────────────────┐  │
              │  │ Auth       │  │ PostgreSQL DB     │  │
              │  │ (GoTrue)   │  │ + RPCs (PL/pgSQL) │  │
              │  └────────────┘  └──────────────────┘  │
              │                                        │
              │  ┌────────────┐  ┌──────────────────┐  │
              │  │ Storage    │  │ Realtime          │  │
              │  │ (Docs)     │  │ (WebSockets)     │  │
              │  └────────────┘  └──────────────────┘  │
              └────────────────────────────────────────┘
```

### Patrón MVVM con Provider
Cada app sigue el mismo patrón:
- **Model**: Tablas Supabase + RPCs
- **ViewModel**: `ChangeNotifier` que expone estado reactivo
- **View**: Widgets Flutter que consumen ViewModels via `context.watch<T>()`

---

## 3. Estructura de Directorios

### Cliente App (`appbanco_cajatacna_cliente/`)
```
lib/
├── main.dart                    # Entry point, DI wiring
├── navigation/
│   └── app_routes.dart          # / (login), /home (dashboard)
├── services/
│   └── api_service.dart         # SupabaseService (14 RPCs + queries)
├── ui/theme/
│   └── app_theme.dart           # Tema rojo corporativo
├── view/
│   ├── auth/login_screen.dart   # Login con DNI/tarjeta
│   └── home/
│       ├── dashboard_screen.dart   # 4 tabs bottom nav
│       ├── cuentas_screen.dart     # Cuentas de ahorro
│       ├── cuenta_detalle_screen.dart  # Detalle + gráfico
│       ├── creditos_screen.dart    # Tarjetas + solicitudes
│       ├── tarjeta_detalle_screen.dart  # Detalle tarjeta
│       ├── pago_tarjeta_screen.dart     # Pago tarjeta
│       ├── pago_servicios_screen.dart   # Pago servicios
│       ├── transferencias_screen.dart   # Transferencias
│       ├── tipo_cambio_screen.dart      # Tipo de cambio
│       ├── simulador_credito_screen.dart    # Simulador local
│       ├── nueva_solicitud_screen.dart  # Nueva solicitud
│       ├── solicitud_confirm_screen.dart    # Confirmación
│       ├── agencias_screen.dart     # Agencias
│       └── perfil_screen.dart       # Perfil + dark mode
└── viewmodel/
    ├── auth_viewmodel.dart     # Login state machine
    ├── home_viewmodel.dart     # Dashboard data
    └── theme_viewmodel.dart    # Dark/light mode
```

### Admin Web (`cajatacna_admin_web/`)
```
lib/
├── main.dart                 # Entry point, MultiProvider
├── app.dart                  # MaterialApp + auth gate + sidebar
├── services/
│   ├── supabase_service.dart # Queries REST + RPCs funcionales
│   └── auth_service.dart     # Login + rol check
├── theme/
│   └── app_theme.dart        # Tema + estadoLabel mapper
├── viewmodels/
│   ├── dashboard_viewmodel.dart   # 7 KPIs + productividad
│   ├── solicitudes_viewmodel.dart # CRUD solicitudes
│   ├── clientes_viewmodel.dart    # Clientes con búsqueda
│   ├── asesores_viewmodel.dart    # Lista asesores
│   └── cartera_viewmodel.dart     # Cartera vencida
├── views/
│   ├── login/login_screen.dart    # Split layout + animación
│   ├── dashboard/dashboard_screen.dart  # KPI grid
│   ├── solicitudes/
│   │   ├── solicitudes_screen.dart     # Lista + filtros
│   │   └── solicitud_detalle_screen.dart
│   ├── clientes/
│   │   ├── clientes_screen.dart
│   │   └── cliente_detalle_screen.dart
│   ├── asesores/asesores_screen.dart
│   ├── cartera/cartera_screen.dart
│   ├── reportes/reportes_screen.dart
│   └── configuracion/configuracion_screen.dart
└── widgets/
    ├── sidebar.dart          # Navegación lateral
    ├── kpi_card.dart         # Tarjeta métrica
    └── status_badge.dart     # Badge de estado
```

---

## 4. Base de Datos (Supabase PostgreSQL)

### Tablas Principales

| Tabla | Propósito |
|---|---|
| `perfiles_clientes` | Datos personales de clientes |
| `asesores_negocio` | Asesores, agencia, rol |
| `agencias` | Sucursales/oficinas |
| `solicitudes_credito` | Solicitudes de crédito (flujo completo) |
| `solicitudes_historial` | Cambios de estado (log) |
| `solicitud_documentos` | Documentos adjuntos por solicitud |
| `cuentas_ahorro` | Cuentas de ahorro con saldo |
| `movimientos_mensuales` | Historial de movimientos por cuenta |
| `tarjetas_credito` | Tarjetas de crédito |
| `cartera_vencida` | Registros de mora/buzón |
| `servicios_disponibles` | Servicios para pago (luz, agua, etc.) |
| `evaluacion_crediticia` | Resultados de evaluación |
| `buro_cliente` | Datos de buró crediticio |
| `buro_consolidado` | Resumen buró |
| `historial_notas` | Notas de supervisión |
| `cobranza_gestion` | Gestión de cobranza |
| `supervision_visitas` | Visitas de supervisión |
| `supervision_checklist` | Checklist de supervisión |

### Vistas
- `vista_documentos_estudiante` — Documentos requeridos por estudiante

---

## 5. RPCs (PostgreSQL Functions)

### Cliente App (14 RPCs, todas funcionales)
| RPC | Parámetros | Propósito |
|---|---|---|
| `get_email_by_identificador` | `p_identificador` | Resuelve DNI/tarjeta → email |
| `get_dashboard_cliente` | `p_user_id` | Dashboard agregado |
| `get_servicios_disponibles` | — | Lista servicios |
| `pagar_servicio` | `p_user_id, p_servicio_id, p_codigo_suministro, p_monto, p_cuenta_origen_id` | Paga servicio |
| `get_historial_pagos` | `p_user_id` | Historial pagos |
| `realizar_transferencia` | `p_user_id, p_cuenta_origen_id, p_cuenta_destino_numero, p_monto, p_tipo, p_descripcion` | Transferencia |
| `get_historial_transferencias` | `p_user_id` | Historial transfers |
| `get_tipos_cambio` | — | Tipo de cambio |
| `solicitar_adelanto_sueldo` | `p_user_id, p_monto, p_cuenta_destino_id` | Adelanto sueldo |
| `pagar_tarjeta_credito` | `p_user_id, p_tarjeta_id, p_cuenta_origen_id, p_monto` | Pago tarjeta |
| `get_agencias` | — | Lista agencias |
| `crear_solicitud_cliente` | `p_user_id, p_monto, p_plazo_meses, p_destino, p_garantia, p_producto, p_tea` | Crea solicitud |
| `get_solicitudes_pendientes` | `p_asesor_id` | Solicitudes pendientes |
| `get_reportes_asesor` | `p_asesor_id, p_fecha_inicio, p_fecha_fin` | Reporte asesor |

### Admin Web (RPCs con bugs SQL — reemplazadas por queries REST directas)
Las siguientes RPCs de migration `00021_admin_rpcs.sql` tenían bugs SQL (referencias a `sub.xxx` fuera de subquery):
- ~~`get_admin_dashboard`~~ → reemplazado por query REST en `supabase_service.dart:24`
- ~~`get_all_solicitudes`~~ → reemplazado por query REST en `supabase_service.dart:60`
- ~~`get_all_clientes`~~ → reemplazado por query REST en `supabase_service.dart:102`
- ~~`get_all_asesores`~~ → reemplazado por query REST en `supabase_service.dart:145`
- ~~`get_reporte_agencias`~~ → reemplazado por query REST en `supabase_service.dart:160`
- ✅ `get_reporte_mensual` — Única RPC que funciona, se conserva

### Ventas App (RPCs clave del flujo de crédito)
| RPC | Propósito |
|---|---|
| `get_email_by_codigo` | Login asesor por código |
| `crear_solicitud_credito` | Crear solicitud desde ventas |
| `promover_solicitud_comite` | Enviar a comité |
| `registrar_decision_comite` | Aprobar/condicionar/rechazar |
| `registrar_desembolso` | Desembolsar + actualizar saldo |
| `calcular_cuota_estimada` | Cálculo francés con TEM |
| `get_solicitud_detalle` | Detalle completo + historial |
| `get_dashboard_asesor` | Dashboard del asesor |

---

## 6. Migraciones SQL (22 migraciones)

Las migraciones están en `appbanco_cajatacna_ventas/supabase/migrations/`:

| # | Archivo | Contenido |
|---|---|---|
| 00001 | `00001_schema.sql` | Schema inicial: perfiles_clientes, asesores_negocio, agencias, cuentas_ahorro, tarjetas_credito |
| 00002 | `00002_m3_m4_tables.sql` | Módulos 3 y 4: tablas adicionales |
| 00003 | `00003_m5_solicitudes.sql` | Módulo 5: solicitudes_credito + historial |
| 00004 | `00004_m6_documentos.sql` | Módulo 6: documentos por solicitud |
| 00005 | `00005_m7_buro.sql` | Módulo 7: buró crediticio |
| 00006 | `00006_m9_historial_notas.sql` | Módulo 9: notas de historial |
| 00007 | `00007_m10_cobranza.sql` | Módulo 10: cobranza |
| 00008 | `00008_m11_supervision.sql` | Módulo 11: supervisión |
| 00009 | `00009_m12_clientes_banca_movil.sql` | Módulo 12: clientes banca móvil |
| 00010 | `00010_m13_banca_movil_transaccional.sql` | Módulo 13: transaccional banca móvil |
| 00011 | `00011_m14_flujo_completo_casos.sql` | Flujo completo casos |
| 00012 | `00012_m15_flujo_completo_pasos_2_7.sql` | Pasos 2-7 del flujo |
| 00013 | `00013_m15_estado_en_evaluacion.sql` | Estado "en_evaluacion" |
| 00014 | `00014_seed_casos_006_030.sql` | Seed casos 006-030 |
| 00015 | `00015_storage_policy_documentos.sql` | Políticas Storage para documentos |
| 00016 | `00016_fix_promover_comite_docs.sql` | Fix promover_comite con docs |
| 00017 | `00017_fix_rpc_cuota_estimada_tem.sql` | Fix cuota_estimada con TEM |
| 00018 | `00018_fix_timestamp_plus_int_operator.sql` | Fix timestamp + integer → INTERVAL |
| 00019 | `00019_desembolso_actualizar_cuenta_ahorro.sql` | Desembolso actualiza saldo cuenta |
| 00020 | `00020_desembolso_movimientos_mensuales.sql` | Desembolso upsert movimientos |
| 00021 | `00021_admin_rpcs.sql` | 6 RPCs admin (con bugs SQL) |
| 00022 | `00022_fix_admin_rpcs.sql` | Intento de fix (no aplicado) |

---

## 7. Flujos de Autenticación

### Login Cliente
```
Usuario ingresa DNI (8 dígitos) o Nro. Tarjeta (16 dígitos) + Clave
  → RPC: get_email_by_identificador(p_identificador) → email
  → Supabase Auth: signInWithPassword(email, password)
  → Session JWT almacenada por Supabase SDK
  → Fetch DNI desde perfiles_clientes
```

### Login Ventas
```
Usuario ingresa Código Asesor + Contraseña
  → RPC: get_email_by_codigo(p_codigo) → email
  → Supabase Auth: signInWithPassword(email, password)
  → Session JWT
```

### Login Admin
```
Usuario ingresa Email + Contraseña directamente
  → Supabase Auth: signInWithPassword(email, password)
  → Query: asesores_negocio WHERE user_id = auth.uid() AND rol IN ('administrador', 'supervisor')
  → Si rol no coincide → signOut() + error "No tienes permisos de administrador"
```

### Credenciales de Prueba

| App | Identificador | Contraseña |
|---|---|---|
| Cliente | DNI: `12345678` / Tarjeta: `4111111111111111` | `202610` |
| Ventas | Código asesor: `ASESOR001` | `202610` |
| Admin | `admin@fieldiq.pe` | `202610` |

---

## 8. Flujo de Crédito (End-to-End)

```
Ventas App                          Admin Web                     Cliente App
──────────                         ──────────                    ───────────
  │                                  │                             │
  ├─ Crear solicitud                 │                             │
  │  (borrador)                      │                             │
  │                                  │                             │
  ├─ Completar datos                 │                             │
  │  (cliente, monto, plazo,        │                             │
  │   garantía, destino, TEA)       │                             │
  │                                  │                             │
  ├─ Subir documentos                │                             │
  │  (DNI, recibo, fotos)           │                             │
  │                                  │                             │
  ├─ Enviar a comité                │                             │
  │  (estado → enviado)             │                             │
  │                                  │                             │
  │                                  ├─ Recibe solicitud           │
  │                                  │  (recibido_comite)          │
  │                                  │                             │
  │                                  ├─ Evalúa                     │
  │                                  │  (en_evaluacion)            │
  │                                  │                             │
  │                                  ├─ Decide:                    │
  │                                  │  • aprobado                 │
  │                                  │  • condicionado             │
  │                                  │  • rechazado                │
  │                                  │  (Recalcula cuota_estimada, │
  │                                  │   tasa_mensual, total,      │
  │                                  │   costo_financiero)         │
  │                                  │                             │
  ├─ Notificado de decisión          │                             │
  │                                  │                             │
  ├─ Registrar desembolso (si OK)    │                             │
  │  (estado → desembolsado)         │                             │
  │  • Actualiza cuentas_ahorro.saldo│                             │
  │  • UPSERT movimientos_mensuales  │                             │
  │                                  │                             │
  │                                  │                             ├─ Ve desembolso
  │                                  │                             │  en dashboard
  │                                  │                             │  (get_dashboard_cliente
  │                                  │                             │   → ultimos_desembolsos)
```

### Estados de Solicitud
`borrador` → `pendiente_envio` → `enviado` → `recibido_comite` → `en_evaluacion` → `aprobado` | `condicionado` | `rechazado` → `desembolsado`

---

## 9. Decisiones Técnicas Clave

1. **Sin backend intermedio**: Las 3 apps se conectan directo a Supabase. El `backend_legacy_local/` (Express + pg) fue eliminado de la app Cliente por ser código muerto.

2. **RPCs rotas de admin reemplazadas**: Las 5 RPCs de migration `00021` tenían bugs SQL que no se pudieron corregir en DB (sin acceso psql/PAT). Se reemplazaron por queries REST directas desde el cliente Flutter.

3. **Anon key unificada**: Las 3 apps comparten la misma anon key. La Admin Web tenía una key incorrecta (de otro proyecto) que fue corregida.

4. **TEA 40.92%** como tasa base con seguro de desgravamen. Sin seguro: 43.92%. La cuota se calcula con fórmula francesa: `cuota = monto * TEM * (1+TEM)^n / ((1+TEM)^n - 1)`.

5. **Desembolso atómico**: `registrar_desembolso` actualiza `cuentas_ahorro.saldo` (crea cuenta si no existe) + UPSERT en `movimientos_mensuales` en una sola transacción.

6. **Coordenadas manuales en visitas**: Campos editables de lat/lng + botones GPS/Aplicar. La ruta optimizada usa Haversine en km reales sin requerir GPS activado.

7. **Admin Web pre-built en Vercel**: Flutter Web no tiene runtime en servidores serverless. Se compila localmente (`flutter build web --release`) y se despliega el directorio `build/web`.

---

## 10. Seguridad

- **Anon key pública**: Es segura porque RLs (Row Level Security) en Supabase restringen el acceso por usuario autenticado. La anon key solo permite operaciones que no requieren sesión (login RPCs).
- **Autenticación JWT**: Supabase Auth maneja sesiones con tokens JWT. Las apps usan `signInWithPassword` que retorna session con access token + refresh token.
- **Verificación de rol admin**: Tras login, se consulta `asesores_negocio.rol` y se exige `administrador` o `supervisor`.
- **Tokens sensibles**: El token Vercel (`vcp_...`) y las claves Supabase están hardcodeadas en los archivos fuente. En producción, deberían inyectarse como variables de entorno.
- **RLS pendiente**: No se verificaron las políticas RLS en las tablas. Por defecto, las tablas pueden ser accesibles con la anon key si no tienen RLS habilitado.

---

## 11. Deploy

### Admin Web (Vercel)
```bash
# Compilar
cd cajatacna_admin_web
flutter build web --release

# Desplegar
vercel --prod --token <VERCEL_TOKEN>

# URL: https://cajatacnaadminweb.vercel.app
```

### Apps Móviles (Flutter)
```bash
# Cliente
cd appbanco_cajatacna_cliente
flutter build apk --release    # Android
flutter build ios --release    # iOS

# Ventas
cd appbanco_cajatacna_ventas
flutter build apk --release
flutter build ios --release
```

---

## 12. 30 Casos de Crédito

El archivo `casos.md` contiene 30 casos de prueba que cubren el flujo completo de originación:

| Tipo | Cantidad | Detalle |
|---|---|---|
| Desembolsados | 24 | Flujo completo exitoso |
| Condicionados | 3 | Monto reducido por comité |
| Rechazados | 3 | Casos 28 (buró), 29 (capacidad), 30 (dudoso) |

Cada caso incluye: datos del cliente, solicitud, pre-evaluación, buró, decisión de comité, cronograma de desembolso.

---

## 13. Dependencias

### Cliente App
- `flutter SDK ^3.11.4`
- `supabase_flutter: ^2.5.0`
- `provider: ^6.1.5`
- `shared_preferences: ^2.2.2`
- `fl_chart: ^0.70.2`
- `local_auth: ^2.1.7`
- `cupertino_icons: ^1.0.8`

### Admin Web
- `flutter SDK ^3.11.4`
- `supabase_flutter: ^2.5.0`
- `provider: ^6.1.5`
- `intl: ^0.19.0`
- `cupertino_icons: ^1.0.8`

### Ventas App
- `flutter SDK ^3.11.4`
- `supabase_flutter: ^2.5.0`
- `provider: ^6.1.5`
- `image_picker: ^1.0.4`
- `geolocator: ^10.1.0`
- `intl: ^0.19.0`
- `fl_chart: ^0.70.2`
- `share_plus: ^7.2.1`

---

## 14. Pruebas

### Tests Unitarios
```bash
cd appbanco_cajatacna_cliente
flutter test
```
Solo existe 1 test básico que verifica colores del tema.

### Pruebas Manuales
- **Login**: Probar con DNI `12345678` / clave `202610`
- **Nueva solicitud**: Completar formulario, verificar creación en tabla `solicitudes_credito`
- **Flujo completo**: Ventas → Admin → Desembolso → Cliente

---

## 15. Problemas Conocidos

1. **RPCs 00021 con bugs**: Las 5 RPCs admin tienen errores SQL. Se bypassearon con queries REST desde el cliente Flutter, pero las funciones en DB siguen rotas.

2. **Sin psql/PAT**: No se tiene acceso directo a la base de datos para corregir las RPCs. Cualquier cambio DDL requiere usar Supabase Dashboard SQL Editor.

3. **Admin Web solo pre-built**: Flutter Web no puede desplegarse en serverless directamente. Requiere compilar localmente y subir `build/web`.

4. **Hardcode de secrets**: Anon key y token Vercel están hardcodeados en los archivos fuente. Deberían migrarse a variables de entorno.

5. **RLS no verificada**: No se auditaron las políticas de seguridad a nivel de fila. Posible riesgo de acceso no autorizado a datos.

6. **Sin tests**: Solo 1 test unitario en todo el ecosistema. No hay tests de integración ni de widget.

---

## 16. Recomendaciones

### Corto Plazo
1. **Corregir RPCs 00021** en Supabase Dashboard SQL Editor (re-escribir funciones con queries correctas)
2. **Agregar tests** unitarios para ViewModels y servicios
3. **Migrar secrets** a variables de entorno (Supabase anon key, Vercel token)

### Mediano Plazo
4. **Implementar RLS** en todas las tablas para garantizar aislamiento por usuario
5. **Crear CI/CD** para builds automáticos de las 3 apps
6. **Centralizar configuración** de Supabase en un archivo `.env` compartido

### Largo Plazo
7. **Migrar a Supabase Management API** con PAT en GitHub Actions para deploys automatizados de migraciones
8. **Considerar backend intermedio** (Edge Functions de Supabase) para lógica de negocio sensible
9. **Implementar monitoreo** con logs de errores centralizados (Sentry, Crashlytics)

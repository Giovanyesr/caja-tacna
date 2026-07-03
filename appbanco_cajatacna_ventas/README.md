# Caja Tacna - Apps Móviles

Sistema de banca digital y fuerza de ventas para **Caja Tacna**, cooperativa de ahorro y crédito peruana.

## Apps

### appbanco_cajatacna_cliente
App para clientes finales. Consulta de saldos, tarjetas de crédito, y seguimiento de solicitudes.

| DNI (prueba) | Contraseña |
|---|---|
| `12345678` | `202610` |

### appbanco_cajatacna_ventas
App para asesores de negocio. Gestión completa del ciclo de crédito: rutas, fichas de campo, scoring, solicitudes, documentos, bureaus, cobranza y dashboards.

| Código (prueba) | Contraseña |
|---|---|
| `ASE-001` | `202610` |

## Stack

| Capa | Tecnología |
|---|---|
| Mobile | Flutter + Dart 3.11 |
| Estado | Provider (MVVM) |
| Backend | Supabase (Auth, DB, Storage, Realtime) |
| BD | PostgreSQL 17 |
| Mapas | flutter_map + OpenStreetMap |

## Arquitectura

Ambas apps comparten el mismo proyecto Supabase:

```
Supabase (nvzaykkcnhyyxqxzryhg)
├── Auth (email/password + JWT)
├── PostgreSQL
│   ├── Clientes: perfiles, cuentas_ahorro, tarjetas_credito
│   └── Ventas: fichas_campo, solicitudes_credito, rutas, scoring, cobranza
├── Storage (documentos-solicitudes)
└── Realtime (notificaciones cambios de estado)
```

### Flujo de datos

```
Asesor (Ventas)                                      Cliente
    │                                                    │
    ├─ Crea ficha de campo                               │
    ├─ Pre-evalúa crédito                                │
    ├─ Crea solicitud (wizard 4 pasos)                   │
    ├─ Captura documentos                                │
    ├─ Envía a comité                                    │
    └─ Gestiona cartera vencida                          │
         │                                               │
         ▼                                               ▼
    ┌─────────────────────────────────────────────┐
    │              Supabase (DB única)             │
    │  perfiles_clientes ──── solicitudes_credito │
    │  cuentas_ahorro   ──── tarjetas_credito     │
    └─────────────────────────────────────────────┘
                                                         │
                                                         ├─ Consulta saldo ahorros
                                                         ├─ Consulta deuda tarjeta
                                                         └─ Consulta estado solicitudes
```

## Inicio rápido

### Requisitos

- Flutter 3.41+
- Dart 3.11+
- Node.js 18+ (solo para seed de usuarios)

### 1. Configurar Supabase

Ejecutar en el SQL Editor de Supabase (Dashboard > SQL Editor):

1. `supabase/migrations/00001_schema.sql` al `00009_m12_clientes_banca_movil.sql`
2. `supabase/seed.sql`

### 2. Crear usuarios de prueba

```bash
cd appbanco_cajatacna_ventas
node backend/recreate_users.js
```

### 3. Sembrar datos financieros

Ejecutar en SQL Editor de Supabase:
- `appbanco_cajatacna_cliente/backend_legacy_local/src/migrations/003_seed_clientes_supabase.sql`

### 4. Ejecutar apps

```bash
# App Cliente
cd appbanco_cajatacna_cliente
flutter pub get
flutter run

# App Ventas
cd appbanco_cajatacna_ventas
flutter pub get
flutter run
```

### 5. Build APK

```bash
cd appbanco_cajatacna_cliente
flutter build apk --debug
# APK en: build/app/outputs/flutter-apk/app-debug.apk
```

## Estructura del proyecto

```
CajaTacna/
├── appbanco_cajatacna_cliente/    # App Banca Móvil (clientes)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── services/              # SupabaseService
│   │   ├── viewmodel/             # AuthViewModel, HomeViewModel
│   │   ├── view/
│   │   │   ├── auth/              # LoginScreen
│   │   │   └── home/              # Dashboard, Cuentas, Créditos, Perfil
│   │   ├── navigation/
│   │   └── ui/theme/
│   └── backend_legacy_local/      # Backend Node.js anterior (obsoleto)
│
├── appbanco_cajatacna_ventas/     # App Fuerza de Ventas (asesores)
│   ├── lib/
│   │   ├── services/              # SupabaseService
│   │   ├── model/                 # Asesor, Solicitud, Ficha, etc.
│   │   ├── viewmodel/             # 15 ViewModels
│   │   └── view/                  # ~30 pantallas (M1-M11)
│   ├── backend/                   # API Node.js auxiliar
│   └── supabase/
│       ├── migrations/            # Migraciones SQL
│       └── seed.sql               # Datos demo
```

## Módulos de Ventas

| Módulo | Funcionalidad |
|---|---|
| M1 | Login y autenticación |
| M2-M3 | Rutas GPS y fichas de campo |
| M4 | Campañas y pre-evaluación |
| M5 | Solicitudes (wizard 4 pasos) |
| M6 | Captura de documentos |
| M7 | Consulta a bureaus |
| M8 | Transmisión a comité |
| M9 | Historial y notificaciones |
| M10 | Cartera vencida y cobranza |
| M11 | Reportes de productividad |

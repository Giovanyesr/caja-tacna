# Caja Tacna - Banca Móvil (Clientes)

App móvil para clientes de **Caja Tacna**. Consulta de saldos de ahorro, tarjetas de crédito, y seguimiento de solicitudes en tiempo real.

## Credenciales de prueba

| DNI | Número tarjeta | Contraseña |
|---|---|---|
| `12345678` | `4111111111111111` | `202610` |

## Funcionalidades

- Inicio de sesión con DNI o número de tarjeta VISA
- Dashboard con saldo de cuenta de ahorros y deuda de tarjeta
- Lista de cuentas de ahorro con saldos
- Tarjetas de crédito: límite, deuda, disponible
- Seguimiento de solicitudes de crédito creadas por asesores
- Perfil del cliente

## Stack

- Flutter 3.41 / Dart 3.11
- Provider (MVVM)
- Supabase (Auth + PostgreSQL)

## Requisitos

- Flutter SDK 3.41+
- Conexión a Internet
- Supabase project configurado (ver README raíz)

## Instalación

```bash
flutter pub get
flutter run
```

## Build

```bash
flutter build apk --debug
# APK: build/app/outputs/flutter-apk/app-debug.apk
```

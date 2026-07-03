# Funcionalidades por App

## appbanco_cajatacna_cliente — Banca Móvil (Clientes)

| Módulo | Funcionalidad | Estado |
|--------|--------------|--------|
| **Autenticación** | Login con DNI (8 dígitos) o número de tarjeta VISA (16 dígitos) | ✅ |
| | Autenticación biométrica (huella dactilar / facial) | ✅ |
| | Recordar tarjeta y DNI (SharedPreferences) | ✅ |
| | Cierre de sesión | ✅ |
| **Dashboard** | Saldo de cuenta de ahorro | ✅ |
| | Deuda de tarjeta de crédito | ✅ |
| | Últimas transferencias | ✅ |
| | Últimos pagos de servicios | ✅ |
| | Últimos desembolsos de crédito | ✅ |
| | Acciones rápidas (6 botones) | ✅ |
| **Cuentas de Ahorro** | Lista de cuentas con saldo | ✅ |
| | Detalle de cuenta (número, saldo) | ✅ |
| | Gráfico de saldo promedio mensual (fl_chart) | ✅ |
| | Historial de movimientos mensuales | ✅ |
| **Tarjetas de Crédito** | Lista de tarjetas con límite, deuda, disponible | ✅ |
| | Detalle de tarjeta | ✅ |
| | Pago de tarjeta (seleccionar cuenta origen, monto) | ✅ |
| | Historial de pagos | ✅ |
| **Solicitudes de Crédito** | Lista de solicitudes propias (por DNI) | ✅ |
| | Seguimiento en tiempo real (Realtime subscriptions) | ✅ |
| | Estados: borrador → pendiente_envio → enviado → ... → desembolsado | ✅ |
| | Crear nueva solicitud desde la app | ✅ |
| | Confirmación con número de expediente | ✅ |
| **Transferencias** | Transferencia entre cuentas propias | ✅ |
| | Transferencia a terceros | ✅ |
| | Transferencia interbancaria | ✅ |
| | Historial de transferencias | ✅ |
| **Pago de Servicios** | Lista de servicios disponibles (luz, agua, teléfono, internet, TV, seguro, impuesto) | ✅ |
| | Pago con código de suministro | ✅ |
| | Historial de pagos | ✅ |
| **Adelanto de Sueldo** | Solicitar adelanto (monto + cuenta destino) | ✅ |
| **Tipo de Cambio** | Consultar cotizaciones (compra/venta) | ✅ |
| **Agencias** | Buscador de sucursales (agencia, oficina especial, ventanilla) | ✅ |
| **Simulador de Crédito** | Cálculo local de cuota mensual (amortización francesa) | ✅ |
| | Sliders: monto, plazo, TEA | ✅ |
| | Tabla de amortización completa | ✅ |
| **Perfil** | Datos personales (nombres, DNI, tipo negocio, etc.) | ✅ |
| | Modo oscuro (toggle) | ✅ |
| | Estado del cliente (prospecto, activo, moroso, etc.) | ✅ |
| **Notificaciones** | Realtime: actualización de solicitudes | ✅ |

---

## appbanco_cajatacna_ventas — Fuerza de Ventas (Asesores)

| Módulo | Funcionalidad | Estado |
|--------|--------------|--------|
| **Autenticación** | Login con código de empleado | ✅ |
| | Verificación de sesión existente | ✅ |
| **Dashboard** | Embudo de colocaciones (vw_embudo_colocacion) | ✅ |
| | Métricas del asesor (vw_dashboard_asesor) | ✅ |
| | Alertas no leídas | ✅ |
| **Rutas (M2-M3)** | Planificación de ruta diaria | ✅ |
| | Mapa con ubicaciones (flutter_map + OpenStreetMap) | ✅ |
| | Coordenadas GPS manuales (lat/lng editables) | ✅ |
| | Ruta optimizada por Haversine (km reales) | ✅ |
| | Estado de visita: pendiente, visitado | ✅ |
| | Cartera: fichas + solicitudes activas | ✅ |
| **Fichas de Campo (M3)** | Registro de ficha de campo | ✅ |
| | Cliente nuevo o prospecto | ✅ |
| | Score transaccional asociado | ✅ |
| | Negocio, distrito, tipo de visita | ✅ |
| | Soporte offline | ✅ |
| **Campañas (M4)** | Campañas activas asignadas al asesor | ✅ |
| | Gestión de campaña (marcar gestionada) | ✅ |
| | Detección de clientes desertores | ✅ |
| **Pre-Evaluación (M4)** | Evaluación de crédito en campo | ✅ |
| | Cálculo de score + monto máximo sugerido | ✅ |
| **Solicitudes (M5)** | Wizard de 4 pasos para crear solicitud | ✅ |
| | Datos del cliente (desde ficha o nuevo) | ✅ |
| | Monto, plazo, garantía, destino | ✅ |
| | TEA con/sin seguro de desgravamen (40.92%/43.92%) | ✅ |
| | Cálculo de cuota estimada (francés) | ✅ |
| | Promover solicitud a comité | ✅ |
| | Recepcionar solicitud | ✅ |
| | Registrar visita de campo | ✅ |
| **Documentos (M6)** | Captura de fotos desde cámara | ✅ |
| | Subida a Supabase Storage | ✅ |
| | Lista de documentos por solicitud | ✅ |
| | Eliminación de documentos | ✅ |
| **Buró (M7)** | Consulta a centrales de riesgo | ✅ |
| | Visualización de resultado por DNI | ✅ |
| | Historial de consultas | ✅ |
| **Transmisión a Comité (M8)** | Enviar solicitud completa a comité | ✅ |
| **Historial (M9)** | Historial de cambios de estado | ✅ |
| | Notas internas por solicitud | ✅ |
| | Notificaciones al asesor | ✅ |
| **Cartera Vencida (M10)** | Lista de clientes en mora | ✅ |
| | Días de mora, saldo vencido | ✅ |
| | Gestión de cobranza (llamada, visita, compromiso) | ✅ |
| | Actualización de saldo vencido | ✅ |
| **Supervisión (M11)** | Visitas de supervisión | ✅ |
| | Checklist de supervisión | ✅ |
| **Reportes** | Reporte de productividad del asesor | ✅ |
| **Suscripciones** | Realtime: cambios en solicitudes | ✅ |

---

## cajatacna_admin_web — Panel Administrativo (Web)

| Módulo | Funcionalidad | Estado |
|--------|--------------|--------|
| **Autenticación** | Login con email y contraseña | ✅ |
| | Verificación de rol (administrador / supervisor) | ✅ |
| | Restauración de sesión | ✅ |
| | Cierre de sesión | ✅ |
| **Dashboard** | Total desembolsado histórico | ✅ |
| | Clientes activos | ✅ |
| | Solicitudes pendientes (enviado, recibido_comite, en_evaluacion) | ✅ |
| | Asesores activos | ✅ |
| | Morosidad (porcentaje) | ✅ |
| | Colocaciones del mes | ✅ |
| | Monto promedio por préstamo | ✅ |
| | Tabla de productividad por asesor | ✅ |
| | Indicador de carga / error / reintento | ✅ |
| **Solicitudes** | Lista paginada con scroll infinito | ✅ |
| | Botones de filtro por estado (Todos, enviado, aprobado, etc.) | ✅ |
| | Detalle completo de solicitud | ✅ |
| | Información general (expediente, DNI, teléfono, destino) | ✅ |
| | Detalle financiero (monto, plazo, TEM, cuota, total, costo financiero) | ✅ |
| | Historial de cambios de estado | ✅ |
| | **Decisión de comité**: botones Aprobar / Condicionar / Rechazar | ✅ |
| | Diálogo de confirmación | ✅ |
| | Diálogo para monto reducido en condicionado | ✅ |
| | Feedback visual post-decisión | ✅ |
| **Clientes** | Lista paginada con scroll infinito | ✅ |
| | Búsqueda por DNI, nombres o apellidos | ✅ |
| | Detalle del cliente (datos personales, cuentas de ahorro) | ✅ |
| | Solicitudes del cliente | ✅ |
| | Historial de buró del cliente | ✅ |
| **Asesores** | Lista de asesores con agencia | ✅ |
| | Código, especialidad, zona asignada | ✅ |
| | Metas vs real (visitas, créditos, monto) | ✅ |
| **Cartera Vencida** | Lista de registros en mora | ✅ |
| | Nombre del cliente, DNI, días de mora | ✅ |
| | Saldo vencido y monto original | ✅ |
| | Color-coding: >60 días (rojo) / ≤60 días (naranja) | ✅ |
| | ⚠️ Sin paginación — carga todos los registros | ⚠️ |
| **Reportes** | Reporte mensual histórico (RPC get_reporte_mensual) | ✅ |
| | Reporte por agencia (desembolsado, solicitudes del mes) | ✅ |
| **Configuración** | Información del sistema (versión de la app) | ✅ |
| **Sidebar** | Navegación entre 7 módulos | ✅ |
| | Nombre del usuario logueado | ✅ |
| | Botón de cierre de sesión | ✅ |
| **UX** | Diseño responsive (adaptable a escritorio/tablet) | ✅ |
| | Splash screen con gradiente rojo | ✅ |
| | Logo corporativo | ✅ |
| | RefreshIndicator en todas las pantallas | ✅ |
| | Manejo de errores con SnackBar/banners | ✅ |
| | Animaciones de entrada (FadeTransition) | ✅ |

---

## Resumen por App

| App | Módulos | Funcionalidades | Tech Stack |
|-----|---------|-----------------|------------|
| **Cliente** | 14 | Consulta saldos, pagos, transferencias, solicitudes, perfil | Flutter Mobile, Supabase Auth + DB |
| **Ventas** | 16 | Ciclo de crédito completo, rutas GPS, fichas, buró, cobranza | Flutter Mobile, Supabase Auth + DB + Storage + Realtime |
| **Admin Web** | 9 | Dashboard KPIs, gestión solicitudes, clientes, asesores, cartera, reportes | Flutter Web, Supabase Auth + DB |

**Total: ~80 pantallas, ~30 RPCs, 86 solicitudes semilla, 51 perfiles de clientes**

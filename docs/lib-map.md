# Mapa completo de `lib`

Inventario de rutas actuales bajo `lib/`. Usa este archivo como primer salto cuando no sepas donde vive una responsabilidad.

## Entrypoint y app

| Ruta | Tags | Responsabilidad |
| --- | --- | --- |
| [`lib/main.dart`](../lib/main.dart) | `entrypoint`, `riverpod` | Inicializa Flutter y monta `ProviderScope` con `PterodactylMobileApp`. |
| [`lib/src/app.dart`](../lib/src/app.dart) | `app`, `theme`, `routing` | Configura `ShadApp.router`, tema claro/oscuro y `appRouterProvider`. |
| [`lib/src/assets/logo.png`](../lib/src/assets/logo.png) | `assets`, `branding` | Logo usado por componentes de marca. |

## Core

| Ruta | Tags | Responsabilidad |
| --- | --- | --- |
| [`lib/src/core/config/panel_url.dart`](../lib/src/core/config/panel_url.dart) | `utils`, `validation`, `config` | Normaliza y valida URLs de panel; fuerza HTTPS salvo localhost. |
| [`lib/src/core/di/providers.dart`](../lib/src/core/di/providers.dart) | `di`, `providers`, `riverpod` | Providers globales para secure storage, cookies, credenciales, auth, Cloudflare y dashboard. |
| [`lib/src/core/errors/app_exception.dart`](../lib/src/core/errors/app_exception.dart) | `errors`, `http`, `cloudflare` | Excepciones tipadas: red, Pterodactyl, WebSocket, storage, validacion y Cloudflare Access. |
| [`lib/src/core/http/cloudflare_detector.dart`](../lib/src/core/http/cloudflare_detector.dart) | `http`, `cloudflare`, `auth` | Detecta respuestas de Cloudflare Access: login requerido o acceso prohibido. |
| [`lib/src/core/http/panel_http_client.dart`](../lib/src/core/http/panel_http_client.dart) | `http`, `csrf`, `cookies`, `errors` | Wrapper Dio para paneles: cookies, XSRF, parseo, errores por capa y logs con redaccion. |
| [`lib/src/core/http/secure_cookie_store.dart`](../lib/src/core/http/secure_cookie_store.dart) | `storage`, `cookies`, `auth` | Guarda cookies por perfil en `SecureJsonStore`; importa cookies HTTP y WebView. |
| [`lib/src/core/router/app_router.dart`](../lib/src/core/router/app_router.dart) | `routing`, `views` | Define rutas `/`, `/login`, `/accounts`, `/dashboard`. |
| [`lib/src/core/router/session_gate_screen.dart`](../lib/src/core/router/session_gate_screen.dart) | `routing`, `auth`, `session-gate` | Pantalla raiz que decide si navegar a login o dashboard segun cuenta activa. |
| [`lib/src/core/storage/secure_json_store.dart`](../lib/src/core/storage/secure_json_store.dart) | `storage`, `json`, `secure-storage` | Lee/escribe JSON sobre `FlutterSecureStorage`. |
| [`lib/src/core/theme/app_theme.dart`](../lib/src/core/theme/app_theme.dart) | `theme`, `ui` | Define temas shadcn claro/oscuro y extension de colores semanticos. |
| [`lib/src/core/utils/cpu_fraction.dart`](../lib/src/core/utils/cpu_fraction.dart) | `utils`, `dashboard`, `metrics` | Calcula uso CPU normalizado para tarjetas de servidor. |
| [`lib/src/core/utils/dashboard_server_load.dart`](../lib/src/core/utils/dashboard_server_load.dart) | `utils`, `dashboard`, `metrics` | Combina CPU/memoria/disco para estimar carga agregada de servidor. |
| [`lib/src/core/utils/disk_fraction.dart`](../lib/src/core/utils/disk_fraction.dart) | `utils`, `dashboard`, `metrics` | Calcula uso de disco normalizado. |
| [`lib/src/core/utils/format_bytes.dart`](../lib/src/core/utils/format_bytes.dart) | `utils`, `formatting` | Convierte bytes a B/KB/MB/GB/TB. |
| [`lib/src/core/utils/format_duration.dart`](../lib/src/core/utils/format_duration.dart) | `utils`, `formatting` | Convierte milisegundos de uptime a texto compacto. |
| [`lib/src/core/utils/memory_fraction.dart`](../lib/src/core/utils/memory_fraction.dart) | `utils`, `dashboard`, `metrics` | Calcula uso de memoria normalizado. |
| [`lib/src/core/utils/server_state.dart`](../lib/src/core/utils/server_state.dart) | `utils`, `dashboard`, `state` | Deriva estado y etiqueta visible de servidor. |
| [`lib/src/core/utils/state_color.dart`](../lib/src/core/utils/state_color.dart) | `utils`, `theme`, `state` | Mapea estados de servidor a colores del tema. |

## Autenticacion

| Ruta | Tags | Responsabilidad |
| --- | --- | --- |
| [`lib/src/features/auth/models/auth_models.dart`](../lib/src/features/auth/models/auth_models.dart) | `auth`, `models` | Outcomes de login: exito, 2FA, reCAPTCHA y Cloudflare Access. |
| [`lib/src/features/auth/presentation/login_screen.dart`](../lib/src/features/auth/presentation/login_screen.dart) | `auth`, `views`, `forms` | Pantalla de login, 2FA, reintentos y derivacion a desafios externos. |
| [`lib/src/features/auth/presentation/recaptcha_challenge_screen.dart`](../lib/src/features/auth/presentation/recaptcha_challenge_screen.dart) | `auth`, `recaptcha`, `webview` | WebView que resuelve reCAPTCHA e inyecta puente JS para devolver token. |
| [`lib/src/features/auth/presentation/cloudflare_access_screen.dart`](../lib/src/features/auth/presentation/cloudflare_access_screen.dart) | `auth`, `cloudflare`, `webview` | WebView para completar Cloudflare Access y volver al login. |
| [`lib/src/features/auth/services/auth_session_service.dart`](../lib/src/features/auth/services/auth_session_service.dart) | `auth`, `csrf`, `recaptcha`, `credentials` | Orquesta login Pterodactyl, CSRF, 2FA, guardado de cuenta, logout y limpieza. |
| [`lib/src/features/auth/services/cloudflare_access_service.dart`](../lib/src/features/auth/services/cloudflare_access_service.dart) | `auth`, `cloudflare`, `cookies` | Verifica sesion Cloudflare Access e importa/limpia cookies desde WebView. |

## Credenciales y vault local

| Ruta | Tags | Responsabilidad |
| --- | --- | --- |
| [`lib/src/features/credentials/credential_manager.dart`](../lib/src/features/credentials/credential_manager.dart) | `credentials`, `storage`, `auth` | CRUD del vault seguro, cuenta activa y perfiles guardados. |
| [`lib/src/features/credentials/models/account_profile.dart`](../lib/src/features/credentials/models/account_profile.dart) | `credentials`, `models` | Perfil local de usuario Pterodactyl autenticado. |
| [`lib/src/features/credentials/models/active_account.dart`](../lib/src/features/credentials/models/active_account.dart) | `credentials`, `models`, `session` | Par `PanelProfile` + `AccountProfile` elegido como cuenta activa. |
| [`lib/src/features/credentials/models/credential_vault.dart`](../lib/src/features/credentials/models/credential_vault.dart) | `credentials`, `models`, `storage` | Contenedor serializable de paneles, cuentas y cuenta activa. |
| [`lib/src/features/credentials/models/panel_profile.dart`](../lib/src/features/credentials/models/panel_profile.dart) | `credentials`, `models` | Perfil local de panel y generacion estable de `panelId`. |

## Dashboard

| Ruta | Tags | Responsabilidad |
| --- | --- | --- |
| [`lib/src/features/dashboard/dashboard_service.dart`](../lib/src/features/dashboard/dashboard_service.dart) | `dashboard`, `pterodactyl-api`, `http` | Carga servidores y recursos desde `ClientApi` para construir `DashboardSnapshot`. |
| [`lib/src/features/dashboard/presentation/dashboard_metrics.dart`](../lib/src/features/dashboard/presentation/dashboard_metrics.dart) | `dashboard`, `metrics` | Calcula resumen: total, online, errores de stats y servidor de mayor carga. |
| [`lib/src/features/dashboard/presentation/dashboard_screen.dart`](../lib/src/features/dashboard/presentation/dashboard_screen.dart) | `dashboard`, `views`, `routing` | Pantalla principal autenticada: carga snapshot, tabs, reload, logout y re-login. |

## Componentes visuales

| Ruta | Tags | Responsabilidad |
| --- | --- | --- |
| [`lib/src/features/components/providers/app_page.dart`](../lib/src/features/components/providers/app_page.dart) | `components`, `layout` | Contenedor responsive con ancho maximo y padding. |
| [`lib/src/features/components/providers/app_surface.dart`](../lib/src/features/components/providers/app_surface.dart) | `components`, `layout`, `surface` | Superficie reutilizable con borde, color, padding y tap opcional. |
| [`lib/src/features/components/custom/empty_state.dart`](../lib/src/features/components/custom/empty_state.dart) | `components`, `empty-state` | Estado vacio con icono, titulo, mensaje y accion. |
| [`lib/src/features/components/custom/ptero_brand_header.dart`](../lib/src/features/components/custom/ptero_brand_header.dart) | `components`, `branding` | Encabezado de marca con logo, titulo y subtitulo. |
| [`lib/src/features/components/custom/status_badge.dart`](../lib/src/features/components/custom/status_badge.dart) | `components`, `status` | Badge visual para estados con color/icono. |
| [`lib/src/features/components/custom/top_bar.dart`](../lib/src/features/components/custom/top_bar.dart) | `components`, `navigation` | Barra superior reutilizable con titulo, subtitulo, leading y acciones. |
| [`lib/src/features/components/custom/account_manager/account_action.dart`](../lib/src/features/components/custom/account_manager/account_action.dart) | `components`, `accounts` | Enum de acciones de cuenta: actualizar credenciales o eliminar. |
| [`lib/src/features/components/custom/account_manager/account_card.dart`](../lib/src/features/components/custom/account_manager/account_card.dart) | `components`, `accounts`, `credentials` | Tarjeta de cuenta guardada con seleccion y acciones. |
| [`lib/src/features/components/custom/account_manager/screen.dart`](../lib/src/features/components/custom/account_manager/screen.dart) | `components`, `accounts`, `views` | Widget publico que crea el estado del account manager. |
| [`lib/src/features/components/custom/account_manager/screen_state.dart`](../lib/src/features/components/custom/account_manager/screen_state.dart) | `components`, `accounts`, `credentials` | UI/estado de gestion de cuentas: listar, seleccionar, actualizar y eliminar. |
| [`lib/src/features/components/custom/dashboard/server_card.dart`](../lib/src/features/components/custom/dashboard/server_card.dart) | `components`, `dashboard`, `metrics` | Tarjeta de servidor con estado, direccion y metricas CPU/memoria/disco/uptime. |
| [`lib/src/features/components/custom/dashboard/stats_card.dart`](../lib/src/features/components/custom/dashboard/stats_card.dart) | `components`, `dashboard`, `metrics` | Tile de estadistica para resumen del dashboard. |
| [`lib/src/features/components/navigation/section_title.dart`](../lib/src/features/components/navigation/section_title.dart) | `components`, `navigation` | Titulo de seccion con trailing opcional. |
| [`lib/src/features/components/navigation/dashboard/dashboard_error.dart`](../lib/src/features/components/navigation/dashboard/dashboard_error.dart) | `components`, `dashboard`, `errors` | Vista de error del dashboard con retry y login. |
| [`lib/src/features/components/navigation/dashboard/dashboard_navigation.dart`](../lib/src/features/components/navigation/dashboard/dashboard_navigation.dart) | `components`, `dashboard`, `navigation` | Navegacion inferior/lateral por tabs del dashboard. |
| [`lib/src/features/components/navigation/dashboard/tabs/account.dart`](../lib/src/features/components/navigation/dashboard/tabs/account.dart) | `components`, `dashboard`, `accounts` | Tab de cuenta activa con info, cambio de cuenta, re-login y logout. |
| [`lib/src/features/components/navigation/dashboard/tabs/home.dart`](../lib/src/features/components/navigation/dashboard/tabs/home.dart) | `components`, `dashboard`, `metrics` | Tab home con resumen, servidor destacado y acciones hacia lista completa. |
| [`lib/src/features/components/navigation/dashboard/tabs/notifications.dart`](../lib/src/features/components/navigation/dashboard/tabs/notifications.dart) | `components`, `dashboard`, `notifications` | Tab placeholder de notificaciones. |
| [`lib/src/features/components/navigation/dashboard/tabs/server_list.dart`](../lib/src/features/components/navigation/dashboard/tabs/server_list.dart) | `components`, `dashboard`, `servers` | Tab de lista completa de servidores. |
| [`lib/src/features/components/navigation/dashboard/tabs/tab_view.dart`](../lib/src/features/components/navigation/dashboard/tabs/tab_view.dart) | `components`, `dashboard`, `navigation` | Ensambla header y contenido segun tab seleccionado. |

## API Pterodactyl y modelos

| Ruta | Tags | Responsabilidad |
| --- | --- | --- |
| [`lib/src/pterodactyl/api/application_api.dart`](../lib/src/pterodactyl/api/application_api.dart) | `pterodactyl-api`, `application-api`, `http` | Cliente para endpoints `/api/application/*`: usuarios, locations, nodes, servers, databases, nests/eggs. |
| [`lib/src/pterodactyl/api/client_api.dart`](../lib/src/pterodactyl/api/client_api.dart) | `pterodactyl-api`, `client-api`, `http` | Cliente para endpoints `/api/client/*`: cuenta, servidores, archivos, databases, schedules, backups, network. |
| [`lib/src/pterodactyl/api/realtime_service.dart`](../lib/src/pterodactyl/api/realtime_service.dart) | `pterodactyl-api`, `websocket`, `wings` | Conexion WebSocket a Wings con auth token, eventos broadcast y refresh de token. |
| [`lib/src/pterodactyl/api/remote_api.dart`](../lib/src/pterodactyl/api/remote_api.dart) | `pterodactyl-api`, `remote-api`, `http` | Cliente para endpoints `/api/remote/*` usados por Wings/remote. |
| [`lib/src/pterodactyl/models/client_account.dart`](../lib/src/pterodactyl/models/client_account.dart) | `models`, `client-api`, `account` | Modelo de cuenta Pterodactyl Client API. |
| [`lib/src/pterodactyl/models/client_server.dart`](../lib/src/pterodactyl/models/client_server.dart) | `models`, `client-api`, `server` | Modelo de servidor visible por usuario, limites y allocations. |
| [`lib/src/pterodactyl/models/dashboard_server.dart`](../lib/src/pterodactyl/models/dashboard_server.dart) | `models`, `dashboard` | Combina `ClientServer`, stats opcionales y error de stats. |
| [`lib/src/pterodactyl/models/json_types.dart`](../lib/src/pterodactyl/models/json_types.dart) | `models`, `json`, `utils` | Alias `JsonMap` y helpers defensivos para Fractal/JSON. |
| [`lib/src/pterodactyl/models/resource_usage.dart`](../lib/src/pterodactyl/models/resource_usage.dart) | `models`, `server-stats` | Uso de memoria, CPU, disco, red y uptime. |
| [`lib/src/pterodactyl/models/server_allocation.dart`](../lib/src/pterodactyl/models/server_allocation.dart) | `models`, `network`, `server` | Allocation IP/puerto/alias/notas y direccion visible. |
| [`lib/src/pterodactyl/models/server_limit.dart`](../lib/src/pterodactyl/models/server_limit.dart) | `models`, `server` | Limites de memoria, swap, disco, IO, CPU, OOM y threads. |
| [`lib/src/pterodactyl/models/server_stats.dart`](../lib/src/pterodactyl/models/server_stats.dart) | `models`, `server-stats` | Estado runtime, suspension y `ResourceUsage`. |
| [`lib/src/pterodactyl/models/websocket_credentials.dart`](../lib/src/pterodactyl/models/websocket_credentials.dart) | `models`, `websocket`, `wings` | Token y URL socket para WebSocket Wings. |

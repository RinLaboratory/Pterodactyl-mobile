# Documentacion de navegacion de `lib`

Este directorio resume la estructura actual de `lib/` para encontrar rapido donde vive cada responsabilidad del cliente movil de Pterodactyl.

La app es un cliente Flutter para paneles Pterodactyl. Usa Riverpod para inyeccion/estado, GoRouter para rutas, shadcn_ui para UI, Dio para HTTP, flutter_inappwebview para Cloudflare Access/reCAPTCHA, flutter_secure_storage para secretos persistentes y web_socket_channel para eventos Wings.

## Indice

| Documento | Para que sirve |
| --- | --- |
| [`lib-map.md`](lib-map.md) | Inventario completo de archivos bajo `lib/`, con tags y responsabilidad por ruta. |
| [`utilities.md`](utilities.md) | Funciones reutilizables: URL, JSON, formato, estado/color/carga de servidores. |
| [`models-and-types.md`](models-and-types.md) | Modelos, tipos, errores y outcomes de autenticacion. |
| [`components.md`](components.md) | Componentes visuales custom, providers de layout, tabs y account manager. |
| [`authentication.md`](authentication.md) | Login, 2FA, reCAPTCHA, Cloudflare Access, cookies y secure storage. |
| [`pterodactyl-api.md`](pterodactyl-api.md) | Clientes HTTP/WebSocket y matriz de metodos disponibles contra Pterodactyl. |
| [`view-flow.md`](view-flow.md) | Diagramas de flujo de vistas y navegacion implementada. |

## Mapa rapido

| Si buscas... | Ve a... | Tags |
| --- | --- | --- |
| Punto de entrada de la app | [`../lib/main.dart`](../lib/main.dart), [`../lib/src/app.dart`](../lib/src/app.dart) | `entrypoint`, `app` |
| Rutas y decision inicial de sesion | [`../lib/src/core/router/app_router.dart`](../lib/src/core/router/app_router.dart), [`../lib/src/core/router/session_gate_screen.dart`](../lib/src/core/router/session_gate_screen.dart) | `routing`, `session-gate` |
| Providers globales Riverpod | [`../lib/src/core/di/providers.dart`](../lib/src/core/di/providers.dart) | `di`, `providers` |
| Cliente HTTP base, cookies y errores HTTP | [`../lib/src/core/http/panel_http_client.dart`](../lib/src/core/http/panel_http_client.dart), [`../lib/src/core/http/secure_cookie_store.dart`](../lib/src/core/http/secure_cookie_store.dart), [`../lib/src/core/errors/app_exception.dart`](../lib/src/core/errors/app_exception.dart) | `http`, `storage`, `errors` |
| Login, 2FA, reCAPTCHA y Cloudflare Access | [`../lib/src/features/auth`](../lib/src/features/auth) | `auth`, `recaptcha`, `cloudflare` |
| Secure storage y perfiles/cuentas | [`../lib/src/core/storage/secure_json_store.dart`](../lib/src/core/storage/secure_json_store.dart), [`../lib/src/features/credentials`](../lib/src/features/credentials) | `storage`, `credentials` |
| API Pterodactyl Client/Application/Remote | [`../lib/src/pterodactyl/api`](../lib/src/pterodactyl/api) | `pterodactyl-api` |
| Modelos de respuesta Pterodactyl | [`../lib/src/pterodactyl/models`](../lib/src/pterodactyl/models) | `models`, `json` |
| Dashboard y carga de servidores | [`../lib/src/features/dashboard`](../lib/src/features/dashboard), [`../lib/src/features/components/navigation/dashboard`](../lib/src/features/components/navigation/dashboard) | `dashboard`, `components` |
| Componentes visuales reutilizables | [`../lib/src/features/components`](../lib/src/features/components) | `components`, `ui` |
| Helpers de formato/estado/metricas | [`../lib/src/core/utils`](../lib/src/core/utils) | `utils` |
| Tema visual | [`../lib/src/core/theme/app_theme.dart`](../lib/src/core/theme/app_theme.dart) | `theme` |

## Tags globales

| Tag | Significado |
| --- | --- |
| `entrypoint` | Arranque Flutter y configuracion superior de la app. |
| `routing` | GoRouter, pantallas raiz y redirecciones por estado de sesion. |
| `di` | Providers Riverpod para servicios compartidos. |
| `http` | Cliente HTTP, manejo de respuestas, cookies, CSRF y deteccion Cloudflare. |
| `storage` | Persistencia segura basada en flutter_secure_storage. |
| `auth` | Login Pterodactyl, 2FA, reCAPTCHA, Cloudflare Access y logout. |
| `credentials` | Vault local de paneles/cuentas y cuenta activa. |
| `pterodactyl-api` | Wrappers para endpoints Pterodactyl Client, Application, Remote y WebSocket. |
| `models` | Clases/tipos usados para mapear datos. |
| `components` | Widgets custom y navegacion visual. |
| `dashboard` | Carga, metricas y vistas del dashboard. |
| `utils` | Funciones reutilizables pequeñas. |
| `theme` | Definicion de tema, colores y extensiones visuales. |
| `errors` | Excepciones tipadas y clasificacion de fallos. |

## Regla de alcance

Esta documentacion se limita a `lib/`. Solo referencia `pubspec.yaml` para contexto de dependencias y `docs/`/`AGENTS.md` para guias de trabajo.

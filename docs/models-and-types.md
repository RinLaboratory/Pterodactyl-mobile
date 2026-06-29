# Modelos y tipado

Este documento agrupa clases de datos, outcomes y tipos auxiliares. Si una consulta pregunta "que forma tiene esto?", empieza aqui.

## Modelos Pterodactyl

| Archivo | Clase/tipo | Representa |
| --- | --- | --- |
| [`lib/src/pterodactyl/models/client_account.dart`](../lib/src/pterodactyl/models/client_account.dart) | `ClientAccount` | Cuenta devuelta por `/api/client/account`: id, admin, username, email, nombres, idioma y `displayName`. |
| [`lib/src/pterodactyl/models/client_server.dart`](../lib/src/pterodactyl/models/client_server.dart) | `ClientServer` | Servidor visible para el usuario: identificador, uuid, nombre, nodo, descripcion, estado, flags, limites y allocations. |
| [`lib/src/pterodactyl/models/dashboard_server.dart`](../lib/src/pterodactyl/models/dashboard_server.dart) | `DashboardServer` | Wrapper para dashboard: `ClientServer`, `ServerStats?` y `statsError?`. |
| [`lib/src/pterodactyl/models/resource_usage.dart`](../lib/src/pterodactyl/models/resource_usage.dart) | `ResourceUsage` | Uso runtime: memoria, CPU absoluta, disco, red rx/tx y uptime. |
| [`lib/src/pterodactyl/models/server_allocation.dart`](../lib/src/pterodactyl/models/server_allocation.dart) | `ServerAllocation` | IP/puerto, default, alias, notas y getter `address`. |
| [`lib/src/pterodactyl/models/server_limit.dart`](../lib/src/pterodactyl/models/server_limit.dart) | `ServerLimits` | Limites de memoria, swap, disco, IO, CPU, OOM y threads. |
| [`lib/src/pterodactyl/models/server_stats.dart`](../lib/src/pterodactyl/models/server_stats.dart) | `ServerStats` | Estado actual, suspension y recursos. |
| [`lib/src/pterodactyl/models/websocket_credentials.dart`](../lib/src/pterodactyl/models/websocket_credentials.dart) | `WebsocketCredentials` | Token y URL socket para abrir WebSocket Wings. |
| [`lib/src/pterodactyl/models/json_types.dart`](../lib/src/pterodactyl/models/json_types.dart) | `JsonMap` y helpers | Base para parseo tolerante de JSON/Fractal. |

## Modelos locales de credenciales

| Archivo | Clase/tipo | Representa |
| --- | --- | --- |
| [`lib/src/features/credentials/models/panel_profile.dart`](../lib/src/features/credentials/models/panel_profile.dart) | `PanelProfile` | Panel conocido localmente: id estable, baseUrl, displayName y timestamps. |
| [`lib/src/features/credentials/models/account_profile.dart`](../lib/src/features/credentials/models/account_profile.dart) | `AccountProfile` | Cuenta autenticada en un panel: userId, username, email, displayName, admin y timestamps. |
| [`lib/src/features/credentials/models/active_account.dart`](../lib/src/features/credentials/models/active_account.dart) | `ActiveAccount` | Cuenta activa compuesta por panel + cuenta; expone `profileId` como `account.id`. |
| [`lib/src/features/credentials/models/credential_vault.dart`](../lib/src/features/credentials/models/credential_vault.dart) | `CredentialVault` | Snapshot serializable de paneles, cuentas y `activeAccountId`. |

## Outcomes de autenticacion

| Archivo | Clase | Cuando aparece |
| --- | --- | --- |
| [`lib/src/features/auth/models/auth_models.dart`](../lib/src/features/auth/models/auth_models.dart) | `LoginSucceeded` | El login termino y hay una `ActiveAccount` guardada. |
| [`lib/src/features/auth/models/auth_models.dart`](../lib/src/features/auth/models/auth_models.dart) | `LoginNeedsTwoFactor` | El panel pide OTP o recovery token; conserva `baseUri`, `profileId`, `confirmationToken` y CSRF opcional. |
| [`lib/src/features/auth/models/auth_models.dart`](../lib/src/features/auth/models/auth_models.dart) | `LoginNeedsRecaptcha` | El panel expone reCAPTCHA activo y hace falta resolver `siteKey`. |
| [`lib/src/features/auth/models/auth_models.dart`](../lib/src/features/auth/models/auth_models.dart) | `LoginNeedsCloudflareAccess` | Cloudflare Access bloquea la API hasta completar sesion en WebView. |
| [`lib/src/features/auth/models/auth_models.dart`](../lib/src/features/auth/models/auth_models.dart) | `RecaptchaConfig` | Resultado de parsear `window.SiteConfiguration` de la pagina login. |

## Errores tipados

| Archivo | Clase/tipo | Uso |
| --- | --- | --- |
| [`lib/src/core/errors/app_exception.dart`](../lib/src/core/errors/app_exception.dart) | `FailureLayer` | Capa del fallo: `network`, `cloudflareAccess`, `pterodactyl`, `websocket`, `storage`, `validation`. |
| [`lib/src/core/errors/app_exception.dart`](../lib/src/core/errors/app_exception.dart) | `AppException` | Error base con mensaje, capa, status y causa opcional. |
| [`lib/src/core/errors/app_exception.dart`](../lib/src/core/errors/app_exception.dart) | `PterodactylApiError` | Item de error devuelto por Pterodactyl. |
| [`lib/src/core/errors/app_exception.dart`](../lib/src/core/errors/app_exception.dart) | `PterodactylApiException` | Error HTTP/API de Pterodactyl; detecta sesiones no autenticadas. |
| [`lib/src/core/errors/app_exception.dart`](../lib/src/core/errors/app_exception.dart) | `CloudflareAccessException` | Error especifico de Cloudflare Access con `CloudflareAccessState`. |
| [`lib/src/core/errors/app_exception.dart`](../lib/src/core/errors/app_exception.dart) | `CloudflareAccessState` | Estados: unknown, authenticated, expired, forbidden, login required. |

## Donde agregar nuevos tipos

- Respuestas Pterodactyl con forma estable: `lib/src/pterodactyl/models`.
- Estado persistido local: `lib/src/features/credentials/models`.
- Resultado de un flujo de login/auth: `lib/src/features/auth/models`.
- Errores transversales: `lib/src/core/errors`.

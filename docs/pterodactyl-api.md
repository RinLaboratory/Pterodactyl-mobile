# API interna para Pterodactyl

La comunicacion con Pterodactyl usa `PanelHttpClient` como capa base y wrappers por familia de endpoints.

## Capa base HTTP

| Archivo | Clase/tipo | Responsabilidad |
| --- | --- | --- |
| [`lib/src/core/http/panel_http_client.dart`](../lib/src/core/http/panel_http_client.dart) | `PanelHttpClient` | Wrapper sobre Dio con `baseUri`, `profileId`, cookies persistidas, XSRF, parseo tipado, manejo de errores y logs debug con redaccion. |
| [`lib/src/core/http/panel_http_client.dart`](../lib/src/core/http/panel_http_client.dart) | `HttpResponseKind` | Define parseo esperado: `json`, `text`, `empty`. |
| [`lib/src/core/http/secure_cookie_store.dart`](../lib/src/core/http/secure_cookie_store.dart) | `SecureCookieStore` | Construye headers `Cookie`, guarda `Set-Cookie`, importa cookies WebView y limpia perfiles. |
| [`lib/src/core/http/cloudflare_detector.dart`](../lib/src/core/http/cloudflare_detector.dart) | `CloudflareDetector` | Identifica respuestas Cloudflare Access antes de tratarlas como error Pterodactyl. |

`PanelHttpClient.request<T>` devuelve datos ya parseados. `rawRequest` devuelve `Response<dynamic>` y se usa cuando hay que inspeccionar headers/body sin lanzar parseo normal.

## Client API: `/api/client/*`

Archivo: [`lib/src/pterodactyl/api/client_api.dart`](../lib/src/pterodactyl/api/client_api.dart)

### Cuenta

| Metodo wrapper | HTTP | Ruta | Query/body relevante |
| --- | --- | --- | --- |
| `listServers` | `GET` | `/api/client` | `include`, `per_page`, `filter[...]` |
| `getPermissions` | `GET` | `/api/client/permissions` | - |
| `getAccount` | `GET` | `/api/client/account` | - |
| `getTwoFactorSetup` | `GET` | `/api/client/account/two-factor` | - |
| `enableTwoFactor` | `POST` | `/api/client/account/two-factor` | body: `code`, `password` |
| `disableTwoFactor` | `POST` | `/api/client/account/two-factor/disable` | body: `password` |
| `updateEmail` | `PUT` | `/api/client/account/email` | body: `email`, `password` |
| `updatePassword` | `PUT` | `/api/client/account/password` | body: `current_password`, `password`, `password_confirmation` |
| `getAccountActivity` | `GET` | `/api/client/account/activity` | `filter[event]`, `per_page` |
| `listAccountApiKeys` | `GET` | `/api/client/account/api-keys` | - |
| `createAccountApiKey` | `POST` | `/api/client/account/api-keys` | body: `description`, `allowed_ips` |
| `revokeAccountApiKey` | `DELETE` | `/api/client/account/api-keys/{identifier}` | - |
| `listSshKeys` | `GET` | `/api/client/account/ssh-keys` | - |
| `addSshKey` | `POST` | `/api/client/account/ssh-keys` | body: `name`, `public_key` |
| `removeSshKey` | `POST` | `/api/client/account/ssh-keys/remove` | body: `fingerprint` |

### Servidores y consola

| Metodo wrapper | HTTP | Ruta | Query/body relevante |
| --- | --- | --- | --- |
| `getServer` | `GET` | `/api/client/servers/{server}` | `include` |
| `getWebsocketCredentials` | `GET` | `/api/client/servers/{server}/websocket` | - |
| `getServerResources` | `GET` | `/api/client/servers/{server}/resources` | - |
| `getServerActivity` | `GET` | `/api/client/servers/{server}/activity` | `filter[event]`, `per_page` |
| `sendCommand` | `POST` | `/api/client/servers/{server}/command` | body: `command` |
| `sendPowerSignal` | `POST` | `/api/client/servers/{server}/power` | body: `signal` |

### Databases

| Metodo wrapper | HTTP | Ruta | Query/body relevante |
| --- | --- | --- | --- |
| `listDatabases` | `GET` | `/api/client/servers/{server}/databases` | `include=password` si se pide password |
| `createDatabase` | `POST` | `/api/client/servers/{server}/databases` | body: `database`, `remote` |
| `rotateDatabasePassword` | `POST` | `/api/client/servers/{server}/databases/{database}/rotate-password` | - |
| `deleteDatabase` | `DELETE` | `/api/client/servers/{server}/databases/{database}` | - |

### Files

| Metodo wrapper | HTTP | Ruta | Query/body relevante |
| --- | --- | --- | --- |
| `listFiles` | `GET` | `/api/client/servers/{server}/files/list` | `directory` |
| `readFile` | `GET` | `/api/client/servers/{server}/files/contents` | `file`, response text |
| `getFileDownloadUrl` | `GET` | `/api/client/servers/{server}/files/download` | `file` |
| `renameFiles` | `PUT` | `/api/client/servers/{server}/files/rename` | body: `root`, `files` |
| `copyFile` | `POST` | `/api/client/servers/{server}/files/copy` | body: `location` |
| `writeFile` | `POST` | `/api/client/servers/{server}/files/write` | `file`, body text/plain |
| `compressFiles` | `POST` | `/api/client/servers/{server}/files/compress` | body: `root`, `files` |
| `decompressFile` | `POST` | `/api/client/servers/{server}/files/decompress` | body: `root`, `file` |
| `deleteFiles` | `POST` | `/api/client/servers/{server}/files/delete` | body: `root`, `files` |
| `createFolder` | `POST` | `/api/client/servers/{server}/files/create-folder` | body: `root`, `name` |
| `pullFile` | `POST` | `/api/client/servers/{server}/files/pull` | body: `url`, `directory`, `filename`, `use_header`, `foreground` |

### Schedules, backups y network

| Metodo wrapper | HTTP | Ruta | Query/body relevante |
| --- | --- | --- | --- |
| `listSchedules` | `GET` | `/api/client/servers/{server}/schedules` | - |
| `getSchedule` | `GET` | `/api/client/servers/{server}/schedules/{schedule}` | - |
| `createSchedule` | `POST` | `/api/client/servers/{server}/schedules` | body libre `JsonMap` |
| `updateSchedule` | `POST` | `/api/client/servers/{server}/schedules/{schedule}` | body libre `JsonMap` |
| `deleteSchedule` | `DELETE` | `/api/client/servers/{server}/schedules/{schedule}` | - |
| `listBackups` | `GET` | `/api/client/servers/{server}/backups` | - |
| `createBackup` | `POST` | `/api/client/servers/{server}/backups` | body libre `JsonMap` |
| `getBackup` | `GET` | `/api/client/servers/{server}/backups/{backup}` | - |
| `getBackupDownloadUrl` | `GET` | `/api/client/servers/{server}/backups/{backup}/download` | - |
| `restoreBackup` | `POST` | `/api/client/servers/{server}/backups/{backup}/restore` | body: `truncate` |
| `deleteBackup` | `DELETE` | `/api/client/servers/{server}/backups/{backup}` | - |
| `listNetworkAllocations` | `GET` | `/api/client/servers/{server}/network/allocations` | - |
| `createNetworkAllocation` | `POST` | `/api/client/servers/{server}/network/allocations` | - |
| `updateNetworkAllocation` | `POST` | `/api/client/servers/{server}/network/allocations/{allocation}` | body: `notes` |
| `setPrimaryAllocation` | `POST` | `/api/client/servers/{server}/network/allocations/{allocation}/primary` | - |
| `deleteNetworkAllocation` | `DELETE` | `/api/client/servers/{server}/network/allocations/{allocation}` | - |

## Application API: `/api/application/*`

Archivo: [`lib/src/pterodactyl/api/application_api.dart`](../lib/src/pterodactyl/api/application_api.dart)

| Metodo wrapper | HTTP | Ruta | Query/body relevante |
| --- | --- | --- | --- |
| `listUsers` | `GET` | `/api/application/users` | `include`, `per_page` |
| `getUser` | `GET` | `/api/application/users/{userId}` | `include` |
| `createUser` | `POST` | `/api/application/users` | body libre |
| `updateUser` | `PATCH` | `/api/application/users/{userId}` | body libre |
| `deleteUser` | `DELETE` | `/api/application/users/{userId}` | - |
| `listLocations` | `GET` | `/api/application/locations` | `include` |
| `getLocation` | `GET` | `/api/application/locations/{locationId}` | `include` |
| `createLocation` | `POST` | `/api/application/locations` | body libre |
| `updateLocation` | `PATCH` | `/api/application/locations/{locationId}` | body libre |
| `deleteLocation` | `DELETE` | `/api/application/locations/{locationId}` | - |
| `listNodes` | `GET` | `/api/application/nodes` | `include` |
| `getNode` | `GET` | `/api/application/nodes/{nodeId}` | `include` |
| `getNodeConfiguration` | `GET` | `/api/application/nodes/{nodeId}/configuration` | - |
| `createNode` | `POST` | `/api/application/nodes` | body libre |
| `updateNode` | `PATCH` | `/api/application/nodes/{nodeId}` | body libre |
| `deleteNode` | `DELETE` | `/api/application/nodes/{nodeId}` | - |
| `listAllocations` | `GET` | `/api/application/nodes/{nodeId}/allocations` | `include` |
| `createAllocations` | `POST` | `/api/application/nodes/{nodeId}/allocations` | body libre |
| `deleteAllocation` | `DELETE` | `/api/application/nodes/{nodeId}/allocations/{allocationId}` | - |
| `listServers` | `GET` | `/api/application/servers` | `include`, `per_page` |
| `getServer` | `GET` | `/api/application/servers/{serverId}` | `include` |
| `getServerExternal` | `GET` | `/api/application/servers/external/{externalId}` | `include` |
| `createServer` | `POST` | `/api/application/servers` | body libre |
| `updateServerDetails` | `PATCH` | `/api/application/servers/{serverId}/details` | body libre |
| `updateServerBuild` | `PATCH` | `/api/application/servers/{serverId}/build` | body libre |
| `updateServerStartup` | `PATCH` | `/api/application/servers/{serverId}/startup` | body libre |
| `suspendServer` | `POST` | `/api/application/servers/{serverId}/suspend` | - |
| `unsuspendServer` | `POST` | `/api/application/servers/{serverId}/unsuspend` | - |
| `reinstallServer` | `POST` | `/api/application/servers/{serverId}/reinstall` | - |
| `deleteServer` | `DELETE` | `/api/application/servers/{serverId}` o `/force` | `force` agrega sufijo `/force` |
| `listServerDatabases` | `GET` | `/api/application/servers/{serverId}/databases` | - |
| `getServerDatabase` | `GET` | `/api/application/servers/{serverId}/databases/{databaseId}` | - |
| `createServerDatabase` | `POST` | `/api/application/servers/{serverId}/databases` | body libre |
| `resetServerDatabasePassword` | `POST` | `/api/application/servers/{serverId}/databases/{databaseId}/reset-password` | - |
| `deleteServerDatabase` | `DELETE` | `/api/application/servers/{serverId}/databases/{databaseId}` | - |
| `listDatabaseHosts` | `GET` | `/api/application/databases` | `include` |
| `getDatabaseHost` | `GET` | `/api/application/databases/{hostId}` | `include` |
| `createDatabaseHost` | `POST` | `/api/application/databases` | body libre |
| `updateDatabaseHost` | `PATCH` | `/api/application/databases/{hostId}` | body libre |
| `deleteDatabaseHost` | `DELETE` | `/api/application/databases/{hostId}` | - |
| `listNests` | `GET` | `/api/application/nests` | `include` |
| `getNest` | `GET` | `/api/application/nests/{nestId}` | `include` |
| `listEggs` | `GET` | `/api/application/nests/{nestId}/eggs` | `include` |
| `getEgg` | `GET` | `/api/application/nests/{nestId}/eggs/{eggId}` | `include` |

## Remote API: `/api/remote/*`

Archivo: [`lib/src/pterodactyl/api/remote_api.dart`](../lib/src/pterodactyl/api/remote_api.dart)

| Metodo wrapper | HTTP | Ruta | Query/body relevante |
| --- | --- | --- | --- |
| `authenticateSftp` | `POST` | `/api/remote/sftp/auth` | body libre |
| `listServers` | `GET` | `/api/remote/servers` | - |
| `resetServerStates` | `POST` | `/api/remote/servers/reset` | body libre |
| `reportActivity` | `POST` | `/api/remote/activity` | body libre |
| `getServer` | `GET` | `/api/remote/servers/{uuid}` | - |
| `getServerInstall` | `GET` | `/api/remote/servers/{uuid}/install` | - |
| `updateServerInstall` | `POST` | `/api/remote/servers/{uuid}/install` | body libre |
| `reportTransferFailure` | `POST` | `/api/remote/servers/{uuid}/transfer/failure` | body libre |
| `reportTransferSuccess` | `POST` | `/api/remote/servers/{uuid}/transfer/success` | body libre |
| `getBackupUpload` | `GET` | `/api/remote/backups/{backup}` | - |
| `updateBackupStatus` | `POST` | `/api/remote/backups/{backup}` | body libre |
| `restoreBackup` | `POST` | `/api/remote/backups/{backup}/restore` | body libre |

## WebSocket Wings

Archivo: [`lib/src/pterodactyl/api/realtime_service.dart`](../lib/src/pterodactyl/api/realtime_service.dart)

| Metodo | Uso |
| --- | --- |
| `connect(serverIdentifier)` | Cierra conexion previa, pide `getWebsocketCredentials` al `ClientApi` y abre socket Wings. |
| `disconnect({code, reason})` | Cierra el canal actual. |
| `send(event, [payload])` | Envia JSON `{event, args}`; si no hay socket lanza `AppException` de capa websocket. |
| `events` | Stream broadcast de `WingsEvent`. |

Notas:

- Al abrir socket, manda `auth` con el token recibido.
- Si recibe `token expiring`, `token expired` o `jwt error`, pide credenciales nuevas y reautentica.
- Adjunta cookies del `SecureCookieStore` para el `profileId` activo cuando abre la conexion.

## Consumidores actuales

| Archivo | Consume | Uso |
| --- | --- | --- |
| [`lib/src/features/dashboard/dashboard_service.dart`](../lib/src/features/dashboard/dashboard_service.dart) | `ClientApi` | Lista servidores y carga recursos por servidor para `DashboardSnapshot`. |
| [`lib/src/features/auth/services/auth_session_service.dart`](../lib/src/features/auth/services/auth_session_service.dart) | `PanelHttpClient`, `ClientApi` | Login web, checkpoint 2FA, logout y obtencion de cuenta. |

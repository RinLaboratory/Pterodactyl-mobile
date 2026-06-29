# Utilidades y funciones reutilizables

Este documento lista funciones pequeñas y helpers que se reutilizan desde varias capas. Si la tarea es transformar datos, normalizar entrada, formatear texto o derivar estado visual, empieza aqui.

## URL y validacion

| Archivo | Simbolos | Uso |
| --- | --- | --- |
| [`lib/src/core/config/panel_url.dart`](../lib/src/core/config/panel_url.dart) | `normalizePanelUrl`, `PanelUrlException` | Convierte texto de panel a `Uri` canonica. Agrega `https://` si falta esquema, rechaza host vacio y solo permite `http` para localhost. |

## JSON y Fractal

| Archivo | Simbolos | Uso |
| --- | --- | --- |
| [`lib/src/pterodactyl/models/json_types.dart`](../lib/src/pterodactyl/models/json_types.dart) | `JsonMap` | Alias de `Map<String, Object?>` para respuestas JSON. |
| [`lib/src/pterodactyl/models/json_types.dart`](../lib/src/pterodactyl/models/json_types.dart) | `asJsonMap`, `asJsonList` | Conversion defensiva desde `Object?` a map/list sin romper cuando el payload no coincide. |
| [`lib/src/pterodactyl/models/json_types.dart`](../lib/src/pterodactyl/models/json_types.dart) | `fractalAttributes`, `fractalList` | Extraen `attributes` y listas desde respuestas Fractal de Pterodactyl. |
| [`lib/src/pterodactyl/models/json_types.dart`](../lib/src/pterodactyl/models/json_types.dart) | `intValue`, `doubleValue`, `boolValue` | Parseo tolerante para numeros/bools que pueden llegar como tipos nativos o strings. |

## Formato visible

| Archivo | Funcion | Uso |
| --- | --- | --- |
| [`lib/src/core/utils/format_bytes.dart`](../lib/src/core/utils/format_bytes.dart) | `formatBytes(int bytes)` | Muestra bytes en B/KB/MB/GB/TB para metricas de memoria, disco y red. |
| [`lib/src/core/utils/format_duration.dart`](../lib/src/core/utils/format_duration.dart) | `formatDuration(int milliseconds)` | Muestra uptime desde milisegundos en dias/horas/minutos. |

## Estado y color de servidor

| Archivo | Funcion | Uso |
| --- | --- | --- |
| [`lib/src/core/utils/server_state.dart`](../lib/src/core/utils/server_state.dart) | `isServerOnline` | Determina si un `DashboardServer` esta online segun stats disponibles. |
| [`lib/src/core/utils/server_state.dart`](../lib/src/core/utils/server_state.dart) | `serverState` | Deriva estado tecnico del server. |
| [`lib/src/core/utils/server_state.dart`](../lib/src/core/utils/server_state.dart) | `serverStateLabel` | Convierte estado tecnico a etiqueta visible. |
| [`lib/src/core/utils/state_color.dart`](../lib/src/core/utils/state_color.dart) | `stateColor` | Mapea estado a color semantico del tema shadcn. |

## Metricas normalizadas

| Archivo | Funcion | Uso |
| --- | --- | --- |
| [`lib/src/core/utils/cpu_fraction.dart`](../lib/src/core/utils/cpu_fraction.dart) | `cpuFraction` | Fraccion 0..1 de uso CPU, considerando limite CPU si existe. |
| [`lib/src/core/utils/memory_fraction.dart`](../lib/src/core/utils/memory_fraction.dart) | `memoryFraction`, `memoryUsageLabel` | Fraccion 0..1 de memoria usada contra limite en MB y etiqueta visible de RAM; si no hay limite muestra uso absoluto. |
| [`lib/src/core/utils/disk_fraction.dart`](../lib/src/core/utils/disk_fraction.dart) | `diskFraction` | Fraccion 0..1 de disco usado contra limite en MB. |
| [`lib/src/core/utils/dashboard_server_load.dart`](../lib/src/core/utils/dashboard_server_load.dart) | `dashboardServerLoad` | Carga combinada para ordenar/destacar servidores en dashboard. |

## Persistencia segura generica

| Archivo | Clase | Uso |
| --- | --- | --- |
| [`lib/src/core/storage/secure_json_store.dart`](../lib/src/core/storage/secure_json_store.dart) | `SecureJsonStore` | Guarda/lee mapas y listas JSON sobre `FlutterSecureStorage`. Es la base del vault y de cookies persistidas. |

## Criterio de busqueda

- Para helpers visuales de dashboard, busca primero `lib/src/core/utils`.
- Para parseo de respuestas Pterodactyl, busca primero `lib/src/pterodactyl/models/json_types.dart`.
- Para valores persistidos de forma segura, busca primero `SecureJsonStore` y despues el manager concreto que lo use.

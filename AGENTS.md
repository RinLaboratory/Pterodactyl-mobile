# Guia para agentes - pterodactyl-mobile

## Que hace este repositorio

Este repositorio contiene una app movil Flutter para gestionar un panel Pterodactyl. La app permite autenticar usuarios contra un panel, manejar sesiones protegidas por cookies, resolver flujos de Cloudflare Access y reCAPTCHA mediante WebView, guardar perfiles/cuentas en secure storage y mostrar un dashboard con servidores, estado y metricas de recursos.

La arquitectura visible bajo `lib/` esta organizada asi:

- `lib/main.dart` y `lib/src/app.dart`: arranque, Riverpod y app shadcn_ui.
- `lib/src/core`: infraestructura compartida: rutas, DI, tema, HTTP, cookies, storage seguro, errores y utilidades.
- `lib/src/features/auth`: login Pterodactyl, 2FA, reCAPTCHA, Cloudflare Access y logout.
- `lib/src/features/credentials`: vault local de paneles/cuentas y cuenta activa.
- `lib/src/features/dashboard`: carga del dashboard y resumen de servidores.
- `lib/src/features/components`: componentes custom, layouts, tabs y account manager.
- `lib/src/pterodactyl`: wrappers de API Client/Application/Remote, WebSocket Wings y modelos de respuesta.

Para buscar rapido, empieza por `docs/README.md` y `docs/lib-map.md`. Esos documentos clasifican cada archivo bajo `lib/` por responsabilidad y tags.

## Alcance recomendado

Cuando una consulta pida entender o cambiar comportamiento actual, prioriza:

1. Leer la documentacion en `docs/`.
2. Inspeccionar solo los archivos relevantes bajo `lib/`.
3. Leer `pubspec.yaml` solo si hace falta confirmar dependencias.

Evita mapear carpetas fuera de `lib/` salvo que la tarea lo pida explicitamente. Para documentacion, escribe en `docs/`. Para instrucciones de agentes, actualiza este archivo.

## Sandbox y permisos en Windows

En este entorno Windows, el manejo de permisos del sandbox suele funcionar mal para operaciones fuera del sandbox. En la practica, cualquier operacion fuera de los roots permitidos puede requerir aprobacion explicita y no conviene perder tiempo reintentando comandos shell que no avanzan o quedan bloqueados.

Reglas practicas:

- Si una operacion necesita salir del workspace/sandbox, pide permisos antes de insistir.
- No encadenes intentos equivalentes cuando Windows no responde o el sandbox bloquea acceso.
- Prefiere comandos simples, de solo lectura y dentro del workspace.
- Para editar archivos del repo, usa herramientas de edicion del agente dentro del workspace.
- No uses comandos destructivos ni operaciones de git que escriban indices/refs sin aprobacion clara.

## Flutter, analyze y format

En este repo, `flutter analyze` y especialmente `dart format` pueden quedarse con procesos colgados en Windows o aparentar no hacer nada durante mucho tiempo.

Recomendacion:

- No ejecutes `dart format` a ciegas.
- Si necesitas verificar cambios Flutter/Dart, prefiere una unica ejecucion repo-wide de `flutter analyze` con cuidado y timeout/monitoreo.
- No te limites solo al scope de archivos que tocaste si el objetivo es verificar que no rompiste otra parte del repo; usa `flutter analyze` para todo el repositorio cuando sea viable.
- Si `flutter analyze` se cuelga, reportalo claramente en la respuesta final y no sigas relanzandolo sin una razon nueva.

## Convenciones utiles

- Documentacion y notas internas en espanol.
- Mantener links relativos a archivos reales cuando se documente estructura.
- Para busquedas, usar `rg` o `rg --files` primero.
- Para APIs Pterodactyl, revisar `docs/pterodactyl-api.md` antes de abrir wrappers.
- Para flujos visuales, revisar `docs/view-flow.md` antes de tocar rutas o pantallas.

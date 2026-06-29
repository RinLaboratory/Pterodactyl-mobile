# Componentes disponibles

Este documento lista widgets custom y pantallas compuestas bajo `lib/src/features/components` y presentacion relacionada. Para cambios visuales, busca aqui antes de crear un widget nuevo.

## Layout base

| Archivo | Widget | Uso |
| --- | --- | --- |
| [`lib/src/features/components/providers/app_page.dart`](../lib/src/features/components/providers/app_page.dart) | `AppPage` | Contenedor responsive con `maxWidth` y padding; usado en pantallas centradas o de ancho controlado. |
| [`lib/src/features/components/providers/app_surface.dart`](../lib/src/features/components/providers/app_surface.dart) | `AppSurface` | Superficie con padding, borde, color y `onTap`; base de paneles/tarjetas no especializadas. |

## Componentes custom generales

| Archivo | Widget | Uso |
| --- | --- | --- |
| [`lib/src/features/components/custom/ptero_brand_header.dart`](../lib/src/features/components/custom/ptero_brand_header.dart) | `PteroBrandHeader` | Logo + titulo + subtitulo; usado en login/session gate. |
| [`lib/src/features/components/custom/top_bar.dart`](../lib/src/features/components/custom/top_bar.dart) | `AppTopBar` | Header de pantalla con leading/actions. |
| [`lib/src/features/components/custom/status_badge.dart`](../lib/src/features/components/custom/status_badge.dart) | `StatusBadge` | Badge para estado visual con color e icono opcional. |
| [`lib/src/features/components/custom/empty_state.dart`](../lib/src/features/components/custom/empty_state.dart) | `AppEmptyState` | Estado vacio reutilizable con accion opcional. |
| [`lib/src/features/components/navigation/section_title.dart`](../lib/src/features/components/navigation/section_title.dart) | `SectionTitle` | Titulo de seccion con trailing. |

## Dashboard

| Archivo | Widget | Uso |
| --- | --- | --- |
| [`lib/src/features/dashboard/presentation/dashboard_screen.dart`](../lib/src/features/dashboard/presentation/dashboard_screen.dart) | `DashboardScreen` | Pantalla autenticada principal. Carga snapshot, maneja selected tab, reload, logout y vuelta a login. |
| [`lib/src/features/components/navigation/dashboard/tabs/tab_view.dart`](../lib/src/features/components/navigation/dashboard/tabs/tab_view.dart) | `DashboardTabView` | Selecciona contenido de tab y muestra header de dashboard. |
| [`lib/src/features/components/navigation/dashboard/dashboard_navigation.dart`](../lib/src/features/components/navigation/dashboard/dashboard_navigation.dart) | `DashboardNavigation` | Navegacion por indices de tab. |
| [`lib/src/features/components/navigation/dashboard/dashboard_error.dart`](../lib/src/features/components/navigation/dashboard/dashboard_error.dart) | `DashboardError` | Error recuperable del dashboard con retry/login. |
| [`lib/src/features/components/navigation/dashboard/tabs/home.dart`](../lib/src/features/components/navigation/dashboard/tabs/home.dart) | `HomeTab` | Resumen de servidores, servidor destacado y acceso a lista completa. |
| [`lib/src/features/components/navigation/dashboard/tabs/server_list.dart`](../lib/src/features/components/navigation/dashboard/tabs/server_list.dart) | `ServerListTab` | Lista completa de servidores. |
| [`lib/src/features/components/navigation/dashboard/tabs/notifications.dart`](../lib/src/features/components/navigation/dashboard/tabs/notifications.dart) | `NotificationsTab` | Placeholder de notificaciones. |
| [`lib/src/features/components/navigation/dashboard/tabs/account.dart`](../lib/src/features/components/navigation/dashboard/tabs/account.dart) | `AccountTab` | Info de cuenta activa, cambio de cuenta, re-login y logout. |
| [`lib/src/features/components/custom/dashboard/server_card.dart`](../lib/src/features/components/custom/dashboard/server_card.dart) | `ServerCard` | Tarjeta de servidor con estado, direccion y barras de recursos. |
| [`lib/src/features/components/custom/dashboard/stats_card.dart`](../lib/src/features/components/custom/dashboard/stats_card.dart) | `StatTile` | Tile compacto para metricas de resumen. |

## Account manager

| Archivo | Widget/tipo | Uso |
| --- | --- | --- |
| [`lib/src/features/components/custom/account_manager/screen.dart`](../lib/src/features/components/custom/account_manager/screen.dart) | `AccountManagerScreen` | Entrada de la ruta `/accounts`; delega estado en `AccountManagerScreenState`. |
| [`lib/src/features/components/custom/account_manager/screen_state.dart`](../lib/src/features/components/custom/account_manager/screen_state.dart) | `AccountManagerScreenState` | Pantalla de cuentas guardadas: carga vault, selecciona activa, actualiza credenciales y elimina cuentas. |
| [`lib/src/features/components/custom/account_manager/account_card.dart`](../lib/src/features/components/custom/account_manager/account_card.dart) | `AccountCard` | Tarjeta por cuenta guardada con estado selected/active/busy y menu de acciones. |
| [`lib/src/features/components/custom/account_manager/account_action.dart`](../lib/src/features/components/custom/account_manager/account_action.dart) | `AccountAction` | Acciones soportadas por tarjeta: `updateCredentials`, `deleteAccount`. |

## Pantallas auth relacionadas

| Archivo | Widget | Uso |
| --- | --- | --- |
| [`lib/src/features/auth/presentation/login_screen.dart`](../lib/src/features/auth/presentation/login_screen.dart) | `LoginScreen`, `LoginPrefill` | Form de login, modo 2FA/recovery y derivacion a reCAPTCHA/Cloudflare. |
| [`lib/src/features/auth/presentation/recaptcha_challenge_screen.dart`](../lib/src/features/auth/presentation/recaptcha_challenge_screen.dart) | `RecaptchaChallengeScreen` | WebView temporal que devuelve token reCAPTCHA al login. |
| [`lib/src/features/auth/presentation/cloudflare_access_screen.dart`](../lib/src/features/auth/presentation/cloudflare_access_screen.dart) | `CloudflareAccessScreen` | WebView temporal para completar Cloudflare Access y luego importar cookies. |

## Reglas practicas

- Usa `AppPage` + `AppSurface` para pantallas centradas o paneles de contenido.
- Usa `StatusBadge` junto con helpers de `server_state.dart` y `state_color.dart` para estados de servidor.
- Para nuevas vistas autenticadas, integra en `DashboardTabView` y `DashboardNavigation` si pertenecen al dashboard actual.
- Para acciones de cuenta, modifica `AccountAction`, `AccountCard` y `AccountManagerScreenState` juntos.

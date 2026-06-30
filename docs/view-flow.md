# Flujo de vistas actual

Diagramas de navegacion implementada hasta ahora. La app usa GoRouter para rutas principales y `Navigator.push` para desafios temporales de WebView.

## Rutas principales

Definidas en [`lib/src/core/router/app_router.dart`](../lib/src/core/router/app_router.dart).

```mermaid
flowchart TD
  App["main.dart\nProviderScope + PterodactylMobileApp"] --> Router["appRouterProvider\nGoRouter"]
  Router --> Root["/ \nSessionGateScreen"]
  Router --> Login["/login\nLoginScreen"]
  Router --> Accounts["/accounts\nAccountManagerScreen"]
  Router --> Dashboard["/dashboard\nDashboardScreen"]

  Root --> ActiveProvider["activeAccountProvider"]
  ActiveProvider --> HasAccount{"Cuenta activa?"}
  HasAccount -->|No| Login
  HasAccount -->|Si| Dashboard
```

## Login y desafios

Implementado entre [`login_screen.dart`](../lib/src/features/auth/presentation/login_screen.dart), [`auth_session_service.dart`](../lib/src/features/auth/services/auth_session_service.dart), [`recaptcha_challenge_screen.dart`](../lib/src/features/auth/presentation/recaptcha_challenge_screen.dart) y [`cloudflare_access_screen.dart`](../lib/src/features/auth/presentation/cloudflare_access_screen.dart).

```mermaid
flowchart TD
  LoginScreen["LoginScreen\nsubmit"] --> LoginService["AuthSessionService.login"]
  LoginService --> CFCheck["CloudflareAccessService.ensureAccessSession"]
  CFCheck --> CFNeeded{"Cloudflare login requerido?"}
  CFNeeded -->|Si| CFOutcome["LoginNeedsCloudflareAccess"]
  CFOutcome --> CFWebView["CloudflareAccessScreen\nNavigator.push"]
  CFWebView --> ImportCookies["importCloudflareCookies"]
  ImportCookies --> LoginService

  CFNeeded -->|No| LoginPage["GET /auth/login\nCSRF + SiteConfiguration"]
  LoginPage --> RecaptchaNeeded{"reCAPTCHA requerido?"}
  RecaptchaNeeded -->|Si| RecaptchaOutcome["LoginNeedsRecaptcha"]
  RecaptchaOutcome --> RecaptchaWebView["RecaptchaChallengeScreen\nNavigator.push"]
  RecaptchaWebView --> Token["token reCAPTCHA"]
  Token --> LoginService

  RecaptchaNeeded -->|No| PasswordPost["POST /auth/login"]
  LoginService --> PasswordPost
  PasswordPost --> TwoFactorNeeded{"2FA requerido?"}
  TwoFactorNeeded -->|Si| TwoFactorUI["LoginScreen\nmodo OTP/recovery"]
  TwoFactorUI --> Checkpoint["POST /auth/login/checkpoint"]
  Checkpoint --> Finish["_finishAuthenticatedLogin"]

  TwoFactorNeeded -->|No| Finish
  Finish --> Account["GET /api/client/account"]
  Account --> Vault["CredentialManager.saveAuthenticatedAccount"]
  Vault --> Success["LoginSucceeded"]
  Success --> Dashboard["context.go('/dashboard')"]
```

## Dashboard y tabs

Implementado entre [`dashboard_screen.dart`](../lib/src/features/dashboard/presentation/dashboard_screen.dart), [`dashboard_service.dart`](../lib/src/features/dashboard/dashboard_service.dart) y [`tab_view.dart`](../lib/src/features/components/navigation/dashboard/tabs/tab_view.dart).

```mermaid
flowchart TD
  Dashboard["/dashboard\nDashboardScreen"] --> Active["activeAccountProvider"]
  Active --> ActiveOk{"Hay cuenta activa?"}
  ActiveOk -->|No| Login["/login"]
  ActiveOk -->|Si| Load["DashboardService.load"]
  Load --> Servers["ClientApi.listServers"]
  Servers --> Stats["ClientApi.getServerResources por servidor"]
  Stats --> Snapshot["DashboardSnapshot"]
  Snapshot --> Metrics["DashboardOverview.fromSnapshot"]
  Metrics --> Tabs["DashboardTabView"]
  Snapshot --> Poller["Timer 5s\nsolo Home y Server List"]
  Poller --> RefreshStats["DashboardService.refreshStats\ngetServerResources por servidor"]
  RefreshStats --> Snapshot

  Tabs --> Tab0["HomeTab\nselectedTab 0"]
  Tabs --> Tab1["ServerListTab\nselectedTab 1"]
  Tabs --> Tab2["NotificationsTab\nselectedTab 2"]
  Tabs --> Tab3["AccountTab\nselectedTab default"]

  Tab0 --> ShowAll["onShowAllServers"]
  ShowAll --> Tab1
  Tabs --> Reload["pull-to-refresh"]
  Reload --> Load
  Tabs --> Logout["onLogout"]
  Logout --> AuthLogout["AuthSessionService.logout"]
  AuthLogout --> Login
```

## Gestion de cuentas

Implementado en [`AccountManagerScreen`](../lib/src/features/components/custom/account_manager/screen.dart) y [`AccountManagerScreenState`](../lib/src/features/components/custom/account_manager/screen_state.dart).

```mermaid
flowchart TD
  Entry["/accounts\nAccountManagerScreen"] --> LoadVault["CredentialManager.loadVault"]
  LoadVault --> Empty{"Hay cuentas?"}
  Empty -->|No| Login["/login"]
  Empty -->|Si| Cards["AccountCard por cuenta"]

  Cards --> Select["Seleccionar cuenta"]
  Select --> SetActive["CredentialManager.setActiveAccount"]
  SetActive --> Dashboard["/dashboard"]

  Cards --> Update["AccountAction.updateCredentials"]
  Update --> LoginPrefill["/login con LoginPrefill\npanel + user + profileId"]

  Cards --> Delete["AccountAction.deleteAccount"]
  Delete --> Confirm["Dialog confirmacion"]
  Confirm --> Forget["AuthSessionService.forgetAccount"]
  Forget --> ReloadVault["Recargar vault"]
  ReloadVault --> Cards
```

## Navegacion secundaria

| Origen | Accion | Destino |
| --- | --- | --- |
| `SessionGateScreen` | cuenta activa null | `/login` |
| `SessionGateScreen` | cuenta activa existe | `/dashboard` |
| `LoginScreen` | boton cuentas | `/accounts` |
| `LoginScreen` | `LoginSucceeded` | `/dashboard` |
| `LoginScreen` | `LoginNeedsRecaptcha` | `RecaptchaChallengeScreen` via `Navigator.push` |
| `LoginScreen` | `LoginNeedsCloudflareAccess` | `CloudflareAccessScreen` via `Navigator.push` |
| `DashboardScreen` | cuenta activa null/error auth | `/login` |
| `DashboardScreen` | logout | `/login` |
| `DashboardScreen` | re-login | `/login?panel=...&user=...` con `LoginPrefill` |
| `AccountTab` | gestionar cuentas | `/accounts` |
| `AccountManagerScreenState` | activar cuenta | `/dashboard` |
| `AccountManagerScreenState` | actualizar credenciales | `/login` con `LoginPrefill` |

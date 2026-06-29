# Autenticacion, Cloudflare, reCAPTCHA y secure storage

La autenticacion esta repartida entre UI, servicios HTTP, cookies seguras y vault de cuentas. El flujo principal vive en `AuthSessionService` y la UI lo consume desde `LoginScreen`.

## Archivos clave

| Area | Archivo | Responsabilidad |
| --- | --- | --- |
| UI login | [`lib/src/features/auth/presentation/login_screen.dart`](../lib/src/features/auth/presentation/login_screen.dart) | Form principal, modo 2FA/recovery, manejo de outcomes y navegacion a desafios. |
| Servicio de sesion | [`lib/src/features/auth/services/auth_session_service.dart`](../lib/src/features/auth/services/auth_session_service.dart) | Orquesta Cloudflare, login Pterodactyl, CSRF, reCAPTCHA, 2FA, guardado y logout. |
| Outcomes | [`lib/src/features/auth/models/auth_models.dart`](../lib/src/features/auth/models/auth_models.dart) | Contrato entre servicio y UI: exito, 2FA, reCAPTCHA, Cloudflare. |
| Cloudflare service | [`lib/src/features/auth/services/cloudflare_access_service.dart`](../lib/src/features/auth/services/cloudflare_access_service.dart) | Verifica estado Access e importa/limpia cookies de WebView. |
| Cloudflare detector | [`lib/src/core/http/cloudflare_detector.dart`](../lib/src/core/http/cloudflare_detector.dart) | Detecta challenge/login requerido/prohibido desde respuestas HTTP. |
| reCAPTCHA UI | [`lib/src/features/auth/presentation/recaptcha_challenge_screen.dart`](../lib/src/features/auth/presentation/recaptcha_challenge_screen.dart) | WebView que inyecta JS para resolver reCAPTCHA y devolver token. |
| Cloudflare UI | [`lib/src/features/auth/presentation/cloudflare_access_screen.dart`](../lib/src/features/auth/presentation/cloudflare_access_screen.dart) | WebView para completar login Cloudflare Access. |
| Cookies seguras | [`lib/src/core/http/secure_cookie_store.dart`](../lib/src/core/http/secure_cookie_store.dart) | Persiste cookies por `profileId`, filtra expiradas y genera header `Cookie`. |
| Vault seguro | [`lib/src/features/credentials/credential_manager.dart`](../lib/src/features/credentials/credential_manager.dart) | Guarda paneles/cuentas y seleccion de cuenta activa. |

## Flujo de login

1. `LoginScreen` llama a `authSessionServiceProvider.login`.
2. `AuthSessionService.login` normaliza la URL con `normalizePanelUrl`.
3. Crea un `PanelHttpClient` con `profileId` temporal o entregado.
4. `CloudflareAccessService.ensureAccessSession` prueba `GET /api/client/account`.
5. Si Cloudflare requiere login, devuelve `LoginNeedsCloudflareAccess`.
6. Si Cloudflare permite continuar, descarga `GET /auth/login`.
7. Extrae CSRF desde meta/input y config reCAPTCHA desde `window.SiteConfiguration`.
8. Si reCAPTCHA esta activo y falta token, devuelve `LoginNeedsRecaptcha`.
9. Envia `POST /auth/login` como form urlencoded con usuario/password, CSRF y token reCAPTCHA si existe.
10. Si el panel pide 2FA, devuelve `LoginNeedsTwoFactor`.
11. Si el login termina, llama a `/api/client/account`, guarda la cuenta en el vault y devuelve `LoginSucceeded`.

## 2FA

| Paso | Detalle |
| --- | --- |
| Deteccion | El response de `/auth/login` trae `data.complete == false`. |
| Estado | Se guarda `LoginNeedsTwoFactor` en `LoginScreen`. |
| Submit | `completeTwoFactor` envia `POST /auth/login/checkpoint`. |
| Campos | `confirmation_token`, CSRF, `authentication_code` o `recovery_token`. |
| Finalizacion | Si el checkpoint pasa, se llama a `_finishAuthenticatedLogin`. |

## reCAPTCHA

| Pieza | Detalle |
| --- | --- |
| Deteccion | `extractPterodactylRecaptchaConfig` parsea `window.SiteConfiguration.recaptcha`. |
| UI | `RecaptchaChallengeScreen` abre el panel en WebView. |
| JS bridge | Inyecta handlers `pteroRecaptchaToken` y `pteroRecaptchaError`. |
| Resultado | Si obtiene token, `LoginScreen` reintenta login con `g-recaptcha-response`. |
| Error/cancelacion | Vuelve al login y muestra error local. |

## Cloudflare Access

| Pieza | Detalle |
| --- | --- |
| Deteccion previa | `ensureAccessSession` consulta `/api/client/account` como texto. |
| Login requerido | Devuelve `LoginNeedsCloudflareAccess`; `LoginScreen` abre `CloudflareAccessScreen`. |
| Importacion | Al volver, `AuthSessionService.importCloudflareCookies` llama a `CookieManager.getCookies` y las guarda en `SecureCookieStore`. |
| Acceso prohibido | Lanza `CloudflareAccessException` con `accessForbidden`. |
| Limpieza | `clearAccessSession` borra cookies del WebView y del perfil seguro. |

## Secure storage

| Dato | Llave | Codigo |
| --- | --- | --- |
| Vault de paneles/cuentas | `credential_manager.v1` | [`CredentialManager`](../lib/src/features/credentials/credential_manager.dart) |
| Cookies por perfil | `cookies.v1.<base64url(profileId)>` | [`SecureCookieStore`](../lib/src/core/http/secure_cookie_store.dart) |

El vault guarda perfiles, no passwords. Las sesiones reales viven en cookies persistidas por perfil.

## Logout y olvido de cuenta

| Accion | Metodo | Efecto |
| --- | --- | --- |
| Logout activo | `AuthSessionService.logout` | Intenta `POST /auth/logout`, limpia Cloudflare/cookies y elimina la cuenta del vault. |
| Limpiar sesion | `clearAccountSession` | Limpia cookies/WebView para una cuenta y panel concretos. |
| Olvidar cuenta | `forgetAccount` | Limpia sesion y elimina perfil local del vault. |
| Eliminar desde UI | `AccountManagerScreenState._deleteAccount` | Confirma, elimina vault y limpia sesion usando `AuthSessionService`. |

## Puntos delicados

- `profileId` efectivo durante login puede cambiar tras obtener `ClientAccount`; si cambia, `_copyCookies` migra cookies al id definitivo.
- `PanelHttpClient` agrega `X-XSRF-TOKEN` en requests mutantes si existe cookie `XSRF-TOKEN`.
- `PanelHttpClient` redacciona datos sensibles en logs de debug, pero los cuerpos siguen viajando por HTTP real; no registrar passwords manualmente.
- Cloudflare Access y reCAPTCHA dependen de WebView, por eso no son flujos puramente HTTP.

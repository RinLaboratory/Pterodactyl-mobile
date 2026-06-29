import 'dart:convert';

import 'package:pterodactyl_mobile/src/core/config/panel_url.dart';
import 'package:pterodactyl_mobile/src/core/errors/app_exception.dart';
import 'package:pterodactyl_mobile/src/core/http/panel_http_client.dart';
import 'package:pterodactyl_mobile/src/core/http/secure_cookie_store.dart';
import 'package:pterodactyl_mobile/src/features/credentials/credential_manager.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/account_profile.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/active_account.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/panel_profile.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/api/client_api.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/client_account.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/json_types.dart';

import '../models/auth_models.dart';
import 'cloudflare_access_service.dart';

class AuthSessionService {
  const AuthSessionService({
    required this._credentialManager,
    required this._cookieStore,
    required this._cloudflareAccess,
  });

  final CredentialManager _credentialManager;
  final SecureCookieStore _cookieStore;
  final CloudflareAccessService _cloudflareAccess;

  Future<LoginOutcome> login({
    required String baseUrl,
    required String username,
    required String password,
    String? recaptcha,
    String? profileId,
  }) async {
    final baseUri = normalizePanelUrl(baseUrl);
    final effectiveProfileId = profileId?.trim().isNotEmpty == true
        ? profileId!.trim()
        : panelIdForBaseUrl(baseUri.toString());
    final client = _clientFor(profileId: effectiveProfileId, baseUri: baseUri);

    try {
      final accessState = await _cloudflareAccess.ensureAccessSession(client);
      if (accessState == CloudflareAccessState.accessLoginRequired) {
        return LoginNeedsCloudflareAccess(
          baseUri: baseUri,
          profileId: effectiveProfileId,
        );
      }
      if (accessState == CloudflareAccessState.accessForbidden) {
        throw const CloudflareAccessException(
          'Cloudflare Access rechazo esta cuenta.',
          state: CloudflareAccessState.accessForbidden,
        );
      }

      final loginPage = await _fetchLoginPage(client);
      final recaptchaRequired =
          loginPage.recaptcha.enabled && recaptcha?.isNotEmpty != true;
      if (recaptchaRequired) {
        final siteKey = loginPage.recaptcha.siteKey;
        if (siteKey.isEmpty) {
          throw const AppException(
            'El panel tiene reCAPTCHA activo, pero no entrega una site key valida.',
            layer: FailureLayer.validation,
          );
        }

        return LoginNeedsRecaptcha(
          baseUri: baseUri,
          profileId: effectiveProfileId,
          siteKey: siteKey,
        );
      }

      final csrfToken = loginPage.csrfToken;
      final result = await client.request<JsonMap>(
        method: 'POST',
        path: '/auth/login',
        headers: _formHeaders(csrfToken),
        body: _formBody(<String, Object?>{
          '_token': ?csrfToken,
          'user': username,
          'password': password,
          if (recaptcha?.isNotEmpty == true) 'g-recaptcha-response': recaptcha,
        }),
        parse: (data, _) => asJsonMap(data),
      );

      final data = asJsonMap(result['data']);
      if (data['complete'] == false) {
        return LoginNeedsTwoFactor(
          baseUri: baseUri,
          profileId: effectiveProfileId,
          confirmationToken: data['confirmation_token']?.toString() ?? '',
          csrfToken: csrfToken,
        );
      }

      return _finishAuthenticatedLogin(client, baseUri);
    } on CloudflareAccessException catch (error) {
      if (error.state != CloudflareAccessState.accessLoginRequired) rethrow;
      return LoginNeedsCloudflareAccess(
        baseUri: baseUri,
        profileId: effectiveProfileId,
      );
    }
  }

  Future<LoginOutcome> completeTwoFactor({
    required Uri baseUri,
    required String profileId,
    required String confirmationToken,
    String? csrfToken,
    String? authenticationCode,
    String? recoveryToken,
  }) async {
    final client = _clientFor(profileId: profileId, baseUri: baseUri);
    final effectiveCsrfToken =
        csrfToken ?? (await _fetchLoginPage(client)).csrfToken;
    await client.request<JsonMap>(
      method: 'POST',
      path: '/auth/login/checkpoint',
      headers: _formHeaders(effectiveCsrfToken),
      body: _formBody(<String, Object?>{
        '_token': ?effectiveCsrfToken,
        'confirmation_token': confirmationToken,
        if (authenticationCode?.isNotEmpty == true)
          'authentication_code': authenticationCode,
        if (recoveryToken?.isNotEmpty == true) 'recovery_token': recoveryToken,
      }),
      parse: (data, _) => asJsonMap(data),
    );

    return _finishAuthenticatedLogin(client, baseUri);
  }

  Future<ClientAccount> getAccount(ActiveAccount active) {
    return ClientApi(
      _clientFor(profileId: active.profileId, baseUri: active.baseUri),
    ).getAccount();
  }

  Future<bool> isAuthenticated(ActiveAccount active) async {
    try {
      await getAccount(active);
      return true;
    } on PterodactylApiException catch (error) {
      return error.statusCode != 401 && error.statusCode != 419;
    }
  }

  Future<void> logout(ActiveAccount active) async {
    final client = _clientFor(
      profileId: active.profileId,
      baseUri: active.baseUri,
    );
    try {
      await client.request<void>(
        method: 'POST',
        path: '/auth/logout',
        responseKind: HttpResponseKind.empty,
        parse: (_, _) {},
      );
    } on AppException {
      // Local logout should still clear secrets if the remote session is gone.
    }

    await _cloudflareAccess.clearAccessSession(
      profileId: active.profileId,
      baseUri: active.baseUri,
    );
    await _credentialManager.removeAccount(active.account.id);
  }

  Future<void> clearAccountSession({
    required AccountProfile account,
    required PanelProfile panel,
  }) async {
    await _cloudflareAccess.clearAccessSession(
      profileId: account.id,
      baseUri: Uri.parse(panel.baseUrl),
    );
  }

  Future<void> forgetAccount({
    required AccountProfile account,
    required PanelProfile panel,
  }) async {
    await clearAccountSession(account: account, panel: panel);
    await _credentialManager.removeAccount(account.id);
  }

  Future<void> importCloudflareCookies({
    required String profileId,
    required Uri baseUri,
  }) {
    return _cloudflareAccess.importWebViewCookies(
      profileId: profileId,
      baseUri: baseUri,
    );
  }

  Future<LoginSucceeded> _finishAuthenticatedLogin(
    PanelHttpClient client,
    Uri baseUri,
  ) async {
    final account = await ClientApi(client).getAccount();
    final active = await _credentialManager.saveAuthenticatedAccount(
      baseUri: baseUri,
      account: account,
    );

    if (active.profileId != client.profileId) {
      await _copyCookies(
        fromProfileId: client.profileId,
        toProfileId: active.profileId,
      );
    }

    return LoginSucceeded(active);
  }

  Future<void> _copyCookies({
    required String fromProfileId,
    required String toProfileId,
  }) async {
    if (fromProfileId == toProfileId) return;
    await _cookieStore.copyProfile(
      fromProfileId: fromProfileId,
      toProfileId: toProfileId,
      clearSource: true,
    );
  }

  PanelHttpClient _clientFor({
    required String profileId,
    required Uri baseUri,
  }) {
    return PanelHttpClient(
      profileId: profileId,
      baseUri: baseUri,
      cookieStore: _cookieStore,
    );
  }

  Future<_PterodactylLoginPage> _fetchLoginPage(PanelHttpClient client) async {
    final html = await client.request<String>(
      method: 'GET',
      path: '/auth/login',
      responseKind: HttpResponseKind.text,
      csrf: false,
      parse: (data, _) => data?.toString() ?? '',
    );

    return _PterodactylLoginPage(
      csrfToken: extractPterodactylCsrfToken(html),
      recaptcha: extractPterodactylRecaptchaConfig(html),
    );
  }

  Map<String, String> _formHeaders(String? csrfToken) {
    return <String, String>{
      'Content-Type': 'application/x-www-form-urlencoded',
      'X-CSRF-TOKEN': ?csrfToken,
    };
  }

  String _formBody(Map<String, Object?> fields) {
    final values = <String, String>{};
    for (final entry in fields.entries) {
      final value = entry.value;
      if (value != null) values[entry.key] = value.toString();
    }

    return Uri(queryParameters: values).query;
  }
}

class _PterodactylLoginPage {
  const _PterodactylLoginPage({
    required this.csrfToken,
    required this.recaptcha,
  });

  final String? csrfToken;
  final RecaptchaConfig recaptcha;
}

String? extractPterodactylCsrfToken(String html) {
  final tagPattern = RegExp(r'<(?:meta|input)\s+[^>]*>', caseSensitive: false);
  for (final match in tagPattern.allMatches(html)) {
    final tag = match.group(0) ?? '';
    final attributes = _htmlAttributes(tag);
    final name = attributes['name']?.toLowerCase();
    if (name == 'csrf-token') return attributes['content'];
    if (name == '_token') return attributes['value'];
  }

  return null;
}

RecaptchaConfig extractPterodactylRecaptchaConfig(String html) {
  final rawConfig = _extractWindowSiteConfigurationJson(html);
  if (rawConfig == null) {
    return const RecaptchaConfig(enabled: false, siteKey: '');
  }

  try {
    final siteConfiguration = asJsonMap(jsonDecode(rawConfig));
    final recaptcha = asJsonMap(siteConfiguration['recaptcha']);
    return RecaptchaConfig(
      enabled: boolValue(recaptcha['enabled']),
      siteKey: recaptcha['siteKey']?.toString() ?? '',
    );
  } on FormatException {
    return const RecaptchaConfig(enabled: false, siteKey: '');
  }
}

String? _extractWindowSiteConfigurationJson(String html) {
  final assignment = html.indexOf('window.SiteConfiguration');
  if (assignment == -1) return null;

  final equals = html.indexOf('=', assignment);
  if (equals == -1) return null;

  final start = html.indexOf('{', equals);
  if (start == -1) return null;

  var depth = 0;
  var inString = false;
  var escaped = false;
  var quote = '';

  for (var index = start; index < html.length; index++) {
    final character = html[index];

    if (inString) {
      if (escaped) {
        escaped = false;
      } else if (character == '\\') {
        escaped = true;
      } else if (character == quote) {
        inString = false;
      }
      continue;
    }

    if (character == '"' || character == "'") {
      inString = true;
      quote = character;
      continue;
    }

    if (character == '{') {
      depth++;
    } else if (character == '}') {
      depth--;
      if (depth == 0) return html.substring(start, index + 1);
    }
  }

  return null;
}

Map<String, String> _htmlAttributes(String tag) {
  final attributes = <String, String>{};
  final attributePattern = RegExp(
    r'''([a-zA-Z_:][-a-zA-Z0-9_:.]*)\s*=\s*(?:"([^"]*)"|'([^']*)')''',
  );
  for (final match in attributePattern.allMatches(tag)) {
    final key = match.group(1)?.toLowerCase();
    final value = match.group(2) ?? match.group(3);
    if (key != null && value != null) {
      attributes[key] = _decodeHtmlAttribute(value);
    }
  }

  return attributes;
}

String _decodeHtmlAttribute(String value) {
  return value
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&#x27;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&');
}

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:pterodactyl_mobile/src/core/errors/app_exception.dart';
import 'package:pterodactyl_mobile/src/core/http/cloudflare_detector.dart';
import 'package:pterodactyl_mobile/src/core/http/panel_http_client.dart';
import 'package:pterodactyl_mobile/src/core/http/secure_cookie_store.dart';

class CloudflareAccessService {
  const CloudflareAccessService({
    required SecureCookieStore cookieStore,
    CloudflareDetector detector = const CloudflareDetector(),
  })  : _cookieStore = cookieStore,
        _detector = detector;

  final SecureCookieStore _cookieStore;
  final CloudflareDetector _detector;

  Future<CloudflareAccessState> ensureAccessSession(
    PanelHttpClient client,
  ) async {
    final response = await client.rawRequest(
      method: 'GET',
      path: '/api/client/account',
      responseKind: HttpResponseKind.text,
      csrf: false,
    );

    if (_detector.isForbidden(response)) {
      return CloudflareAccessState.accessForbidden;
    }
    if (_detector.isLoginRequired(response)) {
      return CloudflareAccessState.accessLoginRequired;
    }

    return CloudflareAccessState.accessAuthenticated;
  }

  Future<void> importWebViewCookies({
    required String profileId,
    required Uri baseUri,
  }) async {
    final manager = CookieManager.instance();
    final cookies = await manager.getCookies(url: WebUri.uri(baseUri));
    await _cookieStore.saveFromWebView(
      profileId: profileId,
      uri: baseUri,
      cookies: cookies,
    );
  }

  Future<void> clearAccessSession({
    required String profileId,
    required Uri baseUri,
  }) async {
    await CookieManager.instance().deleteCookies(url: WebUri.uri(baseUri));
    await _cookieStore.clearProfile(profileId);
  }
}

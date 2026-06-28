import 'package:dio/dio.dart';

class CloudflareDetector {
  const CloudflareDetector();

  bool isLoginRequired(Response<dynamic> response) {
    final status = response.statusCode ?? 0;
    final location = _header(response, 'location');
    final body = response.data?.toString().toLowerCase() ?? '';

    if (_hasAccessMarker(location) || _hasAccessMarker(body)) {
      return true;
    }

    if ((status == 401 || status == 403) && _hasAccessHeader(response)) {
      return true;
    }

    return false;
  }

  bool isForbidden(Response<dynamic> response) {
    final status = response.statusCode ?? 0;
    final body = response.data?.toString().toLowerCase() ?? '';

    if (status != 403) {
      return false;
    }

    return _hasAccessHeader(response) || _hasAccessMarker(body);
  }

  String _header(Response<dynamic> response, String name) {
    return response.headers.value(name)?.toLowerCase() ?? '';
  }

  bool _hasAccessHeader(Response<dynamic> response) {
    return _header(
          response,
          'www-authenticate',
        ).contains('cloudflare-access') ||
        _header(response, 'cf-access-domain').isNotEmpty ||
        _header(response, 'cf-access-auth-domain').isNotEmpty ||
        _header(response, 'cf-access-team-name').isNotEmpty ||
        _header(response, 'cf-access-login-page').isNotEmpty;
  }

  bool _hasAccessMarker(String value) {
    final lower = value.toLowerCase();
    return lower.contains('cloudflare access') ||
        lower.contains('cloudflare zero trust') ||
        lower.contains('cloudflareaccess.com') ||
        lower.contains('/cdn-cgi/access/') ||
        lower.contains('cf_authorization');
  }
}

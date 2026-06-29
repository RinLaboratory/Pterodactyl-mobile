import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pterodactyl_mobile/src/core/http/cloudflare_detector.dart';

void main() {
  group('CloudflareDetector', () {
    const detector = CloudflareDetector();

    test('detects Access redirect locations', () {
      final response = _response(
        statusCode: 302,
        headers: <String, List<String>>{
          'location': <String>[
            'https://team.cloudflareaccess.com/cdn-cgi/access/login/panel.test?kid=token',
          ],
        },
      );

      expect(detector.isLoginRequired(response), isTrue);
    });

    test('detects Access 401 API challenge headers', () {
      final response = _response(
        statusCode: 401,
        headers: <String, List<String>>{
          'www-authenticate': <String>[
            'Cloudflare-Access resource_metadata="https://panel.test/.well-known/cloudflare-access-protected-resource/api/client/account"',
          ],
        },
        data: <String, Object?>{'error': 'login required'},
      );

      expect(detector.isLoginRequired(response), isTrue);
    });

    test('detects Access HTML responses even with 200 status', () {
      final response = _response(
        statusCode: 200,
        headers: <String, List<String>>{
          'content-type': <String>['text/html; charset=utf-8'],
        },
        data:
            '<a href="/cdn-cgi/access/login/panel.test?kid=token">Sign in</a>',
      );

      expect(detector.isLoginRequired(response), isTrue);
    });

    test('does not treat Pterodactyl 401 JSON as Access', () {
      final response = _response(
        statusCode: 401,
        headers: <String, List<String>>{
          'content-type': <String>['application/json'],
        },
        data: <String, Object?>{
          'errors': <Object?>[
            <String, Object?>{
              'code': 'Unauthenticated',
              'detail': 'Unauthenticated.',
            },
          ],
        },
      );

      expect(detector.isLoginRequired(response), isFalse);
    });

    test('keeps Access headers authoritative on 401 JSON responses', () {
      final response = _response(
        statusCode: 401,
        headers: <String, List<String>>{
          'content-type': <String>['application/json'],
          'www-authenticate': <String>[
            'Cloudflare-Access resource_metadata="https://panel.test/api/client"',
          ],
        },
        data: <String, Object?>{
          'errors': <Object?>[
            <String, Object?>{
              'code': 'AuthenticationException',
              'detail': 'Unauthenticated.',
            },
          ],
        },
      );

      expect(detector.isLoginRequired(response), isTrue);
    });
  });
}

Response<dynamic> _response({
  required int statusCode,
  Map<String, List<String>> headers = const <String, List<String>>{},
  Object? data,
}) {
  return Response<dynamic>(
    requestOptions: RequestOptions(path: '/api/client/account'),
    statusCode: statusCode,
    headers: Headers.fromMap(headers),
    data: data,
  );
}

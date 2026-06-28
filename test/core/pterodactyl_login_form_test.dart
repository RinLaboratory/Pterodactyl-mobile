import 'package:flutter_test/flutter_test.dart';
import 'package:pterodactyl_mobile/src/features/auth/services/auth_session_service.dart';

void main() {
  group('extractPterodactylCsrfToken', () {
    test('reads csrf token from meta tag', () {
      final html = '''
        <html>
          <head>
            <meta name="csrf-token" content="abc123">
          </head>
        </html>
      ''';

      expect(extractPterodactylCsrfToken(html), 'abc123');
    });

    test('reads csrf token from hidden input', () {
      final html = '''
        <form>
          <input value='input-token' type="hidden" name="_token">
        </form>
      ''';

      expect(extractPterodactylCsrfToken(html), 'input-token');
    });

    test('decodes escaped csrf token attributes', () {
      final html = '<meta name="csrf-token" content="a&amp;b&#039;c">';

      expect(extractPterodactylCsrfToken(html), "a&b'c");
    });
  });

  group('extractPterodactylRecaptchaConfig', () {
    test('reads recaptcha config from site configuration script', () {
      final html = '''
        <script>
          window.SiteConfiguration = {
            "name": "PTERODACTYL PANEL",
            "recaptcha": {
              "enabled": true,
              "siteKey": "6LcJctest_123123123"
            }
          };
        </script>
      ''';

      final config = extractPterodactylRecaptchaConfig(html);

      expect(config.enabled, isTrue);
      expect(config.siteKey, '6LcJctest_123123123');
    });

    test('defaults to disabled when site configuration is missing', () {
      final config = extractPterodactylRecaptchaConfig('<html></html>');

      expect(config.enabled, isFalse);
      expect(config.siteKey, isEmpty);
    });
  });
}

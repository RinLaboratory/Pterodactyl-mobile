import 'package:flutter_test/flutter_test.dart';
import 'package:pterodactyl_mobile/src/core/config/panel_url.dart';

void main() {
  group('normalizePanelUrl', () {
    test('adds https and strips path/query/fragment', () {
      final uri = normalizePanelUrl('panel.example.com/auth/login?x=1#top');

      expect(uri.toString(), 'https://panel.example.com');
    });

    test('allows localhost over http', () {
      final uri = normalizePanelUrl('http://localhost:8080/admin');

      expect(uri.toString(), 'http://localhost:8080');
    });

    test('rejects remote http panels', () {
      expect(
        () => normalizePanelUrl('http://panel.example.com'),
        throwsA(isA<PanelUrlException>()),
      );
    });
  });
}

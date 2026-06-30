import 'package:flutter_test/flutter_test.dart';
import 'package:pterodactyl_mobile/src/core/http/secure_cookie_store.dart';
import 'package:pterodactyl_mobile/src/core/storage/secure_json_store.dart';

void main() {
  test(
    'upsert replaces Cloudflare token cookie for the same profile',
    () async {
      final store = _MemorySecureJsonStore();
      final cookieStore = SecureCookieStore(store);
      final uri = Uri.parse('https://panel.example.com');

      await cookieStore.upsert(
        profileId: 'account-1',
        cookies: const <StoredCookie>[
          StoredCookie(
            name: 'CF_Authorization',
            value: 'old-token',
            domain: 'panel.example.com',
            path: '/',
            secure: true,
            httpOnly: true,
          ),
          StoredCookie(
            name: 'pterodactyl_session',
            value: 'panel-session',
            domain: 'panel.example.com',
            path: '/',
            secure: true,
            httpOnly: true,
          ),
        ],
      );

      await cookieStore.upsert(
        profileId: 'account-1',
        cookies: const <StoredCookie>[
          StoredCookie(
            name: 'CF_Authorization',
            value: 'new-token',
            domain: 'panel.example.com',
            path: '/',
            secure: true,
            httpOnly: true,
          ),
        ],
      );

      final cookies = await cookieStore.loadForRequest(
        profileId: 'account-1',
        uri: uri,
      );
      final header = await cookieStore.headerFor(
        profileId: 'account-1',
        uri: uri,
      );

      expect(
        cookies.where((cookie) => cookie.name == 'CF_Authorization'),
        hasLength(1),
      );
      expect(header, contains('CF_Authorization=new-token'));
      expect(header, isNot(contains('CF_Authorization=old-token')));
      expect(header, contains('pterodactyl_session=panel-session'));
    },
  );
}

class _MemorySecureJsonStore implements SecureJsonStore {
  final Map<String, Object?> _values = <String, Object?>{};

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }

  @override
  Future<Map<String, Object?>> readMap(String key) async {
    final value = _values[key];
    if (value is Map) return Map<String, Object?>.from(value);
    return <String, Object?>{};
  }

  @override
  Future<List<Object?>> readList(String key) async {
    final value = _values[key];
    if (value is List) return List<Object?>.from(value);
    return <Object?>[];
  }

  @override
  Future<void> writeJson(String key, Object? value) async {
    _values[key] = value;
  }
}

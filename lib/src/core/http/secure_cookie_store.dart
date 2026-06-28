import 'dart:convert';
import 'dart:io';

import 'package:flutter_inappwebview/flutter_inappwebview.dart' as webview;

import '../storage/secure_json_store.dart';

class StoredCookie {
  const StoredCookie({
    required this.name,
    required this.value,
    required this.domain,
    required this.path,
    required this.secure,
    required this.httpOnly,
    this.expiresAt,
  });

  final String name;
  final String value;
  final String domain;
  final String path;
  final bool secure;
  final bool httpOnly;
  final DateTime? expiresAt;

  factory StoredCookie.fromSetCookie(Uri origin, String rawHeader) {
    final cookie = Cookie.fromSetCookieValue(rawHeader);
    return StoredCookie(
      name: cookie.name,
      value: cookie.value,
      domain: _normalizedDomain(cookie.domain ?? origin.host),
      path: cookie.path?.isNotEmpty == true ? cookie.path! : '/',
      secure: cookie.secure,
      httpOnly: cookie.httpOnly,
      expiresAt: _expiresAt(cookie),
    );
  }

  factory StoredCookie.fromWebViewCookie(Uri origin, webview.Cookie cookie) {
    final expiresDate = cookie.expiresDate;
    return StoredCookie(
      name: cookie.name,
      value: cookie.value?.toString() ?? '',
      domain: _normalizedDomain(cookie.domain ?? origin.host),
      path: cookie.path?.isNotEmpty == true ? cookie.path! : '/',
      secure: cookie.isSecure ?? origin.scheme == 'https',
      httpOnly: cookie.isHttpOnly ?? false,
      expiresAt: expiresDate == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(expiresDate),
    );
  }

  factory StoredCookie.fromJson(Map<String, Object?> json) {
    final path = json['path']?.toString();
    return StoredCookie(
      name: json['name']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      domain: _normalizedDomain(json['domain']?.toString() ?? ''),
      path: path?.isNotEmpty == true ? path! : '/',
      secure: json['secure'] == true,
      httpOnly: json['httpOnly'] == true,
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.tryParse(json['expiresAt'].toString()),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'name': name,
        'value': value,
        'domain': domain,
        'path': path,
        'secure': secure,
        'httpOnly': httpOnly,
        'expiresAt': expiresAt?.toIso8601String(),
      };

  bool get isExpired {
    final expires = expiresAt;
    return expires != null && !expires.isAfter(DateTime.now().toUtc());
  }

  bool matches(Uri uri) {
    if (isExpired) return false;
    if (secure && uri.scheme != 'https') return false;

    final host = uri.host.toLowerCase();
    final domainMatch = host == domain || host.endsWith('.$domain');
    if (!domainMatch) return false;

    final requestPath = uri.path.isEmpty ? '/' : uri.path;
    return requestPath.startsWith(path);
  }

  bool sameIdentity(StoredCookie other) {
    return name == other.name && domain == other.domain && path == other.path;
  }

  static DateTime? _expiresAt(Cookie cookie) {
    final expires = cookie.expires;
    if (expires != null) return expires.toUtc();

    final maxAge = cookie.maxAge;
    if (maxAge != null) {
      return DateTime.now().toUtc().add(Duration(seconds: maxAge));
    }

    return null;
  }

  static String _normalizedDomain(String domain) {
    final lower = domain.toLowerCase().trim();
    return lower.startsWith('.') ? lower.substring(1) : lower;
  }
}

class SecureCookieStore {
  const SecureCookieStore(this._store);

  final SecureJsonStore _store;

  Future<String?> valueFor({
    required String profileId,
    required Uri uri,
    required String name,
  }) async {
    final cookies = await loadForRequest(profileId: profileId, uri: uri);
    for (final cookie in cookies) {
      if (cookie.name == name) return cookie.value;
    }
    return null;
  }

  Future<String?> headerFor({
    required String profileId,
    required Uri uri,
  }) async {
    final cookies = await loadForRequest(profileId: profileId, uri: uri);
    if (cookies.isEmpty) return null;

    return cookies
        .map((cookie) => '${cookie.name}=${cookie.value}')
        .join('; ');
  }

  Future<List<StoredCookie>> loadForRequest({
    required String profileId,
    required Uri uri,
  }) async {
    final all = await _read(profileId);
    final alive = all.where((cookie) => !cookie.isExpired).toList();
    if (alive.length != all.length) {
      await _write(profileId, alive);
    }
    return alive.where((cookie) => cookie.matches(uri)).toList();
  }

  Future<void> saveFromSetCookieHeaders({
    required String profileId,
    required Uri uri,
    required Iterable<String> headers,
  }) async {
    final parsed = <StoredCookie>[];
    for (final header in headers) {
      try {
        parsed.add(StoredCookie.fromSetCookie(uri, header));
      } on FormatException {
        continue;
      }
    }
    await upsert(profileId: profileId, cookies: parsed);
  }

  Future<void> saveFromWebView({
    required String profileId,
    required Uri uri,
    required Iterable<webview.Cookie> cookies,
  }) {
    return upsert(
      profileId: profileId,
      cookies: cookies.map((cookie) => StoredCookie.fromWebViewCookie(uri, cookie)),
    );
  }

  Future<void> upsert({
    required String profileId,
    required Iterable<StoredCookie> cookies,
  }) async {
    final current = await _read(profileId);
    final updated = <StoredCookie>[
      for (final cookie in current)
        if (!cookie.isExpired) cookie,
    ];

    for (final cookie in cookies) {
      updated.removeWhere((existing) => existing.sameIdentity(cookie));
      if (!cookie.isExpired && cookie.value.isNotEmpty) {
        updated.add(cookie);
      }
    }

    await _write(profileId, updated);
  }

  Future<void> copyProfile({
    required String fromProfileId,
    required String toProfileId,
    bool clearSource = false,
  }) async {
    final cookies = await _read(fromProfileId);
    await upsert(profileId: toProfileId, cookies: cookies);
    if (clearSource) await clearProfile(fromProfileId);
  }

  Future<void> clearProfile(String profileId) {
    return _store.delete(_key(profileId));
  }

  Future<List<StoredCookie>> _read(String profileId) async {
    final list = await _store.readList(_key(profileId));
    return list
        .whereType<Map>()
        .map((item) => Map<String, Object?>.from(item))
        .map(StoredCookie.fromJson)
        .where((cookie) => cookie.name.isNotEmpty && cookie.domain.isNotEmpty)
        .toList();
  }

  Future<void> _write(String profileId, List<StoredCookie> cookies) {
    return _store.writeJson(
      _key(profileId),
      cookies.map((cookie) => cookie.toJson()).toList(),
    );
  }

  String _key(String profileId) {
    final encoded = base64Url.encode(utf8.encode(profileId));
    return 'cookies.v1.$encoded';
  }
}

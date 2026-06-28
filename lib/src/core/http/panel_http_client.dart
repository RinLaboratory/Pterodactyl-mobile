import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../pterodactyl/models/json_types.dart';
import '../errors/app_exception.dart';
import 'cloudflare_detector.dart';
import 'secure_cookie_store.dart';

enum HttpResponseKind { json, text, empty }

class PanelHttpClient {
  PanelHttpClient({
    required this.profileId,
    required this.baseUri,
    required SecureCookieStore cookieStore,
    Dio? dio,
    CloudflareDetector cloudflareDetector = const CloudflareDetector(),
  }) : _cookieStore = cookieStore,
       _dio = dio ?? Dio(),
       _cloudflareDetector = cloudflareDetector;

  final String profileId;
  final Uri baseUri;
  final SecureCookieStore _cookieStore;
  final Dio _dio;
  final CloudflareDetector _cloudflareDetector;
  static final RegExp _logKeyNormalizer = RegExp(r'[^a-z0-9]+');
  static const List<String> _sensitiveLogKeyFragments = <String>[
    'authorization',
    'cookie',
    'csrf',
    'password',
    'recaptcha',
    'secret',
    'token',
    'xsrf',
  ];

  Future<void> bootstrapCsrfSession() async {
    await request<void>(
      method: 'GET',
      path: '/sanctum/csrf-cookie',
      responseKind: HttpResponseKind.empty,
      parse: (_, __) {},
    );
  }

  Future<T> request<T>({
    required String method,
    required String path,
    required T Function(Object? data, Response<dynamic> response) parse,
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
    HttpResponseKind responseKind = HttpResponseKind.json,
    bool stateful = true,
    bool csrf = true,
  }) async {
    final response = await rawRequest(
      method: method,
      path: path,
      query: query,
      body: body,
      headers: headers,
      responseKind: responseKind,
      stateful: stateful,
      csrf: csrf,
    );

    _throwForLayeredFailure(response);
    return parse(response.data, response);
  }

  Future<Response<dynamic>> rawRequest({
    required String method,
    required String path,
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
    HttpResponseKind responseKind = HttpResponseKind.json,
    bool stateful = true,
    bool csrf = true,
  }) async {
    final uri = _withQuery(baseUri.resolve(path), query);
    final effectiveHeaders = <String, String>{
      'Accept': 'application/json',
      'X-Requested-With': 'XMLHttpRequest',
      if (body != null && responseKind != HttpResponseKind.text)
        'Content-Type': 'application/json',
      ...?headers,
    };

    if (stateful) {
      final cookieHeader = await _cookieStore.headerFor(
        profileId: profileId,
        uri: uri,
      );
      if (cookieHeader != null && !effectiveHeaders.containsKey('Cookie')) {
        effectiveHeaders['Cookie'] = cookieHeader;
      }

      if (csrf && _isMutating(method)) {
        final token = await _cookieStore.valueFor(
          profileId: profileId,
          uri: uri,
          name: 'XSRF-TOKEN',
        );
        if (token != null && token.isNotEmpty) {
          effectiveHeaders['X-XSRF-TOKEN'] = Uri.decodeComponent(token);
        }
      }
    }

    final stopwatch = Stopwatch()..start();
    _logDevRequest(method: method, uri: uri, body: body);

    try {
      final response = await _dio.requestUri<dynamic>(
        uri,
        data: body,
        options: Options(
          method: method,
          headers: effectiveHeaders,
          followRedirects: false,
          responseType: _dioResponseType(responseKind),
          validateStatus: (_) => true,
        ),
      );
      stopwatch.stop();
      _logDevResponse(
        method: method,
        uri: uri,
        response: response,
        elapsed: stopwatch.elapsed,
      );

      final setCookieHeaders = response.headers.map['set-cookie'];
      if (stateful && setCookieHeaders != null) {
        await _cookieStore.saveFromSetCookieHeaders(
          profileId: profileId,
          uri: uri,
          headers: setCookieHeaders,
        );
      }

      return response;
    } on DioException catch (error, stackTrace) {
      stopwatch.stop();
      _logDevFailure(
        method: method,
        uri: uri,
        elapsed: stopwatch.elapsed,
        error: error,
        stackTrace: stackTrace,
        response: error.response,
      );
      throw AppException(
        'No se pudo conectar con el panel.',
        layer: FailureLayer.network,
        cause: error,
      );
    } on TimeoutException catch (error, stackTrace) {
      stopwatch.stop();
      _logDevFailure(
        method: method,
        uri: uri,
        elapsed: stopwatch.elapsed,
        error: error,
        stackTrace: stackTrace,
      );
      throw AppException(
        'El panel no respondio a tiempo.',
        layer: FailureLayer.network,
        cause: error,
      );
    }
  }

  Future<void> clearCookies() => _cookieStore.clearProfile(profileId);

  void _logDevRequest({
    required String method,
    required Uri uri,
    Object? body,
  }) {
    assert(() {
      developer.log(
        [
          '--> ${method.toUpperCase()} $uri',
          'request body: ${_stringifyForLog(_redactForLog(body))}',
        ].join("\n"),
        name: 'PanelHttpClient',
      );
      return true;
    }());
  }

  void _logDevResponse({
    required String method,
    required Uri uri,
    required Response<dynamic> response,
    required Duration elapsed,
  }) {
    assert(() {
      developer.log(
        [
          'Panel HTTP response',
          '<-- ${response.statusCode ?? 'no-status'} '
              '${method.toUpperCase()} $uri (${elapsed.inMilliseconds}ms)',
          'response: ${_stringifyForLog(_redactForLog(response.data))}',
        ].join('\n'),
        name: 'PanelHttpClient',
      );
      return true;
    }());
  }

  void _logDevFailure({
    required String method,
    required Uri uri,
    required Duration elapsed,
    required Object error,
    required StackTrace stackTrace,
    Response<dynamic>? response,
  }) {
    assert(() {
      developer.log(
        [
          'Panel HTTP failure',
          '<-- ${response?.statusCode ?? 'network-error'} '
              '${method.toUpperCase()} $uri (${elapsed.inMilliseconds}ms)',
          if (response != null)
            'response: ${_stringifyForLog(_redactForLog(response.data))}',
        ].join('\n'),
        name: 'PanelHttpClient',
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }());
  }

  String _stringifyForLog(Object? value) {
    if (value == null) return '<empty>';
    if (value is String) return value.isEmpty ? '<empty>' : value;

    try {
      return const JsonEncoder.withIndent('  ').convert(value);
    } on Object {
      return value.toString();
    }
  }

  Object? _redactForLog(Object? value, [int depth = 0]) {
    if (depth > 8) return value.toString();

    if (value is Map) {
      return value.map<String, Object?>((key, item) {
        final keyText = key.toString();
        return MapEntry(
          keyText,
          _isSensitiveLogKey(keyText)
              ? '<redacted>'
              : _redactForLog(item, depth + 1),
        );
      });
    }

    if (value is Iterable) {
      return value
          .map((item) => _redactForLog(item, depth + 1))
          .toList(growable: false);
    }

    return value;
  }

  bool _isSensitiveLogKey(String key) {
    final normalized = key.toLowerCase().replaceAll(_logKeyNormalizer, '_');
    return _sensitiveLogKeyFragments.any(normalized.contains);
  }

  Uri _withQuery(Uri uri, Map<String, Object?>? query) {
    if (query == null || query.isEmpty) return uri;

    final parameters = <String, dynamic>{...uri.queryParametersAll};
    for (final entry in query.entries) {
      final value = entry.value;
      if (value == null) continue;

      parameters[entry.key] = switch (value) {
        Iterable<Object?> values =>
          values
              .where((item) => item != null)
              .map((item) => item.toString())
              .toList(growable: false),
        _ => value.toString(),
      };
    }

    return uri.replace(queryParameters: parameters);
  }

  void _throwForLayeredFailure(Response<dynamic> response) {
    if (_cloudflareDetector.isForbidden(response)) {
      throw CloudflareAccessException(
        'Cloudflare Access rechazo esta cuenta.',
        state: CloudflareAccessState.accessForbidden,
        statusCode: response.statusCode,
      );
    }

    if (_cloudflareDetector.isLoginRequired(response)) {
      throw CloudflareAccessException(
        'Cloudflare Access requiere autenticacion.',
        state: CloudflareAccessState.accessLoginRequired,
        statusCode: response.statusCode,
      );
    }

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 400) return;

    final body = asJsonMap(response.data);
    final errors = asJsonList(
      body['errors'],
    ).map(asJsonMap).map(PterodactylApiError.fromJson).toList();

    final message = errors.isEmpty
        ? 'El panel respondio con HTTP $statusCode.'
        : errors.first.detail;

    throw PterodactylApiException(
      message: message,
      errors: errors,
      statusCode: statusCode,
    );
  }

  bool _isMutating(String method) {
    final normalized = method.toUpperCase();
    return normalized == 'POST' ||
        normalized == 'PUT' ||
        normalized == 'PATCH' ||
        normalized == 'DELETE';
  }

  ResponseType _dioResponseType(HttpResponseKind kind) {
    return switch (kind) {
      HttpResponseKind.json => ResponseType.json,
      HttpResponseKind.text => ResponseType.plain,
      HttpResponseKind.empty => ResponseType.plain,
    };
  }
}

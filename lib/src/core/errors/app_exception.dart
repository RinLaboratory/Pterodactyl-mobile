enum FailureLayer {
  network,
  cloudflareAccess,
  pterodactyl,
  websocket,
  storage,
  validation,
}

class AppException implements Exception {
  const AppException(
    this.message, {
    required this.layer,
    this.statusCode,
    this.cause,
  });

  final String message;
  final FailureLayer layer;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => message;
}

class PterodactylApiError {
  const PterodactylApiError({
    required this.code,
    required this.detail,
    this.status,
    this.meta = const <String, Object?>{},
  });

  final String code;
  final String detail;
  final String? status;
  final Map<String, Object?> meta;

  factory PterodactylApiError.fromJson(Map<String, Object?> json) {
    return PterodactylApiError(
      code: json['code']?.toString() ?? 'Error',
      detail: json['detail']?.toString() ?? 'El panel rechazo la solicitud.',
      status: json['status']?.toString(),
      meta: json['meta'] is Map<String, Object?>
          ? json['meta']! as Map<String, Object?>
          : const <String, Object?>{},
    );
  }
}

class PterodactylApiException extends AppException {
  const PterodactylApiException({
    required String message,
    required this.errors,
    super.statusCode,
  }) : super(message, layer: FailureLayer.pterodactyl);

  final List<PterodactylApiError> errors;

  bool get isUnauthenticatedSession {
    if (statusCode != 401) return false;

    return errors.any((error) {
      final code = error.code.trim().toLowerCase();
      final detail = error.detail.trim().toLowerCase();
      return code == 'authenticationexception' ||
          code == 'unauthenticated' ||
          detail == 'unauthenticated' ||
          detail == 'unauthenticated.';
    });
  }
}

class CloudflareAccessException extends AppException {
  const CloudflareAccessException(
    super.message, {
    required this.state,
    super.statusCode,
  }) : super(layer: FailureLayer.cloudflareAccess);

  final CloudflareAccessState state;
}

enum CloudflareAccessState {
  unknown,
  accessAuthenticated,
  accessExpired,
  accessForbidden,
  accessLoginRequired,
}

import 'package:flutter_test/flutter_test.dart';
import 'package:pterodactyl_mobile/src/core/errors/app_exception.dart';

void main() {
  group('PterodactylApiException.isUnauthenticatedSession', () {
    test('detects AuthenticationException 401 responses', () {
      final error = _exception(
        code: 'AuthenticationException',
        detail: 'Unauthenticated.',
      );

      expect(error.isUnauthenticatedSession, isTrue);
    });

    test('detects Unauthenticated 401 responses', () {
      final error = _exception(
        code: 'Unauthenticated',
        detail: 'Unauthenticated',
      );

      expect(error.isUnauthenticatedSession, isTrue);
    });

    test('ignores non-401 responses and unrelated 401 errors', () {
      expect(_exception(statusCode: 403).isUnauthenticatedSession, isFalse);
      expect(_exception(statusCode: 500).isUnauthenticatedSession, isFalse);
      expect(
        _exception(
          code: 'ValidationException',
          detail: 'The password is invalid.',
        ).isUnauthenticatedSession,
        isFalse,
      );
    });
  });
}

PterodactylApiException _exception({
  int statusCode = 401,
  String code = 'AuthenticationException',
  String detail = 'Unauthenticated.',
}) {
  return PterodactylApiException(
    message: detail,
    statusCode: statusCode,
    errors: <PterodactylApiError>[
      PterodactylApiError(code: code, detail: detail),
    ],
  );
}

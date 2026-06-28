class PanelUrlException implements Exception {
  const PanelUrlException(this.message);

  final String message;

  @override
  String toString() => message;
}

Uri normalizePanelUrl(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    throw const PanelUrlException('Ingresa la URL del panel.');
  }

  final withScheme = trimmed.contains('://') ? trimmed : 'https://$trimmed';
  final uri = Uri.tryParse(withScheme);
  if (uri == null || uri.host.isEmpty) {
    throw const PanelUrlException('La URL del panel no es valida.');
  }

  final scheme = uri.scheme.toLowerCase();
  final isLocal = _isLocalHost(uri.host);
  if (scheme != 'https' && !(scheme == 'http' && isLocal)) {
    throw const PanelUrlException(
      'Usa HTTPS para paneles remotos. HTTP solo se permite en localhost.',
    );
  }

  return Uri(
    scheme: scheme,
    userInfo: uri.userInfo,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
  );
}

bool _isLocalHost(String host) {
  final normalized = host.toLowerCase();
  return normalized == 'localhost' ||
      normalized == '127.0.0.1' ||
      normalized == '::1' ||
      normalized.endsWith('.localhost');
}

String normalizeServerDirectory(String path) {
  final normalized = path.trim().replaceAll('\\', '/');
  if (normalized.isEmpty || normalized == '/') return '/';

  final collapsed = normalized
      .split('/')
      .where((part) => part.isNotEmpty)
      .join('/');
  return '/$collapsed';
}

String joinServerPath(String directory, String name) {
  final cleanDirectory = normalizeServerDirectory(directory);
  final cleanName = name.trim().replaceAll('\\', '/');
  if (cleanName.isEmpty) return cleanDirectory;
  if (cleanName.startsWith('/')) return normalizeServerDirectory(cleanName);
  if (cleanDirectory == '/') return '/$cleanName';
  return '$cleanDirectory/$cleanName';
}

List<ServerPathSegment> serverPathSegments(String path) {
  final normalized = normalizeServerDirectory(path);
  final segments = <ServerPathSegment>[
    const ServerPathSegment(label: 'home', path: '/'),
  ];
  if (normalized == '/') return segments;

  final parts = normalized
      .split('/')
      .where((part) => part.isNotEmpty)
      .toList(growable: false);
  var current = '';
  for (final part in parts) {
    current = '$current/$part';
    segments.add(ServerPathSegment(label: part, path: current));
  }
  return segments;
}

class ServerPathSegment {
  const ServerPathSegment({required this.label, required this.path});

  final String label;
  final String path;
}

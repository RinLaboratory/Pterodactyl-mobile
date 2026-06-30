import 'json_types.dart';

class ServerFileObject {
  const ServerFileObject({
    required this.name,
    required this.mode,
    required this.modeBits,
    required this.size,
    required this.isFile,
    required this.isSymlink,
    required this.mimetype,
    this.createdAt,
    this.modifiedAt,
  });

  final String name;
  final String mode;
  final int modeBits;
  final int size;
  final bool isFile;
  final bool isSymlink;
  final String mimetype;
  final DateTime? createdAt;
  final DateTime? modifiedAt;

  factory ServerFileObject.fromJson(JsonMap json) {
    final attributes = json.containsKey('attributes')
        ? asJsonMap(json['attributes'])
        : json;

    return ServerFileObject(
      name: attributes['name']?.toString() ?? '',
      mode: attributes['mode']?.toString() ?? '',
      modeBits: intValue(attributes['mode_bits']),
      size: intValue(attributes['size']),
      isFile: boolValue(attributes['is_file']),
      isSymlink: boolValue(attributes['is_symlink']),
      mimetype: attributes['mimetype']?.toString() ?? '',
      createdAt: parseDate(attributes['created_at']),
      modifiedAt: parseDate(attributes['modified_at']),
    );
  }

  bool get isDirectory => !isFile;

  bool get isArchive {
    final lowerName = name.toLowerCase();
    return _archiveSuffixes.any(lowerName.endsWith);
  }

  static const _archiveSuffixes = <String>[
    '.tar.gz',
    '.tar.bz2',
    '.tar.xz',
    '.rar',
    '.tar',
    '.gz',
    '.zip',
    '.7z',
    '.bz2',
    '.xz',
  ];
}

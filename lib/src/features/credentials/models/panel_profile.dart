import 'dart:convert';

import 'package:pterodactyl_mobile/src/pterodactyl/models/json_types.dart';

String panelIdForBaseUrl(String baseUrl) {
  return base64Url.encode(utf8.encode(baseUrl)).replaceAll('=', '');
}

class PanelProfile {
  const PanelProfile({
    required this.id,
    required this.baseUrl,
    required this.displayName,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String baseUrl;
  final String displayName;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory PanelProfile.create(Uri baseUri) {
    final now = DateTime.now().toUtc();
    return PanelProfile(
      id: panelIdForBaseUrl(baseUri.toString()),
      baseUrl: baseUri.toString(),
      displayName: baseUri.host,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory PanelProfile.fromJson(JsonMap json) {
    return PanelProfile(
      id: json['id']?.toString() ?? '',
      baseUrl: json['baseUrl']?.toString() ?? '',
      displayName: json['displayName']?.toString() ?? '',
      createdAt: parseDate(json['createdAt']) ?? DateTime.now().toUtc(),
      updatedAt: parseDate(json['updatedAt']) ?? DateTime.now().toUtc(),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'baseUrl': baseUrl,
    'displayName': displayName,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  PanelProfile touch() {
    return PanelProfile(
      id: id,
      baseUrl: baseUrl,
      displayName: displayName,
      createdAt: createdAt,
      updatedAt: DateTime.now().toUtc(),
    );
  }
}

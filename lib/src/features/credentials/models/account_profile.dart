import 'package:pterodactyl_mobile/src/pterodactyl/models/client_account.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/json_types.dart';

import './panel_profile.dart';

String accountIdFor(String panelId, int userId) => '$panelId.$userId';

class AccountProfile {
  const AccountProfile({
    required this.id,
    required this.panelId,
    required this.userId,
    required this.username,
    required this.email,
    required this.displayName,
    required this.isAdmin,
    required this.createdAt,
    required this.lastAuthenticatedAt,
  });

  final String id;
  final String panelId;
  final int userId;
  final String username;
  final String email;
  final String displayName;
  final bool isAdmin;
  final DateTime createdAt;
  final DateTime lastAuthenticatedAt;

  factory AccountProfile.fromAccount({
    required PanelProfile panel,
    required ClientAccount account,
    AccountProfile? existing,
  }) {
    final now = DateTime.now().toUtc();
    return AccountProfile(
      id: accountIdFor(panel.id, account.id),
      panelId: panel.id,
      userId: account.id,
      username: account.username,
      email: account.email,
      displayName: account.displayName,
      isAdmin: account.admin,
      createdAt: existing?.createdAt ?? now,
      lastAuthenticatedAt: now,
    );
  }

  factory AccountProfile.fromJson(JsonMap json) {
    return AccountProfile(
      id: json['id']?.toString() ?? '',
      panelId: json['panelId']?.toString() ?? '',
      userId: intValue(json['userId']),
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      displayName: json['displayName']?.toString() ?? '',
      isAdmin: boolValue(json['isAdmin']),
      createdAt: parseDate(json['createdAt']) ?? DateTime.now().toUtc(),
      lastAuthenticatedAt:
          parseDate(json['lastAuthenticatedAt']) ?? DateTime.now().toUtc(),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'panelId': panelId,
    'userId': userId,
    'username': username,
    'email': email,
    'displayName': displayName,
    'isAdmin': isAdmin,
    'createdAt': createdAt.toIso8601String(),
    'lastAuthenticatedAt': lastAuthenticatedAt.toIso8601String(),
  };
}

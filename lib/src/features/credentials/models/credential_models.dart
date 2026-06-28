import 'dart:convert';

import '../../../pterodactyl/models/client_models.dart';
import '../../../pterodactyl/models/json_types.dart';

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

class CredentialVault {
  const CredentialVault({
    required this.panels,
    required this.accounts,
    this.activeAccountId,
  });

  final List<PanelProfile> panels;
  final List<AccountProfile> accounts;
  final String? activeAccountId;

  factory CredentialVault.empty() {
    return const CredentialVault(
      panels: <PanelProfile>[],
      accounts: <AccountProfile>[],
    );
  }

  factory CredentialVault.fromJson(JsonMap json) {
    return CredentialVault(
      panels: asJsonList(json['panels'])
          .map(asJsonMap)
          .map(PanelProfile.fromJson)
          .where((panel) => panel.id.isNotEmpty && panel.baseUrl.isNotEmpty)
          .toList(),
      accounts: asJsonList(json['accounts'])
          .map(asJsonMap)
          .map(AccountProfile.fromJson)
          .where((account) => account.id.isNotEmpty && account.panelId.isNotEmpty)
          .toList(),
      activeAccountId: json['activeAccountId']?.toString(),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'panels': panels.map((panel) => panel.toJson()).toList(),
        'accounts': accounts.map((account) => account.toJson()).toList(),
        'activeAccountId': activeAccountId,
      };

  ActiveAccount? get active {
    final id = activeAccountId;
    if (id == null) return null;

    AccountProfile? account;
    for (final candidate in accounts) {
      if (candidate.id == id) account = candidate;
    }
    if (account == null) return null;

    PanelProfile? panel;
    for (final candidate in panels) {
      if (candidate.id == account.panelId) panel = candidate;
    }
    if (panel == null) return null;

    return ActiveAccount(panel: panel, account: account);
  }
}

class ActiveAccount {
  const ActiveAccount({
    required this.panel,
    required this.account,
  });

  final PanelProfile panel;
  final AccountProfile account;

  Uri get baseUri => Uri.parse(panel.baseUrl);
  String get profileId => account.id;
}

String panelIdForBaseUrl(String baseUrl) {
  return base64Url.encode(utf8.encode(baseUrl)).replaceAll('=', '');
}

String accountIdFor(String panelId, int userId) => '$panelId.$userId';

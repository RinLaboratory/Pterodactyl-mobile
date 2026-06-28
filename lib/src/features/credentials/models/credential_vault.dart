import 'package:pterodactyl_mobile/src/pterodactyl/models/json_types.dart';

import './active_account.dart';
import './panel_profile.dart';
import './account_profile.dart';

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
          .where(
            (account) => account.id.isNotEmpty && account.panelId.isNotEmpty,
          )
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

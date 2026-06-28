import 'package:pterodactyl_mobile/src/core/config/panel_url.dart';
import 'package:pterodactyl_mobile/src/core/storage/secure_json_store.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/account_profile.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/active_account.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/credential_vault.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/panel_profile.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/client_account.dart';

class CredentialManager {
  const CredentialManager(this._store);

  static const _vaultKey = 'credential_manager.v1';

  final SecureJsonStore _store;

  Future<CredentialVault> loadVault() async {
    final raw = await _store.readMap(_vaultKey);
    if (raw.isEmpty) return CredentialVault.empty();
    return CredentialVault.fromJson(raw);
  }

  Future<ActiveAccount?> activeAccount() async {
    return (await loadVault()).active;
  }

  Future<ActiveAccount> saveAuthenticatedAccount({
    required Uri baseUri,
    required ClientAccount account,
  }) async {
    final normalized = normalizePanelUrl(baseUri.toString());
    final current = await loadVault();

    final panelId = panelIdForBaseUrl(normalized.toString());
    final panel = _upsertPanel(current.panels, panelId, normalized);
    final existing = _findAccount(
      current.accounts,
      accountIdFor(panel.id, account.id),
    );
    final accountProfile = AccountProfile.fromAccount(
      panel: panel,
      account: account,
      existing: existing,
    );

    final panels = <PanelProfile>[
      for (final item in current.panels)
        if (item.id != panel.id) item,
      panel,
    ];
    final accounts = <AccountProfile>[
      for (final item in current.accounts)
        if (item.id != accountProfile.id) item,
      accountProfile,
    ];

    final updated = CredentialVault(
      panels: panels,
      accounts: accounts,
      activeAccountId: accountProfile.id,
    );
    await _store.writeJson(_vaultKey, updated.toJson());

    return ActiveAccount(panel: panel, account: accountProfile);
  }

  Future<void> setActiveAccount(String accountId) async {
    final current = await loadVault();
    final exists = current.accounts.any((account) => account.id == accountId);
    if (!exists) return;

    await _store.writeJson(
      _vaultKey,
      CredentialVault(
        panels: current.panels,
        accounts: current.accounts,
        activeAccountId: accountId,
      ).toJson(),
    );
  }

  Future<void> removeAccount(String accountId) async {
    final current = await loadVault();
    final accounts = current.accounts
        .where((account) => account.id != accountId)
        .toList(growable: false);
    final activeId = current.activeAccountId == accountId
        ? (accounts.isEmpty ? null : accounts.first.id)
        : current.activeAccountId;

    final panelIdsWithAccounts = accounts
        .map((account) => account.panelId)
        .toSet();
    final panels = current.panels
        .where((panel) => panelIdsWithAccounts.contains(panel.id))
        .toList(growable: false);

    await _store.writeJson(
      _vaultKey,
      CredentialVault(
        panels: panels,
        accounts: accounts,
        activeAccountId: activeId,
      ).toJson(),
    );
  }

  Future<void> clearAll() => _store.delete(_vaultKey);

  PanelProfile _upsertPanel(
    List<PanelProfile> panels,
    String panelId,
    Uri baseUri,
  ) {
    for (final panel in panels) {
      if (panel.id == panelId) return panel.touch();
    }
    return PanelProfile.create(baseUri);
  }

  AccountProfile? _findAccount(
    List<AccountProfile> accounts,
    String accountId,
  ) {
    for (final account in accounts) {
      if (account.id == accountId) return account;
    }
    return null;
  }
}

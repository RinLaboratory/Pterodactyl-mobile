import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pterodactyl_mobile/src/core/di/providers.dart';
import 'package:pterodactyl_mobile/src/features/auth/presentation/login_screen.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/empty_state.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/top_bar.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_page.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/account_profile.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/credential_vault.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/panel_profile.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import './screen.dart';
import './account_action.dart';
import './account_card.dart';

class AccountManagerScreenState extends ConsumerState<AccountManagerScreen> {
  late Future<CredentialVault> _vaultFuture;
  String? _selectedAccountId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _vaultFuture = ref.read(credentialManagerProvider).loadVault();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Scaffold(
      body: AppPage(
        maxWidth: 560,
        child: FutureBuilder<CredentialVault>(
          future: _vaultFuture,
          builder: (context, snapshot) {
            final vault = snapshot.data;
            return Column(
              children: <Widget>[
                AppTopBar(
                  title: 'Account manager',
                  subtitle: 'Cambia, actualiza o elimina cuentas guardadas.',
                  leading: ShadIconButton.ghost(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _busy ? null : _goBack,
                  ),
                  actions: <Widget>[
                    ShadIconButton.outline(
                      icon: const Icon(Icons.person_add_alt_1),
                      onPressed: _busy ? null : () => context.go('/login'),
                    ),
                  ],
                ),
                Expanded(child: _buildBody(snapshot)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ShadButton(
                    onPressed: _canSwitch(vault)
                        ? _switchSelectedAccount
                        : null,
                    backgroundColor: _canSwitch(vault) ? null : colors.muted,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (_busy) ...const <Widget>[
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 10),
                        ],
                        const Icon(Icons.sync_alt, size: 18),
                        const SizedBox(width: 8),
                        const Text('Switch account'),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(AsyncSnapshot<CredentialVault> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      return AppEmptyState(
        icon: Icons.error_outline,
        title: 'No se pudieron cargar las cuentas',
        message: snapshot.error.toString(),
        action: ShadButton.outline(
          onPressed: _reload,
          child: const Text('Reintentar'),
        ),
      );
    }

    final vault = snapshot.data ?? CredentialVault.empty();
    if (vault.accounts.isEmpty) {
      return AppEmptyState(
        icon: Icons.manage_accounts_outlined,
        title: 'Sin cuentas guardadas',
        message: 'Inicia sesion para guardar una cuenta.',
        action: ShadButton(
          onPressed: () => context.go('/login'),
          child: const Text('Agregar cuenta'),
        ),
      );
    }

    final selectedId = _selectedAccountId ?? vault.activeAccountId;
    return ListView.separated(
      itemCount: vault.accounts.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final account = vault.accounts[index];
        final panel = _panelFor(vault, account);
        return AccountCard(
          account: account,
          panel: panel,
          selected: account.id == selectedId,
          active: account.id == vault.activeAccountId,
          busy: _busy,
          onSelected: () => setState(() => _selectedAccountId = account.id),
          onAction: (action) => _handleAccountAction(
            action: action,
            account: account,
            panel: panel,
          ),
        );
      },
    );
  }

  bool _canSwitch(CredentialVault? vault) {
    if (_busy || vault == null || vault.accounts.isEmpty) return false;
    final selectedId = _selectedAccountId ?? vault.activeAccountId;
    if (selectedId == null) return false;
    return vault.accounts.any((account) => account.id == selectedId);
  }

  Future<void> _goBack() async {
    if (context.canPop()) {
      context.pop();
      return;
    }

    try {
      final active = await ref.read(activeAccountProvider.future);
      if (!mounted) return;
      context.go(active == null ? '/login' : '/dashboard');
    } catch (_) {
      if (mounted) context.go('/login');
    }
  }

  void _reload() {
    setState(() {
      _vaultFuture = ref.read(credentialManagerProvider).loadVault();
    });
  }

  Future<void> _switchSelectedAccount() async {
    final vault = await _vaultFuture;
    final selectedId = _selectedAccountId ?? vault.activeAccountId;
    if (selectedId == null) return;

    setState(() => _busy = true);
    try {
      await ref.read(credentialManagerProvider).setActiveAccount(selectedId);
      ref.invalidate(activeAccountProvider);
      if (mounted) context.go('/dashboard');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleAccountAction({
    required AccountAction action,
    required AccountProfile account,
    required PanelProfile? panel,
  }) async {
    switch (action) {
      case AccountAction.updateCredentials:
        _updateCredentials(account: account, panel: panel);
      case AccountAction.deleteAccount:
        await _deleteAccount(account: account, panel: panel);
    }
  }

  void _updateCredentials({
    required AccountProfile account,
    required PanelProfile? panel,
  }) {
    if (panel == null) return;
    context.go(
      '/login',
      extra: LoginPrefill(
        baseUrl: panel.baseUrl,
        username: account.email.isNotEmpty ? account.email : account.username,
        profileId: account.id,
      ),
    );
  }

  Future<void> _deleteAccount({
    required AccountProfile account,
    required PanelProfile? panel,
  }) async {
    final confirmed = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: const Text('Eliminar cuenta'),
        description: Text(
          'Se cerrara la sesion local de ${account.displayName} y se borraran sus credenciales guardadas.',
        ),
        actions: <Widget>[
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      if (panel == null) {
        await ref.read(credentialManagerProvider).removeAccount(account.id);
      } else {
        await ref
            .read(authSessionServiceProvider)
            .forgetAccount(account: account, panel: panel);
      }
      ref.invalidate(activeAccountProvider);
      setState(() {
        if (_selectedAccountId == account.id) _selectedAccountId = null;
        _vaultFuture = ref.read(credentialManagerProvider).loadVault();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  PanelProfile? _panelFor(CredentialVault vault, AccountProfile account) {
    for (final panel in vault.panels) {
      if (panel.id == account.panelId) return panel;
    }
    return null;
  }
}

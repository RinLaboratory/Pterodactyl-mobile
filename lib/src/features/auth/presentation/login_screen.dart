import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pterodactyl_mobile/src/core/di/providers.dart';
import 'package:pterodactyl_mobile/src/core/errors/app_exception.dart';
import 'package:pterodactyl_mobile/src/features/auth/models/auth_models.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'cloudflare_access_screen.dart';
import 'recaptcha_challenge_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _baseUrlController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _twoFactorController = TextEditingController();

  late Future<CredentialVault> _vaultFuture;
  LoginNeedsTwoFactor? _twoFactor;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _vaultFuture = ref.read(credentialManagerProvider).loadVault();
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _twoFactorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(20),
              children: <Widget>[
                _SavedAccounts(
                  vaultFuture: _vaultFuture,
                  onSelected: _selectSavedAccount,
                ),
                const SizedBox(height: 16),
                ShadCard(
                  title: const Text('Pterodactyl Mobile'),
                  description: const Text('Conecta un panel y autentica tu cuenta.'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const SizedBox(height: 16),
                      if (_error != null) ...<Widget>[
                        ShadAlert(
                          title: const Text('No se pudo iniciar sesion'),
                          description: Text(_error!),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (_twoFactor == null) ..._buildPasswordFields() else ..._buildTwoFactorFields(),
                      const SizedBox(height: 16),
                      ShadButton(
                        onPressed: _loading ? null : _submit,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (_loading) ...const <Widget>[
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 10),
                            ],
                            Text(_twoFactor == null ? 'Iniciar sesion' : 'Verificar 2FA'),
                          ],
                        ),
                      ),
                      if (_twoFactor != null) ...<Widget>[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _loading
                              ? null
                              : () {
                                  setState(() {
                                    _twoFactor = null;
                                    _twoFactorController.clear();
                                    _error = null;
                                  });
                                },
                          child: const Text('Volver a credenciales'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPasswordFields() {
    return <Widget>[
      const Text('Panel base URL'),
      const SizedBox(height: 8),
      ShadInput(
        controller: _baseUrlController,
        placeholder: const Text('https://panel.example.com'),
      ),
      const SizedBox(height: 14),
      const Text('Usuario o email'),
      const SizedBox(height: 8),
      ShadInput(
        controller: _usernameController,
        placeholder: const Text('rin@example.com'),
      ),
      const SizedBox(height: 14),
      const Text('Password'),
      const SizedBox(height: 8),
      ShadInput(
        controller: _passwordController,
        obscureText: true,
        placeholder: const Text('********'),
      ),
    ];
  }

  List<Widget> _buildTwoFactorFields() {
    return <Widget>[
      const ShadAlert(
        title: Text('Se requiere 2FA'),
        description: Text('Ingresa un codigo TOTP o recovery token.'),
      ),
      const SizedBox(height: 14),
      const Text('Codigo 2FA'),
      const SizedBox(height: 8),
      ShadInput(
        controller: _twoFactorController,
        placeholder: const Text('123456'),
      ),
    ];
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final outcome = _twoFactor == null
          ? await _passwordLogin()
          : await _completeTwoFactor(_twoFactor!);
      await _handleOutcome(outcome);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = _messageFor(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _selectSavedAccount(AccountProfile account) async {
    await ref.read(credentialManagerProvider).setActiveAccount(account.id);
    ref.invalidate(activeAccountProvider);
    if (mounted) context.go('/dashboard');
  }

  Future<LoginOutcome> _passwordLogin({String? recaptcha}) {
    return ref.read(authSessionServiceProvider).login(
          baseUrl: _baseUrlController.text,
          username: _usernameController.text.trim(),
          password: _passwordController.text,
          recaptcha: recaptcha,
        );
  }

  Future<LoginOutcome> _completeTwoFactor(LoginNeedsTwoFactor twoFactor) {
    final value = _twoFactorController.text.trim();
    final isRecoveryToken = value.contains('-') || value.length > 8;

    return ref.read(authSessionServiceProvider).completeTwoFactor(
          baseUri: twoFactor.baseUri,
          profileId: twoFactor.profileId,
          confirmationToken: twoFactor.confirmationToken,
          csrfToken: twoFactor.csrfToken,
          authenticationCode: isRecoveryToken ? null : value,
          recoveryToken: isRecoveryToken ? value : null,
        );
  }

  Future<void> _handleOutcome(LoginOutcome outcome) async {
    switch (outcome) {
      case LoginSucceeded():
        ref.invalidate(activeAccountProvider);
        if (mounted) context.go('/dashboard');
      case LoginNeedsTwoFactor():
        setState(() => _twoFactor = outcome);
      case LoginNeedsRecaptcha():
        await _handleRecaptcha(outcome);
      case LoginNeedsCloudflareAccess():
        await _handleCloudflare(outcome);
    }
  }

  Future<void> _handleRecaptcha(LoginNeedsRecaptcha outcome) async {
    final token = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => RecaptchaChallengeScreen(
          baseUri: outcome.baseUri,
          siteKey: outcome.siteKey,
        ),
      ),
    );
    if (token == null || token.isEmpty) {
      throw const AppException(
        'La verificacion reCAPTCHA fue cancelada.',
        layer: FailureLayer.validation,
      );
    }

    final retry = await _passwordLogin(recaptcha: token);
    await _handleOutcome(retry);
  }

  Future<void> _handleCloudflare(LoginNeedsCloudflareAccess outcome) async {
    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CloudflareAccessScreen(baseUri: outcome.baseUri),
      ),
    );
    if (completed != true) return;

    await ref.read(authSessionServiceProvider).importCloudflareCookies(
          profileId: outcome.profileId,
          baseUri: outcome.baseUri,
        );

    final retry = await _passwordLogin();
    await _handleOutcome(retry);
  }

  String _messageFor(Object error) {
    if (error is AppException) return error.message;
    return 'Ocurrio un error inesperado.';
  }
}

class _SavedAccounts extends StatelessWidget {
  const _SavedAccounts({
    required this.vaultFuture,
    required this.onSelected,
  });

  final Future<CredentialVault> vaultFuture;
  final ValueChanged<AccountProfile> onSelected;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CredentialVault>(
      future: vaultFuture,
      builder: (context, snapshot) {
        final vault = snapshot.data;
        if (vault == null || vault.accounts.isEmpty) {
          return const SizedBox.shrink();
        }

        return ShadCard(
          title: const Text('Cuentas guardadas'),
          description: const Text('Cambia entre paneles y usuarios autenticados.'),
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              children: <Widget>[
                for (final account in vault.accounts)
                  _SavedAccountTile(
                    account: account,
                    panel: _panelFor(vault, account),
                    selected: account.id == vault.activeAccountId,
                    onPressed: () => onSelected(account),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  PanelProfile? _panelFor(CredentialVault vault, AccountProfile account) {
    for (final panel in vault.panels) {
      if (panel.id == account.panelId) return panel;
    }
    return null;
  }
}

class _SavedAccountTile extends StatelessWidget {
  const _SavedAccountTile({
    required this.account,
    required this.panel,
    required this.selected,
    required this.onPressed,
  });

  final AccountProfile account;
  final PanelProfile? panel;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  account.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${account.email} - ${panel?.displayName ?? account.panelId}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (selected) const ShadBadge(child: Text('Activa')),
          const SizedBox(width: 8),
          ShadButton(
            onPressed: onPressed,
            child: const Text('Usar'),
          ),
        ],
      ),
    );
  }
}

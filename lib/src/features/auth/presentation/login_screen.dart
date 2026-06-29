import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pterodactyl_mobile/src/core/di/providers.dart';
import 'package:pterodactyl_mobile/src/core/errors/app_exception.dart';
import 'package:pterodactyl_mobile/src/features/auth/models/auth_models.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/ptero_brand_header.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_page.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'cloudflare_access_screen.dart';
import 'recaptcha_challenge_screen.dart';

class LoginPrefill {
  const LoginPrefill({this.baseUrl, this.username, this.profileId});

  final String? baseUrl;
  final String? username;
  final String? profileId;
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({this.prefill = const LoginPrefill(), super.key});

  final LoginPrefill prefill;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _baseUrlController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _recoveryTokenController = TextEditingController();

  LoginNeedsTwoFactor? _twoFactor;
  String _otpValue = '';
  String? _error;
  bool _loading = false;
  bool _usingRecoveryToken = false;

  @override
  void initState() {
    super.initState();
    _baseUrlController.text = widget.prefill.baseUrl ?? '';
    _usernameController.text = widget.prefill.username ?? '';
    _baseUrlController.addListener(_refreshSubmitState);
    _usernameController.addListener(_refreshSubmitState);
    _passwordController.addListener(_refreshSubmitState);
    _recoveryTokenController.addListener(_refreshSubmitState);
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _recoveryTokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Scaffold(
      body: AppPage(
        maxWidth: 520,
        child: ListView(
          children: <Widget>[
            const SizedBox(height: 16),
            const Center(child: PteroBrandHeader()),
            const SizedBox(height: 22),
            AppSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    _twoFactor == null ? 'Iniciar sesion' : 'Device checkpoint',
                    style: theme.textTheme.h3.copyWith(
                      color: theme.colorScheme.foreground,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _twoFactor == null
                        ? 'Conecta un panel y autentica tu cuenta.'
                        : 'Ingresa el codigo TOTP o usa un recovery token.',
                    style: theme.textTheme.muted.copyWith(
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_error != null) ...<Widget>[
                    ShadAlert.destructive(
                      title: const Text('No se pudo iniciar sesion'),
                      description: Text(_error!),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_twoFactor == null)
                    ..._buildPasswordFields()
                  else
                    ..._buildTwoFactorFields(),
                  const SizedBox(height: 18),
                  ShadButton(
                    onPressed: _canSubmit ? _submit : null,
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
                        Text(
                          _twoFactor == null
                              ? 'Iniciar sesion'
                              : 'Verificar 2FA',
                        ),
                      ],
                    ),
                  ),
                  if (_twoFactor != null) ...<Widget>[
                    const SizedBox(height: 10),
                    ShadButton.ghost(
                      onPressed: _loading ? null : _resetTwoFactor,
                      child: const Text('Volver a credenciales'),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            ShadButton.outline(
              onPressed: _loading ? null : () => context.go('/accounts'),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(LucideIcons.userCog, size: 18),
                  SizedBox(width: 8),
                  Text('Gestor de cuentas'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPasswordFields() {
    return <Widget>[
      const _FieldLabel('Panel URL'),
      ShadInput(
        key: const Key('login-panel-url'),
        controller: _baseUrlController,
        placeholder: const Text('https://panel.example.com'),
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: 14),
      const _FieldLabel('Username or Email'),
      ShadInput(
        key: const Key('login-username'),
        controller: _usernameController,
        placeholder: const Text('rin@example.com'),
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: 14),
      const _FieldLabel('Password'),
      ShadInput(
        key: const Key('login-password'),
        controller: _passwordController,
        obscureText: true,
        placeholder: const Text('********'),
        textInputAction: TextInputAction.done,
        onSubmitted: (_) {
          if (_canSubmit) _submit();
        },
      ),
    ];
  }

  List<Widget> _buildTwoFactorFields() {
    if (_usingRecoveryToken) {
      return <Widget>[
        const _FieldLabel('Recovery token'),
        ShadInput(
          key: const Key('two-factor-recovery-token'),
          controller: _recoveryTokenController,
          placeholder: const Text('xxxx-xxxx-xxxx'),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            if (_canSubmit) _submit();
          },
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: ShadButton.ghost(
            onPressed: _loading ? null : _useOtpMode,
            child: const Text('Usar codigo TOTP'),
          ),
        ),
      ];
    }

    return <Widget>[
      const _FieldLabel('2FA'),
      Center(
        child: ShadInputOTP(
          key: const Key('two-factor-otp'),
          maxLength: 6,
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (value) {
            setState(() {
              _otpValue = value.replaceAll(' ', '').trim();
              _error = null;
            });
          },
          children: const <Widget>[
            ShadInputOTPGroup(
              children: <Widget>[
                ShadInputOTPSlot(),
                ShadInputOTPSlot(),
                ShadInputOTPSlot(),
              ],
            ),
            Icon(Icons.more_horiz, size: 18),
            ShadInputOTPGroup(
              children: <Widget>[
                ShadInputOTPSlot(),
                ShadInputOTPSlot(),
                ShadInputOTPSlot(),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Align(
        alignment: Alignment.centerLeft,
        child: ShadButton.ghost(
          onPressed: _loading ? null : _useRecoveryTokenMode,
          child: const Text('Usar recovery token'),
        ),
      ),
    ];
  }

  bool get _canSubmit {
    if (_loading) return false;
    if (_twoFactor != null) {
      return _usingRecoveryToken
          ? _recoveryTokenController.text.trim().isNotEmpty
          : _otpValue.length == 6;
    }
    return _baseUrlController.text.trim().isNotEmpty &&
        _usernameController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;
  }

  void _refreshSubmitState() {
    if (mounted) setState(() => _error = null);
  }

  void _resetTwoFactor() {
    setState(() {
      _twoFactor = null;
      _otpValue = '';
      _recoveryTokenController.clear();
      _usingRecoveryToken = false;
      _error = null;
    });
  }

  void _useRecoveryTokenMode() {
    setState(() {
      _usingRecoveryToken = true;
      _otpValue = '';
      _error = null;
    });
  }

  void _useOtpMode() {
    setState(() {
      _usingRecoveryToken = false;
      _recoveryTokenController.clear();
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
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

  Future<LoginOutcome> _passwordLogin({String? recaptcha}) {
    return ref
        .read(authSessionServiceProvider)
        .login(
          baseUrl: _baseUrlController.text,
          username: _usernameController.text.trim(),
          password: _passwordController.text,
          recaptcha: recaptcha,
          profileId: _prefillProfileIdForLogin,
        );
  }

  String? get _prefillProfileIdForLogin {
    final profileId = widget.prefill.profileId;
    if (profileId == null || profileId.isEmpty) return null;
    if (_baseUrlController.text.trim() !=
        (widget.prefill.baseUrl ?? '').trim()) {
      return null;
    }
    if (_usernameController.text.trim() !=
        (widget.prefill.username ?? '').trim()) {
      return null;
    }
    return profileId;
  }

  Future<LoginOutcome> _completeTwoFactor(LoginNeedsTwoFactor twoFactor) {
    return ref
        .read(authSessionServiceProvider)
        .completeTwoFactor(
          baseUri: twoFactor.baseUri,
          profileId: twoFactor.profileId,
          confirmationToken: twoFactor.confirmationToken,
          csrfToken: twoFactor.csrfToken,
          authenticationCode: _usingRecoveryToken ? null : _otpValue,
          recoveryToken: _usingRecoveryToken
              ? _recoveryTokenController.text.trim()
              : null,
        );
  }

  Future<void> _handleOutcome(LoginOutcome outcome) async {
    switch (outcome) {
      case LoginSucceeded():
        ref.invalidate(activeAccountProvider);
        if (mounted) context.go('/dashboard');
      case LoginNeedsTwoFactor():
        setState(() {
          _twoFactor = outcome;
          _otpValue = '';
          _recoveryTokenController.clear();
          _usingRecoveryToken = false;
        });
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

    await ref
        .read(authSessionServiceProvider)
        .importCloudflareCookies(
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: theme.textTheme.small.copyWith(
          color: theme.colorScheme.foreground,
        ),
      ),
    );
  }
}

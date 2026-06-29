import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/top_bar.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class RecaptchaChallengeScreen extends StatefulWidget {
  const RecaptchaChallengeScreen({
    required this.baseUri,
    required this.siteKey,
    super.key,
  });

  final Uri baseUri;
  final String siteKey;

  @override
  State<RecaptchaChallengeScreen> createState() =>
      _RecaptchaChallengeScreenState();
}

class _RecaptchaChallengeScreenState extends State<RecaptchaChallengeScreen> {
  Uri? _currentUri;
  String? _error;
  bool _loading = true;
  bool _solving = false;
  bool _completed = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      body: ColoredBox(
        color: colors.background,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: <Widget>[
                    AppTopBar(
                      title: 'Authentication',
                      subtitle: _currentUri?.host ?? widget.baseUri.host,
                      leading: ShadIconButton.ghost(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      actions: <Widget>[
                        ShadButton.outline(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cancelar'),
                        ),
                      ],
                    ),
                    AppSurface(
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.security_outlined, color: colors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'reCAPTCHA',
                                  style: theme.textTheme.h4.copyWith(
                                    color: colors.foreground,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _statusText,
                                  style: theme.textTheme.muted.copyWith(
                                    color: _error == null
                                        ? colors.mutedForeground
                                        : colors.destructive,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                decoration: BoxDecoration(
                  border: Border.all(color: colors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                clipBehavior: Clip.antiAlias,
                child: InAppWebView(
                  initialUrlRequest: URLRequest(
                    url: WebUri.uri(widget.baseUri.resolve('/auth/login')),
                  ),
                  initialSettings: InAppWebViewSettings(
                    sharedCookiesEnabled: true,
                    thirdPartyCookiesEnabled: true,
                    javaScriptEnabled: true,
                  ),
                  onWebViewCreated: (controller) {
                    controller.addJavaScriptHandler(
                      handlerName: 'pteroRecaptchaToken',
                      callback: (args) {
                        final rawToken = args.isEmpty ? null : args.first;
                        final token = rawToken?.toString().trim() ?? '';
                        if (token.isEmpty || _completed || !mounted) {
                          return null;
                        }

                        _completed = true;
                        Navigator.of(context).pop(token);
                        return null;
                      },
                    );
                    controller.addJavaScriptHandler(
                      handlerName: 'pteroRecaptchaError',
                      callback: (args) {
                        if (!mounted || _completed) return null;
                        final rawError = args.isEmpty ? null : args.first;
                        setState(() {
                          _solving = false;
                          _error = rawError == null
                              ? 'No se pudo resolver reCAPTCHA.'
                              : rawError.toString();
                        });
                        return null;
                      },
                    );
                  },
                  onLoadStart: (_, url) {
                    setState(() {
                      _currentUri = url?.uriValue;
                      _loading = true;
                      _error = null;
                    });
                  },
                  onLoadStop: (controller, url) async {
                    final uri = url?.uriValue;
                    setState(() {
                      _currentUri = uri;
                      _loading = false;
                    });
                    await _solveIfPanelPage(controller, uri);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _statusText {
    if (_error?.isNotEmpty == true) return _error!;
    if (_loading) return 'Cargando verificacion...';
    if (_solving) return 'Resolviendo verificacion...';
    return 'Completa la verificacion si Google la solicita.';
  }

  Future<void> _solveIfPanelPage(
    InAppWebViewController controller,
    Uri? uri,
  ) async {
    if (_completed || _solving || uri == null) return;
    if (uri.host.toLowerCase() != widget.baseUri.host.toLowerCase()) return;

    setState(() {
      _solving = true;
      _error = null;
    });

    try {
      await controller.evaluateJavascript(source: _recaptchaBridgeScript());
    } on Object catch (error) {
      if (!mounted || _completed) return;
      setState(() {
        _solving = false;
        _error = 'No se pudo iniciar reCAPTCHA: $error';
      });
    }
  }

  String _recaptchaBridgeScript() {
    final siteKey = jsonEncode(widget.siteKey);
    return '''
(function () {
  var siteKey = $siteKey;
  var bridgeName = '__pteroMobileRecaptchaSolving';
  var tokenHandler = 'pteroRecaptchaToken';
  var errorHandler = 'pteroRecaptchaError';

  function call(handler, value) {
    if (
      window.flutter_inappwebview &&
      typeof window.flutter_inappwebview.callHandler === 'function'
    ) {
      window.flutter_inappwebview.callHandler(handler, value);
    }
  }

  function fail(code) {
    window[bridgeName] = false;
    call(errorHandler, code || 'recaptcha_error');
  }

  function finish(token) {
    window[bridgeName] = false;
    call(tokenHandler, token || '');
  }

  function grecaptchaReady(resolve) {
    if (window.grecaptcha && typeof window.grecaptcha.ready === 'function') {
      window.grecaptcha.ready(resolve);
      return;
    }
    resolve();
  }

  function waitForGrecaptcha(resolve, reject, attempts) {
    if (window.grecaptcha && typeof window.grecaptcha.render === 'function') {
      grecaptchaReady(resolve);
      return;
    }
    if (attempts <= 0) {
      reject(new Error('recaptcha_unavailable'));
      return;
    }
    window.setTimeout(function () {
      waitForGrecaptcha(resolve, reject, attempts - 1);
    }, 100);
  }

  function loadScript() {
    return new Promise(function (resolve, reject) {
      if (window.grecaptcha && typeof window.grecaptcha.render === 'function') {
        grecaptchaReady(resolve);
        return;
      }

      var existing = document.querySelector('script[src*="recaptcha/api.js"]');
      if (existing) {
        waitForGrecaptcha(resolve, reject, 100);
        return;
      }

      var script = document.createElement('script');
      script.src = 'https://www.google.com/recaptcha/api.js?render=explicit';
      script.async = true;
      script.defer = true;
      script.onload = function () {
        waitForGrecaptcha(resolve, reject, 100);
      };
      script.onerror = function () {
        reject(new Error('recaptcha_script_failed'));
      };
      document.head.appendChild(script);
    });
  }

  if (window[bridgeName]) return;
  window[bridgeName] = true;

  loadScript()
    .then(function () {
      if (!document.body) {
        fail('document_body_missing');
        return;
      }

      var container = document.createElement('div');
      container.style.position = 'fixed';
      container.style.right = '12px';
      container.style.bottom = '12px';
      container.style.zIndex = '2147483647';
      document.body.appendChild(container);

      var widgetId = window.grecaptcha.render(container, {
        sitekey: siteKey,
        size: 'invisible',
        callback: finish,
        'expired-callback': function () { fail('recaptcha_expired'); },
        'error-callback': function () { fail('recaptcha_error'); }
      });

      var executed = window.grecaptcha.execute(widgetId);
      if (executed && typeof executed.catch === 'function') {
        executed.catch(function () { fail('recaptcha_execute_failed'); });
      }
    })
    .catch(function (error) {
      fail(error && error.message ? error.message : 'recaptcha_error');
    });
})();
''';
  }
}

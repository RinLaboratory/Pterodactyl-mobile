import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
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
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(16),
              child: ShadCard(
                title: const Text('reCAPTCHA'),
                description: Text(_currentUri?.host ?? widget.baseUri.host),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(_statusText),
                    ),
                    const SizedBox(width: 12),
                    ShadButton.outline(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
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
                      if (token.isEmpty || _completed || !mounted) return null;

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

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class CloudflareAccessScreen extends StatefulWidget {
  const CloudflareAccessScreen({
    required this.baseUri,
    super.key,
  });

  final Uri baseUri;

  @override
  State<CloudflareAccessScreen> createState() => _CloudflareAccessScreenState();
}

class _CloudflareAccessScreenState extends State<CloudflareAccessScreen> {
  Uri? _currentUri;
  bool _loading = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(16),
              child: ShadCard(
                title: const Text('Cloudflare Access'),
                description: Text(_currentUri?.host ?? widget.baseUri.host),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _loading
                            ? 'Esperando verificacion...'
                            : 'Cuando el panel cargue, continua para reintentar el login.',
                      ),
                    ),
                    const SizedBox(width: 12),
                    ShadButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Continuar'),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: InAppWebView(
                initialUrlRequest: URLRequest(url: WebUri.uri(widget.baseUri)),
                initialSettings: InAppWebViewSettings(
                  sharedCookiesEnabled: true,
                  thirdPartyCookiesEnabled: true,
                  javaScriptEnabled: true,
                ),
                onLoadStart: (_, url) {
                  setState(() {
                    _currentUri = url?.uriValue;
                    _loading = true;
                  });
                },
                onLoadStop: (_, url) {
                  setState(() {
                    _currentUri = url?.uriValue;
                    _loading = false;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

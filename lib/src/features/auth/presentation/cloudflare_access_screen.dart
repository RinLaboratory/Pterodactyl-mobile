import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/top_bar.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class CloudflareAccessScreen extends StatefulWidget {
  const CloudflareAccessScreen({required this.baseUri, super.key});

  final Uri baseUri;

  @override
  State<CloudflareAccessScreen> createState() => _CloudflareAccessScreenState();
}

class _CloudflareAccessScreenState extends State<CloudflareAccessScreen> {
  Uri? _currentUri;
  bool _loading = true;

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
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                      actions: <Widget>[
                        ShadButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Continuar'),
                        ),
                      ],
                    ),
                    AppSurface(
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.verified_user_outlined,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Cloudflare Access',
                                  style: theme.textTheme.h4.copyWith(
                                    color: colors.foreground,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _loading
                                      ? 'Esperando verificacion...'
                                      : 'Continua para reintentar el login.',
                                  style: theme.textTheme.muted.copyWith(
                                    color: colors.mutedForeground,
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
                    url: WebUri.uri(widget.baseUri),
                  ),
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
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/empty_state.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_page.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class DashboardError extends StatelessWidget {
  const DashboardError({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onLogin,
  });

  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      maxWidth: 460,
      child: AppEmptyState(
        icon: Icons.error_outline,
        title: 'No se pudo cargar el dashboard',
        message: error.toString(),
        action: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: <Widget>[
            ShadButton(onPressed: onRetry, child: const Text('Reintentar')),
            ShadButton.outline(
              onPressed: onLogin,
              child: const Text('Volver al login'),
            ),
          ],
        ),
      ),
    );
  }
}

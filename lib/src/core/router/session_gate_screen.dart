import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pterodactyl_mobile/src/core/di/providers.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/ptero_brand_header.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_page.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';

class SessionGateScreen extends ConsumerWidget {
  const SessionGateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeAccountProvider);

    active.whenData((account) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        context.go(account == null ? '/login' : '/dashboard');
      });
    });

    return const Scaffold(
      body: AppPage(
        maxWidth: 420,
        child: Center(
          child: AppSurface(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                PteroBrandHeader(
                  title: 'Pterodactyl Mobile',
                  subtitle: 'Preparando sesion segura...',
                ),
                SizedBox(height: 18),
                CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

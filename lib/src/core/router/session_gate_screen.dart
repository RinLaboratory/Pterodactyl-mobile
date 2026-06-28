import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../di/providers.dart';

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
      body: SafeArea(
        child: Center(
          child: ShadCard(
            title: Text('Pterodactyl Mobile'),
            description: Text('Preparando sesion segura...'),
            child: Padding(
              padding: EdgeInsets.only(top: 16),
              child: CircularProgressIndicator(),
            ),
          ),
        ),
      ),
    );
  }
}

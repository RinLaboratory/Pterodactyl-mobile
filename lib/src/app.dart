import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'core/router/app_router.dart';

class PterodactylMobileApp extends ConsumerWidget {
  const PterodactylMobileApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ShadApp.router(
      routerConfig: ref.watch(appRouterProvider),
      theme: ShadThemeData(brightness: Brightness.light),
      darkTheme: ShadThemeData(brightness: Brightness.dark),
      themeMode: ThemeMode.system,
    );
  }
}

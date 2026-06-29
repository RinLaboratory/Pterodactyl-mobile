import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Color stateColor(BuildContext context, String? state) {
  final colors = ShadTheme.of(context).colorScheme;
  return switch (state) {
    'running' => colors.online,
    'starting' || 'stopping' => colors.warning,
    'offline' => colors.offline,
    _ => colors.mutedForeground,
  };
}

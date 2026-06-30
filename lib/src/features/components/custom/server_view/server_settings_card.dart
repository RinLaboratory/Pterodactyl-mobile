import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ServerSettingsCard extends StatelessWidget {
  const ServerSettingsCard({
    super.key,
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return AppSurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 22, color: colors.foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.small.copyWith(
                color: colors.foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Icon(Icons.chevron_right, size: 24, color: colors.mutedForeground),
        ],
      ),
    );
  }
}

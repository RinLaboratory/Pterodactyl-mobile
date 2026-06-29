import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

const pterodactylLogoAsset = 'lib/src/assets/logo.png';

class PteroBrandHeader extends StatelessWidget {
  const PteroBrandHeader({
    this.title = 'Pterodactyl',
    this.subtitle,
    this.compact = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final titleStyle = compact ? theme.textTheme.h3 : theme.textTheme.h1;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Image.asset(
          pterodactylLogoAsset,
          width: compact ? 42 : 60,
          height: compact ? 42 : 60,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle.copyWith(color: theme.colorScheme.foreground),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.muted.copyWith(
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

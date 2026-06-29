import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class DashboardTabTitle extends StatelessWidget {
  const DashboardTabTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.h2.copyWith(
        color: theme.colorScheme.foreground,
      ),
    );
  }
}

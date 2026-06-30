import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/server_view/server_file_paths.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

enum ServerFileGlobalAction { createFolder, createFile, uploadFile }

class ServerFilePathBar extends StatelessWidget {
  const ServerFilePathBar({
    super.key,
    required this.path,
    required this.onPathSelected,
    required this.onActionSelected,
  });

  final String path;
  final ValueChanged<String> onPathSelected;
  final ValueChanged<ServerFileGlobalAction> onActionSelected;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final segments = serverPathSegments(path);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (final segment in segments) ...<Widget>[
                    TextButton(
                      onPressed: () => onPathSelected(segment.path),
                      child: Text(
                        segment.label,
                        style: theme.textTheme.small.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '/',
                      style: theme.textTheme.small.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          PopupMenuButton<ServerFileGlobalAction>(
            tooltip: 'File actions',
            color: colors.popover,
            icon: Icon(Icons.more_vert, color: colors.foreground),
            onSelected: onActionSelected,
            itemBuilder: (context) =>
                const <PopupMenuEntry<ServerFileGlobalAction>>[
                  PopupMenuItem<ServerFileGlobalAction>(
                    value: ServerFileGlobalAction.createFolder,
                    child: Text('Nueva carpeta'),
                  ),
                  PopupMenuItem<ServerFileGlobalAction>(
                    value: ServerFileGlobalAction.createFile,
                    child: Text('Nuevo archivo'),
                  ),
                  PopupMenuItem<ServerFileGlobalAction>(
                    value: ServerFileGlobalAction.uploadFile,
                    child: Text('Subir archivo'),
                  ),
                ],
          ),
        ],
      ),
    );
  }
}

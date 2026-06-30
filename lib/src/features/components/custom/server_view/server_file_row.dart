import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:pterodactyl_mobile/src/core/utils/format_bytes.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_file_object.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

enum ServerFileAction { rename, move, archive, delete, decompress }

class ServerFileRow extends StatelessWidget {
  const ServerFileRow({
    super.key,
    required this.file,
    required this.onOpenDirectory,
    required this.onAction,
  });

  final ServerFileObject file;
  final ValueChanged<ServerFileObject> onOpenDirectory;
  final void Function(ServerFileObject file, ServerFileAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final icon = file.isDirectory
        ? Icons.folder
        : file.isArchive
        ? Icons.archive_outlined
        : Icons.insert_drive_file_outlined;
    final iconColor = file.isDirectory
        ? colors.warning
        : file.isArchive
        ? colors.primary
        : colors.foreground;

    return InkWell(
      onTap: file.isDirectory ? () => onOpenDirectory(file) : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 24,
              child: Checkbox(value: false, onChanged: (_) {}),
            ),
            const SizedBox(width: 8),
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.small.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (file.isFile)
                    Text(
                      formatBytes(file.size),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.small.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuButton<ServerFileAction>(
              tooltip: 'File options',
              color: colors.popover,
              icon: Icon(Icons.more_horiz, color: colors.foreground),
              onSelected: (action) => onAction(file, action),
              itemBuilder: (context) => <PopupMenuEntry<ServerFileAction>>[
                const PopupMenuItem<ServerFileAction>(
                  value: ServerFileAction.rename,
                  child: Text('Renombrar'),
                ),
                const PopupMenuItem<ServerFileAction>(
                  value: ServerFileAction.move,
                  child: Text('Mover'),
                ),
                const PopupMenuItem<ServerFileAction>(
                  value: ServerFileAction.archive,
                  child: Text('Archivar'),
                ),
                if (file.isArchive)
                  const PopupMenuItem<ServerFileAction>(
                    value: ServerFileAction.decompress,
                    child: Text('Descomprimir'),
                  ),
                PopupMenuItem<ServerFileAction>(
                  value: ServerFileAction.delete,
                  child: Text(
                    'Eliminar',
                    style: TextStyle(color: colors.destructive),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

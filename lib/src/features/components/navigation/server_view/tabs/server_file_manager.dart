import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/empty_state.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/server_view/server_file_path_bar.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/server_view/server_file_row.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/active_account.dart';
import 'package:pterodactyl_mobile/src/features/server_view/server_file_paths.dart';
import 'package:pterodactyl_mobile/src/features/server_view/server_view_service.dart';
import 'package:pterodactyl_mobile/src/features/server_view/server_view_task_runner.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_file_object.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ServerFileManagerTab extends StatefulWidget {
  const ServerFileManagerTab({
    super.key,
    required this.serverIdentifier,
    required this.service,
    required this.runTask,
  });

  final String serverIdentifier;
  final ServerViewService service;
  final ServerViewTaskRunner runTask;

  @override
  State<ServerFileManagerTab> createState() => _ServerFileManagerTabState();
}

class _ServerFileManagerTabState extends State<ServerFileManagerTab> {
  String _path = '/';
  Future<List<ServerFileObject>>? _filesFuture;
  Object? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final future = _filesFuture;

    return Column(
      children: <Widget>[
        ServerFilePathBar(
          path: _path,
          onPathSelected: _openPath,
          onActionSelected: _handleGlobalAction,
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: ShadAlert.destructive(
              title: const Text('No se pudo completar la accion'),
              description: Text(_error.toString()),
            ),
          ),
        if (_busy)
          LinearProgressIndicator(
            minHeight: 2,
            color: colors.primary,
            backgroundColor: colors.muted,
          ),
        Expanded(
          child: FutureBuilder<List<ServerFileObject>>(
            future: future,
            builder: (context, snapshot) {
              if (future == null ||
                  snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return AppEmptyState(
                  icon: Icons.folder_off_outlined,
                  title: 'No se pudieron cargar los archivos',
                  message: snapshot.error.toString(),
                  action: ShadButton.outline(
                    onPressed: _reload,
                    child: const Text('Reintentar'),
                  ),
                );
              }

              final files = snapshot.data ?? const <ServerFileObject>[];
              if (files.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.folder_open_outlined,
                  title: 'Carpeta vacia',
                  message: 'No hay archivos para mostrar en este path.',
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                itemCount: files.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  return AppSurface(
                    padding: EdgeInsets.zero,
                    child: ServerFileRow(
                      file: files[index],
                      onOpenDirectory: _openDirectory,
                      onAction: _handleFileAction,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _reload() {
    setState(() {
      _filesFuture = widget.runTask(
        (active) => widget.service.listFiles(
          active,
          widget.serverIdentifier,
          directory: _path,
        ),
      );
    });
  }

  void _openPath(String path) {
    setState(() {
      _path = normalizeServerDirectory(path);
      _error = null;
    });
    _reload();
  }

  void _openDirectory(ServerFileObject file) {
    _openPath(joinServerPath(_path, file.name));
  }

  Future<void> _handleGlobalAction(ServerFileGlobalAction action) async {
    switch (action) {
      case ServerFileGlobalAction.createFolder:
        final name = await _promptForText(
          title: 'Nueva carpeta',
          label: 'Nombre de carpeta',
        );
        if (name == null) return;
        await _runAction(
          (active) => widget.service.createFolder(
            active,
            widget.serverIdentifier,
            root: _path,
            name: name,
          ),
        );
      case ServerFileGlobalAction.createFile:
        final name = await _promptForText(
          title: 'Nuevo archivo',
          label: 'Nombre de archivo',
        );
        if (name == null) return;
        await _runAction(
          (active) => widget.service.createFile(
            active,
            widget.serverIdentifier,
            directory: _path,
            name: name,
          ),
        );
      case ServerFileGlobalAction.uploadFile:
        await _uploadFiles();
    }
  }

  Future<void> _handleFileAction(
    ServerFileObject file,
    ServerFileAction action,
  ) async {
    switch (action) {
      case ServerFileAction.rename:
        final name = await _promptForText(
          title: 'Renombrar',
          label: 'Nuevo nombre',
          initialValue: file.name,
        );
        if (name == null) return;
        await _runAction(
          (active) => widget.service.renameFile(
            active,
            widget.serverIdentifier,
            root: _path,
            from: file.name,
            to: name,
          ),
        );
      case ServerFileAction.move:
        final destination = await _promptForText(
          title: 'Mover',
          label: 'Path destino',
          initialValue: _path,
        );
        if (destination == null) return;
        await _runAction(
          (active) => widget.service.moveFile(
            active,
            widget.serverIdentifier,
            root: _path,
            from: file.name,
            destination: destination,
          ),
        );
      case ServerFileAction.archive:
        await _runAction(
          (active) => widget.service.archiveFiles(
            active,
            widget.serverIdentifier,
            root: _path,
            files: <String>[file.name],
          ),
        );
      case ServerFileAction.decompress:
        await _runAction(
          (active) => widget.service.decompressFile(
            active,
            widget.serverIdentifier,
            root: _path,
            file: file.name,
          ),
        );
      case ServerFileAction.delete:
        final confirmed = await _confirmDelete(file);
        if (!confirmed) return;
        await _runAction(
          (active) => widget.service.deleteFiles(
            active,
            widget.serverIdentifier,
            root: _path,
            files: <String>[file.name],
          ),
        );
    }
  }

  Future<void> _uploadFiles() async {
    final result = await FilePicker.pickFiles(
      allowMultiple: true,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final files = result.files
        .map(
          (file) => ServerUploadFile(
            name: file.name,
            path: file.path,
            bytes: file.bytes,
          ),
        )
        .toList(growable: false);

    await _runAction(
      (active) => widget.service.uploadFiles(
        active,
        widget.serverIdentifier,
        directory: _path,
        files: files,
      ),
    );
  }

  Future<void> _runAction(
    Future<void> Function(ActiveAccount active) action,
  ) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.runTask((active) => action(active));
      _reload();
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _promptForText({
    required String title,
    required String label,
    String initialValue = '',
  }) async {
    final controller = TextEditingController(text: initialValue);
    try {
      return await showShadDialog<String>(
        context: context,
        builder: (context) => ShadDialog(
          title: Text(title),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(label),
              const SizedBox(height: 8),
              ShadInput(controller: controller, autofocus: true),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  ShadButton.outline(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 8),
                  ShadButton(
                    onPressed: () {
                      final value = controller.text.trim();
                      Navigator.of(context).pop(value.isEmpty ? null : value);
                    },
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<bool> _confirmDelete(ServerFileObject file) async {
    final first = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: const Text('Eliminar archivo'),
        description: Text('Vas a eliminar "${file.name}".'),
        actions: <Widget>[
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (first != true) return false;
    if (!mounted) return false;

    final second = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: const Text('Confirmar eliminacion'),
        description: Text(
          '"${file.name}" se eliminara permanentemente del servidor.',
        ),
        actions: <Widget>[
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    return second == true;
  }
}

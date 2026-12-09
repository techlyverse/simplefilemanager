import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../data/enums.dart';
import '../../helper/app_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../model/file_item_model.dart';
import '../dialogs/confirm_delete_dialog.dart';
import '../dialogs/conflict_dialog.dart';
import '../dialogs/name_input_dialog.dart';
import '../dialogs/properties_dialog.dart';

class FileUiActions {
  const FileUiActions._();

  static final AppController _controller = AppController();

  static void showMessage(BuildContext context, String message,
      {bool isError = false}) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static Future<void> createFolder(BuildContext context) async {
    if (_controller.currentDirectory.value == null) return;
    final l10n = AppLocalizations.of(context)!;
    final name = await showNameInputDialog(
      context,
      title: l10n.createFolder,
      hintText: l10n.folderName,
      confirmLabel: l10n.create,
    );
    if (name == null || !context.mounted) return;

    try {
      await _controller.createFolder(name);
      if (context.mounted) showMessage(context, 'Folder "$name" created');
    } catch (e) {
      if (context.mounted) {
        showMessage(context, _cleanError(e), isError: true);
      }
    }
  }

  static Future<void> createFile(BuildContext context) async {
    if (_controller.currentDirectory.value == null) return;
    final name = await showNameInputDialog(
      context,
      title: 'Create File',
      hintText: 'File Name (e.g. notes.txt)',
      confirmLabel: 'Create',
    );
    if (name == null || !context.mounted) return;

    try {
      await _controller.createFile(name);
      if (context.mounted) showMessage(context, 'File "$name" created');
    } catch (e) {
      if (context.mounted) {
        showMessage(context, _cleanError(e), isError: true);
      }
    }
  }

  static Future<void> renameItem(
    BuildContext context,
    FileItemModel item,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final newName = await showNameInputDialog(
      context,
      title: l10n.rename,
      hintText: 'Enter new name',
      confirmLabel: l10n.rename,
      initialValue: item.name,
      selectWithoutExtension: !item.isDirectory,
    );
    if (newName == null || newName == item.name || !context.mounted) return;

    try {
      await _controller.renameItem(item, newName);
      if (context.mounted) showMessage(context, 'Renamed to "$newName"');
    } catch (e) {
      if (context.mounted) {
        showMessage(context, _cleanError(e), isError: true);
      }
    }
  }

  static Future<void> deletePaths(
    BuildContext context,
    List<String> paths,
  ) async {
    if (paths.isEmpty) return;
    final confirmed = await showConfirmDeleteDialog(context, paths: paths);
    if (!confirmed || !context.mounted) return;

    final result = await _controller.deletePaths(paths);
    if (!context.mounted) return;

    if (result.hasErrors) {
      showMessage(
        context,
        'Deleted ${result.successCount}, failed ${result.errors.length}: ${result.errors.first}',
        isError: true,
      );
    } else {
      showMessage(
        context,
        result.successCount == 1
            ? 'Item deleted'
            : '${result.successCount} items deleted',
      );
    }
  }

  static Future<void> pasteHere(BuildContext context) async {
    if (_controller.currentDirectory.value == null || !_controller.hasClipboard) {
      return;
    }

    ConflictResolution resolution = ConflictResolution.keepBoth;
    if (await _controller.hasPasteConflict()) {
      if (!context.mounted) return;
      final chosen = await showConflictDialog(context);
      if (chosen == null) return;
      resolution = chosen;
    }

    if (!context.mounted) return;
    final wasCut = _controller.clipboardMode == ClipboardMode.cut;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(strokeWidth: 2.5),
              const SizedBox(width: 20),
              Text(wasCut ? 'Moving items...' : 'Copying items...'),
            ],
          ),
        ),
      ),
    );

    final result = await _controller.pasteToCurrentDirectory(
      conflictResolution: resolution,
    );

    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      if (result.hasErrors) {
        showMessage(
          context,
          'Completed ${result.successCount}, errors: ${result.errors.first}',
          isError: true,
        );
      } else {
        final verb = wasCut ? 'Moved' : 'Copied';
        showMessage(
          context,
          '$verb ${result.successCount} item(s)'
          '${result.skippedCount > 0 ? ' (${result.skippedCount} skipped)' : ''}',
        );
      }
    }
  }

  static Future<void> showItemContextMenu(
    BuildContext context,
    FileItemModel item,
    Offset globalPosition,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromLTWH(globalPosition.dx, globalPosition.dy, 0, 0),
      Offset.zero & overlay.size,
    );

    final action = await showMenu<String>(
      context: context,
      position: position,
      items: [
        PopupMenuItem(
          value: 'open',
          child: _MenuRow(
            icon: item.isDirectory ? Icons.folder_open : Icons.open_in_new,
            label: 'Open',
          ),
        ),
        PopupMenuItem(
          value: 'select',
          child: _MenuRow(
            icon: _controller.isSelected(item.path)
                ? Icons.deselect
                : Icons.check_box_outlined,
            label: _controller.isSelected(item.path) ? 'Deselect' : 'Select',
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'copy',
          child: _MenuRow(icon: Icons.copy, label: l10n.copy),
        ),
        PopupMenuItem(
          value: 'cut',
          child: _MenuRow(icon: Icons.cut, label: l10n.cut),
        ),
        PopupMenuItem(
          value: 'rename',
          child: _MenuRow(
            icon: Icons.drive_file_rename_outline,
            label: l10n.rename,
          ),
        ),
        PopupMenuItem(
          value: 'copy_path',
          child: const _MenuRow(icon: Icons.link, label: 'Copy path'),
        ),
        PopupMenuItem(
          value: 'info',
          child: _MenuRow(icon: Icons.info_outline, label: l10n.info),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: _MenuRow(
            icon: Icons.delete_outline,
            label: l10n.delete,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      ],
    );

    if (action == null || !context.mounted) return;

    switch (action) {
      case 'open':
        await _controller.onTapItem(item);
      case 'select':
        _controller.toggleSelection(item.path);
      case 'copy':
        _controller.copyPaths([item.path]);
        showMessage(context, 'Copied "${item.name}" to clipboard');
      case 'cut':
        _controller.cutPaths([item.path]);
        showMessage(context, 'Cut "${item.name}" to clipboard');
      case 'rename':
        await renameItem(context, item);
      case 'copy_path':
        await Clipboard.setData(ClipboardData(text: item.path));
        if (context.mounted) showMessage(context, 'Path copied to clipboard');
      case 'info':
        await showPropertiesDialog(context, item);
      case 'delete':
        await deletePaths(context, [item.path]);
    }
  }

  static String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});
  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: color)),
      ],
    );
  }
}

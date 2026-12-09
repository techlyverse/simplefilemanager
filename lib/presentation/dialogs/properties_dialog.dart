import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../helper/file_utils.dart';
import '../../model/file_item_model.dart';
import '../../model/folder_properties_model.dart';
import '../../services/file_operations_service.dart';
import '../components/entity/entity_icon.dart';

Future<void> showPropertiesDialog(BuildContext context, FileItemModel item) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _PropertiesDialog(item: item),
  );
}

class _PropertiesDialog extends StatefulWidget {
  const _PropertiesDialog({required this.item});
  final FileItemModel item;

  @override
  State<_PropertiesDialog> createState() => _PropertiesDialogState();
}

class _PropertiesDialogState extends State<_PropertiesDialog> {
  Future<FolderPropertiesModel>? _folderStatsFuture;

  @override
  void initState() {
    super.initState();
    if (widget.item.isDirectory) {
      _folderStatsFuture = FileOperationsService.calculateFolderProperties(
        Directory(widget.item.path),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Row(
        children: [
          SizedBox(width: 36, height: 36, child: EntityIcon(item)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoRow(
                label: 'Type',
                value: item.isDirectory
                    ? 'Folder'
                    : (item.extension.isEmpty
                        ? 'File'
                        : '${item.extension.substring(1).toUpperCase()} File'),
              ),
              const Divider(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 96,
                    child: Text(
                      'Location',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: SelectableText(item.path),
                  ),
                  IconButton(
                    tooltip: 'Copy path',
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: item.path));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Path copied to clipboard')),
                      );
                    },
                  ),
                ],
              ),
              const Divider(height: 16),
              if (!item.isDirectory)
                _InfoRow(
                  label: 'Size',
                  value:
                      '${FileUtils.formatBytes(item.size)} (${item.size} bytes)',
                )
              else
                FutureBuilder<FolderPropertiesModel>(
                  future: _folderStatsFuture,
                  builder: (_, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const _InfoRow(
                        label: 'Size',
                        value: 'Calculating...',
                      );
                    }
                    final data = snap.data;
                    if (data == null) {
                      return const _InfoRow(label: 'Size', value: 'Unavailable');
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoRow(
                          label: 'Size',
                          value: FileUtils.formatBytes(data.totalBytes),
                        ),
                        const SizedBox(height: 8),
                        _InfoRow(
                          label: 'Contains',
                          value:
                              '${data.fileCount} files, ${data.folderCount} folders',
                        ),
                      ],
                    );
                  },
                ),
              const Divider(height: 16),
              _InfoRow(
                label: 'Modified',
                value: FileUtils.formatDate(item.modified),
              ),
              const SizedBox(height: 8),
              _InfoRow(
                label: 'Accessed',
                value: FileUtils.formatDate(item.accessed),
              ),
              const SizedBox(height: 8),
              _InfoRow(label: 'Permissions', value: item.modeString),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: SelectableText(value)),
      ],
    );
  }
}

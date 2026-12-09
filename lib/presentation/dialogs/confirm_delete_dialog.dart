import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

Future<bool> showConfirmDeleteDialog(
  BuildContext context, {
  required List<String> paths,
}) async {
  final count = paths.length;
  final message = count == 1
      ? 'Are you sure you want to permanently delete "${p.basename(paths.first)}"?'
      : 'Are you sure you want to permanently delete $count selected items?';

  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Confirm Delete'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
            foregroundColor: Theme.of(ctx).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}

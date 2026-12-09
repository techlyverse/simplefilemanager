import 'package:material_ui/material_ui.dart';
import '../../data/enums.dart';

Future<ConflictResolution?> showConflictDialog(BuildContext context) {
  return showDialog<ConflictResolution>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Item Already Exists'),
      content: const Text(
        'One or more items already exist in the destination folder. How would you like to proceed?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, ConflictResolution.skip),
          child: const Text('Skip Existing'),
        ),
        OutlinedButton(
          onPressed: () => Navigator.pop(ctx, ConflictResolution.keepBoth),
          child: const Text('Keep Both'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, ConflictResolution.replace),
          child: const Text('Replace'),
        ),
      ],
    ),
  );
}

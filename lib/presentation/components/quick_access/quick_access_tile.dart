import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../data/extensions/context_extension.dart';
import '../../../helper/app_controller.dart';
import '../../../model/quick_access_model.dart';

class QuickAccessTile extends StatelessWidget {
  const QuickAccessTile({super.key, required this.quickAccessModel});
  final QuickAccessModel quickAccessModel;

  @override
  Widget build(BuildContext context) {
    final controller = AppController();
    final colorScheme = context.colorScheme;

    return ValueListenableBuilder<Directory?>(
      valueListenable: controller.currentDirectory,
      builder: (context, currentDir, _) {
        final isActive = currentDir != null &&
            p.equals(currentDir.path, quickAccessModel.directory.path);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
          child: OutlinedButton(
            onPressed: () {
              controller.openDirectory(quickAccessModel.directory);
            },
            style: OutlinedButton.styleFrom(
              elevation: 0,
              alignment: Alignment.centerLeft,
              foregroundColor: isActive
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
              backgroundColor: isActive
                  ? colorScheme.primaryContainer.withValues(alpha: 0.7)
                  : colorScheme.surfaceContainerLowest,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              side: BorderSide(
                color: isActive
                    ? colorScheme.primary.withValues(alpha: 0.5)
                    : colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Row(
              children: [
                Image.asset(
                  quickAccessModel.image,
                  height: context.layoutType.name == 'mobile' ? 32 : 26,
                ),
                const SizedBox(width: 14),
                Flexible(
                  child: Text(
                    _getLocalizedTitle(context, quickAccessModel.title),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getLocalizedTitle(BuildContext context, String title) {
    final localizations = context.localization;
    switch (title) {
      case 'Downloads':
        return localizations.downloads;
      case 'Documents':
        return localizations.documents;
      case 'Videos':
        return localizations.videos;
      case 'Music':
        return localizations.music;
      case 'Images':
        return localizations.images;
      default:
        return title;
    }
  }
}

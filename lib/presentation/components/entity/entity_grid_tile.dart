import 'package:material_ui/material_ui.dart';

import '../../../data/enums.dart';
import '../../../data/extensions/context_extension.dart';
import '../../../helper/app_controller.dart';
import '../../../model/file_item_model.dart';
import '../../actions/file_ui_actions.dart';
import 'entity_icon.dart';

class EntityGridTile extends StatelessWidget {
  const EntityGridTile({super.key, required this.item});
  final FileItemModel item;

  static final AppController _controller = AppController();

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return ValueListenableBuilder<Set<String>>(
      valueListenable: _controller.selectedPaths,
      builder: (context, selectedSet, _) {
        final isSelected = selectedSet.contains(item.path);

        return ValueListenableBuilder<List<String>>(
          valueListenable: _controller.clipboardPaths,
          builder: (context, clipPaths, _) {
            final isCut = _controller.clipboardMode == ClipboardMode.cut &&
                clipPaths.contains(item.path);

            return Opacity(
              opacity: isCut ? 0.5 : 1.0,
              child: GestureDetector(
                onSecondaryTapDown: (details) {
                  FileUiActions.showItemContextMenu(
                    context,
                    item,
                    details.globalPosition,
                  );
                },
                child: Material(
                  color: isSelected
                      ? colorScheme.primaryContainer.withValues(alpha: 0.65)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _controller.onTapItem(item),
                    onLongPress: () => _controller.onLongPressItem(item),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Stack(
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Center(
                                  child: EntityIcon(item, size: 54),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.name,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          if (isSelected)
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Icon(
                                Icons.check_circle,
                                size: 18,
                                color: colorScheme.primary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../data/enums.dart';
import '../../../data/extensions/context_extension.dart';
import '../../../helper/app_controller.dart';
import '../../../helper/file_utils.dart';
import '../../../model/file_item_model.dart';
import '../../actions/file_ui_actions.dart';
import 'entity_icon.dart';

class EntityListTile extends StatelessWidget {
  const EntityListTile({super.key, required this.item});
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: ListTile(
                    selected: isSelected,
                    selectedTileColor: colorScheme.primaryContainer.withValues(
                      alpha: 0.6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onTap: () => _controller.onTapItem(item),
                    onLongPress: () => _controller.onLongPressItem(item),
                    leading: SizedBox(
                      width: 40,
                      height: 40,
                      child: EntityIcon(item, size: 36),
                    ),
                    title: Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      item.isDirectory
                          ? FileUtils.formatDate(item.modified)
                          : '${FileUtils.formatBytes(item.size)} • ${FileUtils.formatDate(item.modified)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: _controller.isSelectionMode
                        ? Checkbox(
                            value: isSelected,
                            onChanged: (_) =>
                                _controller.toggleSelection(item.path),
                          )
                        : Builder(
                            builder: (btnContext) {
                              return IconButton(
                                icon: const Icon(Icons.more_vert, size: 20),
                                tooltip: 'More actions',
                                onPressed: () {
                                  final box =
                                      btnContext.findRenderObject() as RenderBox;
                                  final offset = box.localToGlobal(
                                    Offset(0, box.size.height),
                                  );
                                  FileUiActions.showItemContextMenu(
                                    context,
                                    item,
                                    offset,
                                  );
                                },
                              );
                            },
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

import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../data/enums.dart';
import '../../data/extensions/context_extension.dart';
import '../../helper/app_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../actions/file_ui_actions.dart';
import '../dialogs/properties_dialog.dart';
import '../dialogs/settings_dialog.dart';
import 'breadcrumb/bread_crumb_bar.dart';

class ToolBar extends StatelessWidget implements PreferredSizeWidget {
  const ToolBar({super.key, required this.directory});
  final Directory? directory;

  static final AppController _controller = AppController();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: _controller.selectedPaths,
      builder: (context, selectedSet, _) {
        if (selectedSet.isNotEmpty) {
          return _buildSelectionBar(context, selectedSet);
        }
        return _buildNormalBar(context);
      },
    );
  }

  AppBar _buildNormalBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewType = context.layoutType;
    final inDirectory = directory != null;

    return AppBar(
      leading: inDirectory
          ? IconButton(
              tooltip: 'Back',
              onPressed: () => _controller.goBack(),
              icon: const Icon(Icons.arrow_back),
            )
          : null,
      titleSpacing: viewType == LayoutType.desktop ? 4 : null,
      title: ValueListenableBuilder<bool>(
        valueListenable: _controller.isSearchOpen,
        builder: (context, searchOpen, _) {
          if (searchOpen && inDirectory) {
            return _SearchField();
          }
          if (viewType == LayoutType.desktop && inDirectory) {
            return Row(
              children: [
                IconButton(
                  tooltip: 'Forward',
                  onPressed:
                      _controller.canGoForward ? _controller.goForward : null,
                  icon: const Icon(Icons.arrow_forward),
                ),
                IconButton(
                  tooltip: 'Up',
                  onPressed: _controller.navigateUp,
                  icon: const Icon(Icons.arrow_upward),
                ),
                IconButton(
                  tooltip: 'Refresh (F5)',
                  onPressed: _controller.refreshCurrentDirectory,
                  icon: const Icon(Icons.refresh),
                ),
                const SizedBox(width: 4),
                Expanded(child: BreadCrumbBar(directory: directory)),
              ],
            );
          }

          final String titleText;
          if (!inDirectory) {
            titleText = l10n.appTitle;
          } else {
            final base = p.basename(directory!.path);
            titleText = base.isNotEmpty ? base : directory!.path;
          }
          return Text(
            titleText,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          );
        },
      ),
      actions: [
        if (inDirectory) ...[
          ValueListenableBuilder<bool>(
            valueListenable: _controller.isSearchOpen,
            builder: (_, searchOpen, _) {
              return IconButton(
                tooltip: searchOpen ? 'Close search' : 'Search (Ctrl+F)',
                onPressed: _controller.toggleSearch,
                icon: Icon(searchOpen ? Icons.search_off : Icons.search),
              );
            },
          ),
          ValueListenableBuilder<List<String>>(
            valueListenable: _controller.clipboardPaths,
            builder: (context, clipPaths, _) {
              if (clipPaths.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: '${l10n.paste} (${clipPaths.length})',
                onPressed: () => FileUiActions.pasteHere(context),
                icon: Badge.count(
                  count: clipPaths.length,
                  child: const Icon(Icons.paste),
                ),
              );
            },
          ),
          if (viewType != LayoutType.mobile)
            PopupMenuButton<String>(
              tooltip: 'New',
              icon: const Icon(Icons.add),
              onSelected: (value) {
                if (value == 'folder') {
                  FileUiActions.createFolder(context);
                } else if (value == 'file') {
                  FileUiActions.createFile(context);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'folder',
                  child: Row(
                    children: [
                      const Icon(Icons.create_new_folder_outlined, size: 20),
                      const SizedBox(width: 12),
                      Text(l10n.createFolder),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'file',
                  child: Row(
                    children: [
                      Icon(Icons.note_add_outlined, size: 20),
                      SizedBox(width: 12),
                      Text('Create File'),
                    ],
                  ),
                ),
              ],
            ),
          _SortMenuButton(),
        ] else ...[
          IconButton(
            tooltip: 'Refresh drives',
            onPressed: _controller.refreshStorageVolumes,
            icon: const Icon(Icons.refresh),
          ),
        ],
        ValueListenableBuilder<bool>(
          valueListenable: _controller.showGridView,
          builder: (_, showGrid, _) {
            return IconButton(
              tooltip: showGrid ? 'List view' : 'Grid view',
              onPressed: _controller.toggleEntityViewType,
              icon: Icon(
                showGrid ? Icons.format_list_bulleted : Icons.grid_view,
              ),
            );
          },
        ),
        IconButton(
          tooltip: l10n.settings,
          onPressed: () => showSettingsDialog(context),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    );
  }

  AppBar _buildSelectionBar(BuildContext context, Set<String> selectedSet) {
    final l10n = AppLocalizations.of(context)!;
    final count = selectedSet.length;
    final singleItem = count == 1 && _controller.selectedItems.isNotEmpty
        ? _controller.selectedItems.first
        : null;

    return AppBar(
      leading: IconButton(
        tooltip: 'Clear selection (Esc)',
        icon: const Icon(Icons.close),
        onPressed: _controller.clearSelection,
      ),
      title: Text(
        '$count selected',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      actions: [
        IconButton(
          tooltip: 'Select All (Ctrl+A)',
          icon: const Icon(Icons.select_all),
          onPressed: _controller.selectAll,
        ),
        IconButton(
          tooltip: '${l10n.cut} (Ctrl+X)',
          icon: const Icon(Icons.cut),
          onPressed: () {
            _controller.cutSelected();
            FileUiActions.showMessage(context, 'Cut $count item(s) to clipboard');
          },
        ),
        IconButton(
          tooltip: '${l10n.copy} (Ctrl+C)',
          icon: const Icon(Icons.copy),
          onPressed: () {
            _controller.copySelected();
            FileUiActions.showMessage(
              context,
              'Copied $count item(s) to clipboard',
            );
          },
        ),
        if (singleItem != null)
          IconButton(
            tooltip: '${l10n.rename} (F2)',
            icon: const Icon(Icons.drive_file_rename_outline),
            onPressed: () => FileUiActions.renameItem(context, singleItem),
          ),
        if (singleItem != null)
          IconButton(
            tooltip: l10n.info,
            icon: const Icon(Icons.info_outline),
            onPressed: () => showPropertiesDialog(context, singleItem),
          ),
        IconButton(
          tooltip: '${l10n.delete} (Del)',
          icon: Icon(
            Icons.delete_outline,
            color: Theme.of(context).colorScheme.error,
          ),
          onPressed: () =>
              FileUiActions.deletePaths(context, selectedSet.toList()),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _SearchField extends StatefulWidget {
  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final TextEditingController _textController = TextEditingController();
  final AppController _controller = AppController();

  @override
  void initState() {
    super.initState();
    _textController.text = _controller.searchQuery.value;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _textController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search files & folders...',
              border: InputBorder.none,
              isDense: true,
              suffixIcon: _textController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _textController.clear();
                        _controller.setSearchQuery('');
                        setState(() {});
                      },
                    )
                  : null,
            ),
            onChanged: (val) {
              _controller.setSearchQuery(val);
              setState(() {});
            },
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: _controller.recursiveSearch,
          builder: (_, isRecursive, _) {
            return FilterChip(
              label: const Text('Subfolders', style: TextStyle(fontSize: 11)),
              selected: isRecursive,
              visualDensity: VisualDensity.compact,
              onSelected: (_) => _controller.toggleRecursiveSearch(),
            );
          },
        ),
      ],
    );
  }
}

class _SortMenuButton extends StatelessWidget {
  final AppController _controller = AppController();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SortField>(
      valueListenable: _controller.sortField,
      builder: (context, activeField, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: _controller.sortAscending,
          builder: (context, ascending, _) {
            return PopupMenuButton<SortField>(
              tooltip: 'Sort by',
              icon: const Icon(Icons.sort),
              onSelected: (field) => _controller.setSort(field),
              itemBuilder: (_) => [
                _buildSortItem(SortField.name, 'Name', activeField, ascending),
                _buildSortItem(
                  SortField.modified,
                  'Date modified',
                  activeField,
                  ascending,
                ),
                _buildSortItem(SortField.size, 'Size', activeField, ascending),
                _buildSortItem(SortField.type, 'Type', activeField, ascending),
              ],
            );
          },
        );
      },
    );
  }

  PopupMenuItem<SortField> _buildSortItem(
    SortField field,
    String label,
    SortField activeField,
    bool ascending,
  ) {
    final isSelected = field == activeField;
    return PopupMenuItem<SortField>(
      value: field,
      child: Row(
        children: [
          Icon(
            isSelected
                ? (ascending ? Icons.arrow_upward : Icons.arrow_downward)
                : Icons.check,
            size: 18,
            color: isSelected ? null : Colors.transparent,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

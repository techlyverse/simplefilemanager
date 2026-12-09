import 'dart:async';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

import '../data/enums.dart';
import '../data/extensions/context_extension.dart';
import '../helper/app_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../model/file_item_model.dart';
import '../services/directory_listing_service.dart';
import 'actions/file_ui_actions.dart';
import 'components/breadcrumb/bread_crumb_bar.dart';
import 'components/entity/entity_grid_tile.dart';
import 'components/entity/entity_list_tile.dart';

class DirectoryPage extends StatefulWidget {
  const DirectoryPage({super.key, required this.dir});
  final Directory dir;

  @override
  State<DirectoryPage> createState() => _DirectoryPageState();
}

class _DirectoryPageState extends State<DirectoryPage> {
  final AppController _controller = AppController();
  late final Listenable _reloadTrigger;
  late Future<List<FileItemModel>> _future;
  Timer? _searchDebounce;
  String _lastSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _lastSearchQuery = _controller.searchQuery.value;
    _reloadTrigger = Listenable.merge([
      _controller.directoryRevision,
      _controller.sortField,
      _controller.sortAscending,
      _controller.showHidden,
      _controller.recursiveSearch,
    ]);
    _reloadTrigger.addListener(_triggerReload);
    _controller.searchQuery.addListener(_onSearchChanged);
    _future = _loadItems();
  }

  @override
  void didUpdateWidget(covariant DirectoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dir.path != widget.dir.path) {
      _future = _loadItems();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _reloadTrigger.removeListener(_triggerReload);
    _controller.searchQuery.removeListener(_onSearchChanged);
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _controller.searchQuery.value;
    if (query == _lastSearchQuery) return;
    _lastSearchQuery = query;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 220), () {
      if (mounted) _triggerReload();
    });
  }

  void _triggerReload() {
    if (!mounted) return;
    setState(() {
      _future = _loadItems();
    });
  }

  Future<List<FileItemModel>> _loadItems() async {
    final query = _controller.searchQuery.value;
    final showHidden = _controller.showHidden.value;

    final List<FileItemModel> items;
    if (query.trim().isNotEmpty && _controller.recursiveSearch.value) {
      items = await DirectoryListingService.searchRecursive(
        widget.dir,
        query: query,
        showHidden: showHidden,
      );
    } else {
      items = await DirectoryListingService.listDirectory(
        widget.dir,
        sortField: _controller.sortField.value,
        ascending: _controller.sortAscending.value,
        showHidden: showHidden,
        searchQuery: query,
      );
    }
    _controller.currentItems = items;
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: ValueListenableBuilder<List<String>>(
        valueListenable: _controller.clipboardPaths,
        builder: (context, clipPaths, _) {
          return SpeedDial(
            icon: Icons.add,
            activeIcon: Icons.close,
            spacing: 8,
            spaceBetweenChildren: 6,
            children: [
              SpeedDialChild(
                child: const Icon(Icons.create_new_folder_outlined),
                label: l10n.createFolder,
                onTap: () => FileUiActions.createFolder(context),
              ),
              SpeedDialChild(
                child: const Icon(Icons.note_add_outlined),
                label: 'Create File',
                onTap: () => FileUiActions.createFile(context),
              ),
              if (clipPaths.isNotEmpty)
                SpeedDialChild(
                  child: const Icon(Icons.paste),
                  label: '${l10n.paste} (${clipPaths.length})',
                  onTap: () => FileUiActions.pasteHere(context),
                ),
            ],
          );
        },
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onSecondaryTapDown: (details) =>
            _showDirectoryContextMenu(context, details.globalPosition),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (context.layoutType != LayoutType.desktop)
              BreadCrumbBar(directory: widget.dir),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    return FutureBuilder<List<FileItemModel>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(strokeWidth: 2.5),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 56,
                    color: context.colorScheme.error,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Unable to access this folder',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _controller.goBack(),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Go Back'),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: _triggerReload,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        final items = snapshot.data ?? const <FileItemModel>[];
        if (items.isEmpty) {
          final isSearching = _controller.searchQuery.value.trim().isNotEmpty;
          return RefreshIndicator(
            onRefresh: () async => _triggerReload(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.22),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/folder_empty.png',
                        width: 72,
                        height: 72,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isSearching
                            ? 'No matching files or folders'
                            : 'This folder is empty',
                        style: TextStyle(
                          fontSize: 15,
                          color: context.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _triggerReload(),
          child: ValueListenableBuilder<bool>(
            valueListenable: _controller.showGridView,
            builder: (context, isGrid, _) {
              return Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: isGrid
                          ? _buildGrid(items)
                          : _buildList(items),
                    ),
                  ),
                  _StatusBar(items: items),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildGrid(List<FileItemModel> items) {
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: context.layoutType == LayoutType.mobile ? 105 : 130,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.9,
      ),
      itemCount: items.length,
      itemBuilder: (_, index) {
        final item = items[index];
        return EntityGridTile(key: ValueKey(item.path), item: item);
      },
    );
  }

  Widget _buildList(List<FileItemModel> items) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (_, index) {
        final item = items[index];
        return EntityListTile(key: ValueKey(item.path), item: item);
      },
    );
  }

  Future<void> _showDirectoryContextMenu(
    BuildContext context,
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
          value: 'new_folder',
          child: Row(
            children: [
              const Icon(Icons.create_new_folder_outlined, size: 18),
              const SizedBox(width: 12),
              Text(l10n.createFolder),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'new_file',
          child: Row(
            children: [
              Icon(Icons.note_add_outlined, size: 18),
              SizedBox(width: 12),
              Text('Create File'),
            ],
          ),
        ),
        if (_controller.hasClipboard)
          PopupMenuItem(
            value: 'paste',
            child: Row(
              children: [
                const Icon(Icons.paste, size: 18),
                const SizedBox(width: 12),
                Text('${l10n.paste} (${_controller.clipboardPaths.value.length})'),
              ],
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'select_all',
          child: Row(
            children: [
              Icon(Icons.select_all, size: 18),
              SizedBox(width: 12),
              Text('Select All'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'refresh',
          child: Row(
            children: [
              Icon(Icons.refresh, size: 18),
              SizedBox(width: 12),
              Text('Refresh'),
            ],
          ),
        ),
      ],
    );

    if (action == null || !context.mounted) return;
    switch (action) {
      case 'new_folder':
        await FileUiActions.createFolder(context);
      case 'new_file':
        await FileUiActions.createFile(context);
      case 'paste':
        await FileUiActions.pasteHere(context);
      case 'select_all':
        _controller.selectAll();
      case 'refresh':
        _triggerReload();
    }
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.items});
  final List<FileItemModel> items;

  @override
  Widget build(BuildContext context) {
    final folderCount = items.where((e) => e.isDirectory).length;
    final fileCount = items.length - folderCount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: context.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: ValueListenableBuilder<Set<String>>(
        valueListenable: AppController().selectedPaths,
        builder: (_, selected, _) {
          final selText =
              selected.isNotEmpty ? ' • ${selected.length} selected' : '';
          return Text(
            '${items.length} items ($folderCount folders, $fileCount files)$selText',
            style: TextStyle(
              fontSize: 12,
              color: context.colorScheme.onSurfaceVariant,
            ),
          );
        },
      ),
    );
  }
}

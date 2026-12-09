import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/enums.dart';
import '../model/file_item_model.dart';
import '../model/storage_volume_model.dart';
import '../preferences/preferences.dart';
import '../services/file_operations_service.dart';
import 'directory_helper.dart';

class AppController {
  AppController._();
  static final AppController _instance = AppController._();
  factory AppController() => _instance;

  bool _initialized = false;
  late Directory cacheDir;

  // Storage roots / drives
  final ValueNotifier<List<StorageVolumeModel>> storageVolumes = ValueNotifier(
    [],
  );
  List<Directory> get rootDirs =>
      storageVolumes.value.map((v) => v.directory).toList();

  // Navigation state
  final ValueNotifier<Directory?> currentDirectory = ValueNotifier(null);
  final List<Directory?> _backStack = [];
  final List<Directory?> _forwardStack = [];

  bool get canGoBack => _backStack.isNotEmpty || currentDirectory.value != null;
  bool get canGoForward => _forwardStack.isNotEmpty;

  // Directory contents & refresh trigger
  final ValueNotifier<int> directoryRevision = ValueNotifier(0);
  List<FileItemModel> currentItems = [];

  // Selection state
  final ValueNotifier<Set<String>> selectedPaths = ValueNotifier({});
  int get selectedCount => selectedPaths.value.length;
  bool get isSelectionMode => selectedPaths.value.isNotEmpty;

  // Clipboard state
  final ValueNotifier<List<String>> clipboardPaths = ValueNotifier([]);
  ClipboardMode clipboardMode = ClipboardMode.copy;
  bool get hasClipboard => clipboardPaths.value.isNotEmpty;

  // View, sort, search, hidden, theme, language
  final ValueNotifier<bool> showGridView = ValueNotifier(true);
  final ValueNotifier<SortField> sortField = ValueNotifier(SortField.name);
  final ValueNotifier<bool> sortAscending = ValueNotifier(true);
  final ValueNotifier<bool> showHidden = ValueNotifier(false);
  final ValueNotifier<bool> isSearchOpen = ValueNotifier(false);
  final ValueNotifier<String> searchQuery = ValueNotifier('');
  final ValueNotifier<bool> recursiveSearch = ValueNotifier(false);
  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);
  final ValueNotifier<Locale?> locale = ValueNotifier(null);

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    showGridView.value = Preferences.getViewType();
    sortField.value = Preferences.getSortField();
    sortAscending.value = Preferences.getSortAscending();
    showHidden.value = Preferences.getShowHidden();
    themeMode.value = Preferences.getThemeMode();

    final String? savedLanguage = Preferences.getLanguage();
    if (savedLanguage != null) {
      locale.value = Locale(savedLanguage);
    }

    cacheDir = await getApplicationCacheDirectory();
    await refreshStorageVolumes();
  }

  Future<void> refreshStorageVolumes() async {
    storageVolumes.value = await DirectoryHelper().getStorageVolumes();
  }

  void openDirectory(Directory dir, {bool recordHistory = true}) {
    final normalizedTarget = p.normalize(dir.path);
    final current = currentDirectory.value;
    if (current != null && p.equals(current.path, normalizedTarget)) {
      refreshCurrentDirectory();
      return;
    }

    if (recordHistory) {
      _backStack.add(current);
      _forwardStack.clear();
    }

    clearSelection();
    if (isSearchOpen.value) {
      searchQuery.value = '';
      isSearchOpen.value = false;
      recursiveSearch.value = false;
    }
    currentDirectory.value = Directory(normalizedTarget);
  }

  void goHome({bool recordHistory = true}) {
    if (currentDirectory.value == null) return;
    if (recordHistory) {
      _backStack.add(currentDirectory.value);
      _forwardStack.clear();
    }
    clearSelection();
    searchQuery.value = '';
    isSearchOpen.value = false;
    recursiveSearch.value = false;
    currentDirectory.value = null;
  }

  Future<void> goBack() async {
    clearSelection();
    if (_backStack.isNotEmpty) {
      _forwardStack.add(currentDirectory.value);
      final previous = _backStack.removeLast();
      currentDirectory.value = previous;
      return;
    }
    await navigateUp();
  }

  void goForward() {
    if (_forwardStack.isEmpty) return;
    clearSelection();
    _backStack.add(currentDirectory.value);
    final next = _forwardStack.removeLast();
    currentDirectory.value = next;
  }

  Future<void> navigateUp() async {
    clearSelection();
    final current = currentDirectory.value;
    if (current == null) return;

    final isRootVolume = storageVolumes.value.any(
      (v) => p.equals(v.directory.path, current.path),
    );
    if (isRootVolume) {
      goHome();
      return;
    }

    final parent = current.parent;
    if (p.equals(parent.path, current.path) || !(await parent.exists())) {
      goHome();
    } else {
      openDirectory(parent);
    }
  }

  void refreshCurrentDirectory() {
    if (currentDirectory.value == null) {
      refreshStorageVolumes();
    } else {
      directoryRevision.value++;
    }
  }

  // Selection actions
  bool isSelected(String path) => selectedPaths.value.contains(path);

  void toggleSelection(String path) {
    final next = Set<String>.from(selectedPaths.value);
    if (!next.remove(path)) {
      next.add(path);
    }
    selectedPaths.value = next;
  }

  void selectOnly(String path) {
    selectedPaths.value = {path};
  }

  void selectAll() {
    selectedPaths.value = currentItems.map((e) => e.path).toSet();
  }

  void clearSelection() {
    if (selectedPaths.value.isNotEmpty) {
      selectedPaths.value = {};
    }
  }

  List<FileItemModel> get selectedItems {
    final selected = selectedPaths.value;
    return currentItems.where((e) => selected.contains(e.path)).toList();
  }

  Future<void> onTapItem(FileItemModel item) async {
    if (isSelectionMode) {
      toggleSelection(item.path);
    } else if (item.isDirectory) {
      openDirectory(Directory(item.path));
    } else {
      await OpenFile.open(item.path);
    }
  }

  void onLongPressItem(FileItemModel item) {
    toggleSelection(item.path);
  }

  // Clipboard actions
  void copyPaths(List<String> paths) {
    if (paths.isEmpty) return;
    clipboardMode = ClipboardMode.copy;
    clipboardPaths.value = List<String>.unmodifiable(paths);
    clearSelection();
  }

  void cutPaths(List<String> paths) {
    if (paths.isEmpty) return;
    clipboardMode = ClipboardMode.cut;
    clipboardPaths.value = List<String>.unmodifiable(paths);
    clearSelection();
  }

  void copySelected() => copyPaths(selectedPaths.value.toList());
  void cutSelected() => cutPaths(selectedPaths.value.toList());

  void clearClipboard() {
    clipboardPaths.value = [];
  }

  Future<bool> hasPasteConflict() async {
    final dir = currentDirectory.value;
    if (dir == null || clipboardPaths.value.isEmpty) return false;
    return await FileOperationsService.hasAnyConflict(clipboardPaths.value, dir);
  }

  Future<TransferResult> pasteToCurrentDirectory({
    ConflictResolution conflictResolution = ConflictResolution.keepBoth,
  }) async {
    final dir = currentDirectory.value;
    if (dir == null || clipboardPaths.value.isEmpty) {
      return const TransferResult(successCount: 0, skippedCount: 0, errors: []);
    }

    final isCut = clipboardMode == ClipboardMode.cut;
    final result = await FileOperationsService.transferEntities(
      sourcePaths: clipboardPaths.value,
      destinationDir: dir,
      isCut: isCut,
      conflictResolution: conflictResolution,
    );

    if (isCut && result.successCount > 0) {
      clearClipboard();
    }
    refreshCurrentDirectory();
    return result;
  }

  // CRUD actions
  Future<void> createFolder(String folderName) async {
    final current = currentDirectory.value;
    if (current == null) return;
    await FileOperationsService.createFolder(current, folderName);
    refreshCurrentDirectory();
  }

  Future<void> createFile(String fileName) async {
    final current = currentDirectory.value;
    if (current == null) return;
    await FileOperationsService.createFile(current, fileName);
    refreshCurrentDirectory();
  }

  Future<void> renameItem(FileItemModel item, String newName) async {
    final renamed = await FileOperationsService.rename(item.entity, newName);
    if (selectedPaths.value.contains(item.path)) {
      final next = Set<String>.from(selectedPaths.value);
      next.remove(item.path);
      next.add(renamed.path);
      selectedPaths.value = next;
    }
    refreshCurrentDirectory();
  }

  Future<TransferResult> deletePaths(List<String> paths) async {
    final result = await FileOperationsService.deleteEntities(paths);
    final next = Set<String>.from(selectedPaths.value)..removeAll(paths);
    selectedPaths.value = next;
    refreshCurrentDirectory();
    return result;
  }

  // View / Sort / Search / Settings
  void toggleEntityViewType() {
    showGridView.value = !showGridView.value;
    Preferences.setViewType(showGridView.value);
  }

  void setSort(SortField field, {bool? ascending}) {
    if (ascending != null) {
      sortAscending.value = ascending;
    } else if (sortField.value == field) {
      sortAscending.value = !sortAscending.value;
    } else {
      sortField.value = field;
      sortAscending.value = true;
    }
    Preferences.setSortField(sortField.value);
    Preferences.setSortAscending(sortAscending.value);
  }

  void toggleShowHidden() {
    showHidden.value = !showHidden.value;
    Preferences.setShowHidden(showHidden.value);
  }

  void toggleSearch() {
    isSearchOpen.value = !isSearchOpen.value;
    if (!isSearchOpen.value) {
      searchQuery.value = '';
      recursiveSearch.value = false;
    }
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void toggleRecursiveSearch() {
    recursiveSearch.value = !recursiveSearch.value;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    await Preferences.setThemeMode(mode);
  }

  Future<void> changeLanguage(Locale? newLocale) async {
    locale.value = newLocale;
    if (newLocale == null) {
      await Preferences.clearLanguage();
    } else {
      await Preferences.setLanguage(newLocale.languageCode);
    }
  }
}

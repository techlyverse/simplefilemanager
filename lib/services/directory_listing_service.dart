import 'dart:io';
import 'dart:isolate';

import '../data/enums.dart';
import '../model/file_item_model.dart';

class DirectoryListingService {
  const DirectoryListingService._();

  /// Lists, filters, and sorts directory contents inside a background isolate
  /// so large directories remain fast and never drop UI frames.
  static Future<List<FileItemModel>> listDirectory(
    Directory dir, {
    required SortField sortField,
    required bool ascending,
    required bool showHidden,
    String searchQuery = '',
  }) async {
    final path = dir.path;
    final query = searchQuery.trim().toLowerCase();

    return Isolate.run(() {
      final targetDir = Directory(path);
      final rawEntities = targetDir.listSync(followLinks: false);
      final items = <FileItemModel>[];

      for (final entity in rawEntities) {
        try {
          final item = FileItemModel.fromEntitySync(entity);
          if (!showHidden && item.isHidden) continue;
          if (!showHidden && _isWindowsSystemEntry(item.name)) continue;
          if (query.isNotEmpty && !item.name.toLowerCase().contains(query)) {
            continue;
          }
          items.add(item);
        } catch (_) {
          // Skip entries we don't have permission to stat (e.g. locked OS files)
        }
      }

      sortItems(items, sortField: sortField, ascending: ascending);
      return items;
    });
  }

  /// Performs a recursive search inside [dir] in a background isolate.
  static Future<List<FileItemModel>> searchRecursive(
    Directory dir, {
    required String query,
    required bool showHidden,
    int maxResults = 250,
  }) async {
    final path = dir.path;
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return [];

    return Isolate.run(() {
      final results = <FileItemModel>[];
      final queue = <Directory>[Directory(path)];

      while (queue.isNotEmpty && results.length < maxResults) {
        final current = queue.removeAt(0);
        List<FileSystemEntity> entries;
        try {
          entries = current.listSync(followLinks: false);
        } catch (_) {
          continue;
        }

        for (final entity in entries) {
          if (results.length >= maxResults) break;
          try {
            final item = FileItemModel.fromEntitySync(entity);
            if (!showHidden && (item.isHidden || _isWindowsSystemEntry(item.name))) {
              continue;
            }
            if (item.name.toLowerCase().contains(normalizedQuery)) {
              results.add(item);
            }
            if (item.isDirectory) {
              queue.add(Directory(item.path));
            }
          } catch (_) {}
        }
      }

      sortItems(results, sortField: SortField.name, ascending: true);
      return results;
    });
  }

  static void sortItems(
    List<FileItemModel> items, {
    required SortField sortField,
    required bool ascending,
  }) {
    items.sort((a, b) {
      // Directories always stay grouped before files
      if (a.isDirectory && !b.isDirectory) return -1;
      if (!a.isDirectory && b.isDirectory) return 1;

      int comparison;
      switch (sortField) {
        case SortField.name:
          comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case SortField.size:
          comparison = a.size.compareTo(b.size);
        case SortField.modified:
          comparison = a.modified.compareTo(b.modified);
        case SortField.type:
          comparison = a.extension.compareTo(b.extension);
          if (comparison == 0) {
            comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
          }
      }

      if (comparison == 0) {
        comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
      return ascending ? comparison : -comparison;
    });
  }

  static bool _isWindowsSystemEntry(String name) {
    if (!Platform.isWindows) return false;
    final lower = name.toLowerCase();
    return lower == r'$recycle.bin' ||
        lower == 'system volume information' ||
        lower == 'pagefile.sys' ||
        lower == 'hiberfil.sys' ||
        lower == 'swapfile.sys' ||
        lower == 'dumpstack.log.tmp';
  }
}

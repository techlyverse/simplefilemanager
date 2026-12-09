import 'dart:io';
import 'dart:isolate';
import 'package:path/path.dart' as p;

import '../data/enums.dart';
import '../helper/file_utils.dart';
import '../model/folder_properties_model.dart';

class TransferResult {
  const TransferResult({
    required this.successCount,
    required this.skippedCount,
    required this.errors,
  });

  final int successCount;
  final int skippedCount;
  final List<String> errors;

  bool get hasErrors => errors.isNotEmpty;
}

class FileOperationsService {
  const FileOperationsService._();

  static Future<Directory> createFolder(Directory parentDir, String name) async {
    final trimmed = name.trim();
    final validationError = FileUtils.validateName(trimmed);
    if (validationError != null) {
      throw Exception(validationError);
    }

    final newPath = p.join(parentDir.path, trimmed);
    final type = await FileSystemEntity.type(newPath, followLinks: false);
    if (type != FileSystemEntityType.notFound) {
      throw Exception('A file or folder named "$trimmed" already exists.');
    }

    return await Directory(newPath).create();
  }

  static Future<File> createFile(Directory parentDir, String name) async {
    final trimmed = name.trim();
    final validationError = FileUtils.validateName(trimmed);
    if (validationError != null) {
      throw Exception(validationError);
    }

    final newPath = p.join(parentDir.path, trimmed);
    final type = await FileSystemEntity.type(newPath, followLinks: false);
    if (type != FileSystemEntityType.notFound) {
      throw Exception('A file or folder named "$trimmed" already exists.');
    }

    return await File(newPath).create();
  }

  static Future<FileSystemEntity> rename(
    FileSystemEntity entity,
    String newName,
  ) async {
    final trimmed = newName.trim();
    final validationError = FileUtils.validateName(trimmed);
    if (validationError != null) {
      throw Exception(validationError);
    }

    final currentName = p.basename(entity.path);
    if (trimmed == currentName) return entity;

    final newPath = p.join(entity.parent.path, trimmed);
    // Allow case-only renames on case-insensitive filesystems (e.g. Windows/macOS)
    final isSameCaseInsensitive =
        trimmed.toLowerCase() == currentName.toLowerCase() &&
        (Platform.isWindows || Platform.isMacOS);

    if (!isSameCaseInsensitive &&
        await FileSystemEntity.type(newPath, followLinks: false) !=
            FileSystemEntityType.notFound) {
      throw Exception('An item named "$trimmed" already exists.');
    }

    if (isSameCaseInsensitive) {
      final tempPath = p.join(
        entity.parent.path,
        '__rename_tmp_${DateTime.now().microsecondsSinceEpoch}_$trimmed',
      );
      final tempEntity = await entity.rename(tempPath);
      return await tempEntity.rename(newPath);
    }

    return await entity.rename(newPath);
  }

  static Future<TransferResult> deleteEntities(List<String> paths) async {
    int successCount = 0;
    final errors = <String>[];

    for (final path in paths) {
      try {
        final type = await FileSystemEntity.type(path, followLinks: false);
        if (type == FileSystemEntityType.directory) {
          await Directory(path).delete(recursive: true);
          successCount++;
        } else if (type == FileSystemEntityType.file ||
            type == FileSystemEntityType.link) {
          await File(path).delete();
          successCount++;
        }
      } catch (e) {
        errors.add('${p.basename(path)}: $e');
      }
    }

    return TransferResult(
      successCount: successCount,
      skippedCount: 0,
      errors: errors,
    );
  }

  static Future<bool> hasAnyConflict(
    List<String> sourcePaths,
    Directory destinationDir,
  ) async {
    for (final sourcePath in sourcePaths) {
      final targetPath = p.join(destinationDir.path, p.basename(sourcePath));
      if (p.equals(sourcePath, targetPath)) continue;
      final type = await FileSystemEntity.type(targetPath, followLinks: false);
      if (type != FileSystemEntityType.notFound) {
        return true;
      }
    }
    return false;
  }

  /// Copies or moves [sourcePaths] into [destinationDir] inside a background isolate.
  /// Handles cross-drive moves (recursive copy + delete), self-nesting checks,
  /// and name collision strategies.
  static Future<TransferResult> transferEntities({
    required List<String> sourcePaths,
    required Directory destinationDir,
    required bool isCut,
    required ConflictResolution conflictResolution,
  }) async {
    final destPath = destinationDir.path;
    final resolutionIndex = conflictResolution.index;

    return Isolate.run(() {
      final resolution = ConflictResolution.values[resolutionIndex];
      int successCount = 0;
      int skippedCount = 0;
      final errors = <String>[];

      for (final sourcePath in sourcePaths) {
        final baseName = p.basename(sourcePath);
        try {
          final sourceType =
              FileSystemEntity.typeSync(sourcePath, followLinks: false);
          if (sourceType == FileSystemEntityType.notFound) {
            errors.add('$baseName: Source no longer exists');
            continue;
          }

          if (sourceType == FileSystemEntityType.directory &&
              FileUtils.isSameOrSubPath(sourcePath, destPath)) {
            errors.add('$baseName: Cannot copy/move a folder into itself');
            continue;
          }

          String targetPath = p.join(destPath, baseName);

          // Moving onto the exact same path is a no-op
          if (isCut && p.equals(sourcePath, targetPath)) {
            skippedCount++;
            continue;
          }

          final targetType =
              FileSystemEntity.typeSync(targetPath, followLinks: false);
          if (targetType != FileSystemEntityType.notFound) {
            switch (resolution) {
              case ConflictResolution.skip:
                skippedCount++;
                continue;
              case ConflictResolution.keepBoth:
                targetPath = _generateUniquePathSync(
                  destPath,
                  baseName,
                  isDirectory: sourceType == FileSystemEntityType.directory,
                );
              case ConflictResolution.replace:
                if (!p.equals(sourcePath, targetPath)) {
                  if (targetType == FileSystemEntityType.directory) {
                    Directory(targetPath).deleteSync(recursive: true);
                  } else {
                    File(targetPath).deleteSync();
                  }
                }
            }
          }

          if (isCut) {
            _moveEntitySync(sourcePath, targetPath, sourceType);
          } else {
            _copyEntitySync(sourcePath, targetPath, sourceType);
          }
          successCount++;
        } catch (e) {
          errors.add('$baseName: $e');
        }
      }

      return TransferResult(
        successCount: successCount,
        skippedCount: skippedCount,
        errors: errors,
      );
    });
  }

  /// Calculates total byte size, file count, and subfolder count for [dir]
  /// asynchronously inside a background isolate.
  static Future<FolderPropertiesModel> calculateFolderProperties(
    Directory dir,
  ) async {
    final rootPath = dir.path;
    return Isolate.run(() {
      int totalBytes = 0;
      int fileCount = 0;
      int folderCount = 0;
      final queue = <Directory>[Directory(rootPath)];

      while (queue.isNotEmpty) {
        final current = queue.removeAt(0);
        List<FileSystemEntity> entries;
        try {
          entries = current.listSync(followLinks: false);
        } catch (_) {
          continue;
        }

        for (final entry in entries) {
          try {
            final stat = entry.statSync();
            if (stat.type == FileSystemEntityType.directory) {
              folderCount++;
              queue.add(Directory(entry.path));
            } else if (stat.type == FileSystemEntityType.file) {
              fileCount++;
              totalBytes += stat.size;
            }
          } catch (_) {}
        }
      }

      return FolderPropertiesModel(
        totalBytes: totalBytes,
        fileCount: fileCount,
        folderCount: folderCount,
      );
    });
  }

  static void _moveEntitySync(
    String sourcePath,
    String targetPath,
    FileSystemEntityType sourceType,
  ) {
    try {
      if (sourceType == FileSystemEntityType.directory) {
        Directory(sourcePath).renameSync(targetPath);
      } else {
        File(sourcePath).renameSync(targetPath);
      }
    } on FileSystemException {
      // Cross-device/cross-drive move fallback: copy then delete source
      _copyEntitySync(sourcePath, targetPath, sourceType);
      if (sourceType == FileSystemEntityType.directory) {
        Directory(sourcePath).deleteSync(recursive: true);
      } else {
        File(sourcePath).deleteSync();
      }
    }
  }

  static void _copyEntitySync(
    String sourcePath,
    String targetPath,
    FileSystemEntityType sourceType,
  ) {
    if (sourceType == FileSystemEntityType.directory) {
      Directory(targetPath).createSync(recursive: true);
      final entries = Directory(sourcePath).listSync(followLinks: false);
      for (final entry in entries) {
        final entryType =
            FileSystemEntity.typeSync(entry.path, followLinks: false);
        final childTarget = p.join(targetPath, p.basename(entry.path));
        _copyEntitySync(entry.path, childTarget, entryType);
      }
    } else if (sourceType == FileSystemEntityType.file) {
      File(sourcePath).copySync(targetPath);
    }
  }

  static String _generateUniquePathSync(
    String destDir,
    String baseName, {
    required bool isDirectory,
  }) {
    final nameWithoutExt =
        isDirectory ? baseName : p.basenameWithoutExtension(baseName);
    final ext = isDirectory ? '' : p.extension(baseName);

    int counter = 1;
    while (true) {
      final candidateName = '$nameWithoutExt ($counter)$ext';
      final candidatePath = p.join(destDir, candidateName);
      if (FileSystemEntity.typeSync(candidatePath, followLinks: false) ==
          FileSystemEntityType.notFound) {
        return candidatePath;
      }
      counter++;
    }
  }
}

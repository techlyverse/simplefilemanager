import 'dart:io';
import 'package:path/path.dart' as p;
import '../data/enums.dart';
import '../data/extensions/filesystementity_extension.dart';

class FileItemModel {
  FileItemModel({
    required this.entity,
    required this.name,
    required this.extension,
    required this.isDirectory,
    required this.size,
    required this.modified,
    required this.accessed,
    required this.changed,
    required this.modeString,
    required this.isHidden,
    required this.entityType,
  });

  final FileSystemEntity entity;
  final String name;
  final String extension;
  final bool isDirectory;
  final int size;
  final DateTime modified;
  final DateTime accessed;
  final DateTime changed;
  final String modeString;
  final bool isHidden;
  final EntityType entityType;

  String get path => entity.path;

  factory FileItemModel.fromEntitySync(FileSystemEntity entity) {
    final stat = entity.statSync();
    final isDir = stat.type == FileSystemEntityType.directory || entity is Directory;
    final baseName = p.basename(entity.path);
    final ext = isDir ? '' : p.extension(entity.path).toLowerCase();

    return FileItemModel(
      entity: isDir ? Directory(entity.path) : File(entity.path),
      name: baseName.isNotEmpty ? baseName : entity.path,
      extension: ext,
      isDirectory: isDir,
      size: stat.size,
      modified: stat.modified,
      accessed: stat.accessed,
      changed: stat.changed,
      modeString: stat.modeString(),
      isHidden: baseName.startsWith('.'),
      entityType: entity.fileType,
    );
  }
}

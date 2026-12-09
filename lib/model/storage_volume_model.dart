import 'dart:io';
import '../data/enums.dart';

class StorageVolumeModel {
  const StorageVolumeModel({
    required this.directory,
    required this.name,
    required this.kind,
    this.label,
    this.totalBytes,
    this.freeBytes,
  });

  final Directory directory;
  final String name;
  final String? label;
  final DriveKind kind;
  final int? totalBytes;
  final int? freeBytes;

  int? get usedBytes => (totalBytes != null && freeBytes != null)
      ? (totalBytes! - freeBytes!).clamp(0, totalBytes!)
      : null;

  double? get usedRatio =>
      (totalBytes != null && totalBytes! > 0 && usedBytes != null)
          ? (usedBytes! / totalBytes!).clamp(0.0, 1.0)
          : null;
}

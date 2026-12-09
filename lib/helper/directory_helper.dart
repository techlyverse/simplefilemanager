import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/enums.dart';
import '../model/storage_volume_model.dart';

class DirectoryHelper {
  DirectoryHelper._();
  static final _instance = DirectoryHelper._();
  factory DirectoryHelper() => _instance;

  Future<List<Directory>> getRootDirectories() async {
    final volumes = await getStorageVolumes();
    return volumes.map((v) => v.directory).toList();
  }

  Future<List<StorageVolumeModel>> getStorageVolumes() async {
    try {
      if (Platform.isAndroid) {
        return await _getAndroidVolumes();
      } else if (Platform.isIOS) {
        return await _getIOSVolumes();
      } else if (Platform.isLinux) {
        return await _getLinuxVolumes();
      } else if (Platform.isMacOS) {
        return await _getMacOSVolumes();
      } else if (Platform.isWindows) {
        return await _getWindowsVolumes();
      } else {
        throw Exception('OS not supported');
      }
    } catch (_) {
      return [
        StorageVolumeModel(
          directory: Directory.systemTemp,
          name: 'Temp Storage',
          kind: DriveKind.internal,
        ),
      ];
    }
  }
}

Future<List<StorageVolumeModel>> _getAndroidVolumes() async {
  final extDirs = await getExternalStorageDirectories();
  if (extDirs == null || extDirs.isEmpty) {
    return [
      StorageVolumeModel(
        directory: Directory('/storage/emulated/0'),
        name: 'Internal Storage',
        kind: DriveKind.internal,
      ),
    ];
  }

  final seen = <String>{};
  final volumes = <StorageVolumeModel>[];
  for (final dir in extDirs) {
    final rootPath = dir.path.split('/Android').first;
    if (!seen.add(rootPath)) continue;
    final isSd = rootPath.split('/').last != '0';
    volumes.add(
      StorageVolumeModel(
        directory: Directory(rootPath),
        name: isSd ? 'SD Card (${p.basename(rootPath)})' : 'Internal Storage',
        kind: isSd ? DriveKind.sdCard : DriveKind.internal,
      ),
    );
  }
  return volumes;
}

Future<List<StorageVolumeModel>> _getIOSVolumes() async {
  final docsDir = await getApplicationDocumentsDirectory();
  return [
    StorageVolumeModel(
      directory: docsDir,
      name: 'On My iPhone',
      kind: DriveKind.internal,
    ),
  ];
}

Future<List<StorageVolumeModel>> _getLinuxVolumes() async {
  final volumes = <StorageVolumeModel>[];
  final seen = <String>{};

  final home = Platform.environment['HOME'];
  if (home != null && await Directory(home).exists()) {
    seen.add(home);
    volumes.add(
      StorageVolumeModel(
        directory: Directory(home),
        name: 'Home',
        label: p.basename(home),
        kind: DriveKind.internal,
      ),
    );
  }

  seen.add('/');
  final rootDiskSpace = await _queryUnixDiskSpace('/');
  volumes.add(
    StorageVolumeModel(
      directory: Directory('/'),
      name: 'File System',
      label: '/',
      kind: DriveKind.systemRoot,
      totalBytes: rootDiskSpace?.$1,
      freeBytes: rootDiskSpace?.$2,
    ),
  );

  final user = Platform.environment['USER'];
  final mediaRoots = <String>[
    if (user != null) '/media/$user',
    if (user != null) '/run/media/$user',
    '/mnt',
  ];

  for (final mediaRoot in mediaRoots) {
    final dir = Directory(mediaRoot);
    try {
      if (await dir.exists()) {
        await for (final entity in dir.list(followLinks: false)) {
          if (entity is Directory && seen.add(entity.path)) {
            final space = await _queryUnixDiskSpace(entity.path);
            volumes.add(
              StorageVolumeModel(
                directory: entity,
                name: p.basename(entity.path),
                kind: DriveKind.removable,
                totalBytes: space?.$1,
                freeBytes: space?.$2,
              ),
            );
          }
        }
      }
    } catch (_) {}
  }

  return volumes;
}

Future<List<StorageVolumeModel>> _getMacOSVolumes() async {
  final volumes = <StorageVolumeModel>[];
  final seen = <String>{};

  final home = Platform.environment['HOME'];
  if (home != null && await Directory(home).exists()) {
    seen.add(home);
    volumes.add(
      StorageVolumeModel(
        directory: Directory(home),
        name: 'Home',
        label: p.basename(home),
        kind: DriveKind.internal,
      ),
    );
  }

  final rootSpace = await _queryUnixDiskSpace('/');
  seen.add('/');
  volumes.add(
    StorageVolumeModel(
      directory: Directory('/'),
      name: 'Macintosh HD',
      label: '/',
      kind: DriveKind.systemRoot,
      totalBytes: rootSpace?.$1,
      freeBytes: rootSpace?.$2,
    ),
  );

  final volumesDir = Directory('/Volumes');
  try {
    if (await volumesDir.exists()) {
      await for (final entity in volumesDir.list(followLinks: false)) {
        if (entity is Directory && seen.add(entity.path)) {
          final space = await _queryUnixDiskSpace(entity.path);
          volumes.add(
            StorageVolumeModel(
              directory: entity,
              name: p.basename(entity.path),
              kind: DriveKind.removable,
              totalBytes: space?.$1,
              freeBytes: space?.$2,
            ),
          );
        }
      }
    }
  } catch (_) {}

  return volumes;
}

Future<(int, int)?> _queryUnixDiskSpace(String path) async {
  try {
    final result = await Process.run('df', ['-k', path]);
    if (result.exitCode != 0) return null;
    final lines = (result.stdout as String).trim().split('\n');
    if (lines.length < 2) return null;
    final parts = lines.last.trim().split(RegExp(r'\s+'));
    if (parts.length < 4) return null;
    final totalKb = int.tryParse(parts[1]);
    final availKb = int.tryParse(parts[3]);
    if (totalKb == null || availKb == null) return null;
    return (totalKb * 1024, availKb * 1024);
  } catch (_) {
    return null;
  }
}

const _reservedVolumeNames = {
  'system reserved',
  'recovery',
  'efi',
  'efi system partition',
  'esp',
};

bool _isSystemReservedVolume(String? volumeName) {
  if (volumeName == null) return false;
  return _reservedVolumeNames.contains(volumeName.trim().toLowerCase());
}

DriveKind _mapWindowsDriveType(int driveType) {
  switch (driveType) {
    case 2:
      return DriveKind.removable;
    case 4:
      return DriveKind.network;
    case 5:
      return DriveKind.optical;
    case 6:
      return DriveKind.ram;
    default:
      return DriveKind.fixed;
  }
}

Future<List<StorageVolumeModel>> _getWindowsVolumes() async {
  final volumes = <StorageVolumeModel>[];

  try {
    final result = await Process.run('powershell', [
      '-NoProfile',
      '-NonInteractive',
      '-Command',
      'Get-CimInstance -ClassName Win32_LogicalDisk | Select-Object DeviceID, DriveType, VolumeName, Size, FreeSpace | ConvertTo-Json -Compress',
    ]);

    if (result.exitCode == 0) {
      final output = (result.stdout as String).trim();
      if (output.isNotEmpty) {
        final decoded = jsonDecode(output);
        final List<dynamic> disks = decoded is List ? decoded : [decoded];

        for (final disk in disks) {
          if (disk is! Map<String, dynamic>) continue;
          final deviceId = disk['DeviceID'] as String?;
          final driveType = disk['DriveType'] as int?;
          final volumeName = (disk['VolumeName'] as String?)?.trim();
          final size = disk['Size'];
          final freeSpace = disk['FreeSpace'];

          if (deviceId == null || deviceId.isEmpty) continue;
          if (driveType == null || driveType < 2 || driveType > 6) continue;
          if (size == null || (size is num && size <= 0)) continue;
          if (_isSystemReservedVolume(volumeName)) continue;

          final dir = Directory('$deviceId\\');
          try {
            if (await dir.exists()) {
              final kind = _mapWindowsDriveType(driveType);
              final label = (volumeName != null && volumeName.isNotEmpty)
                  ? volumeName
                  : (kind == DriveKind.removable
                      ? 'Removable Disk'
                      : 'Local Disk');
              volumes.add(
                StorageVolumeModel(
                  directory: dir,
                  name: '$label ($deviceId)',
                  label: label,
                  kind: kind,
                  totalBytes: size is num ? size.toInt() : null,
                  freeBytes: freeSpace is num ? freeSpace.toInt() : null,
                ),
              );
            }
          } catch (_) {}
        }
      }
    }
  } catch (_) {}

  // Fallback: probe A:\ through Z:\ if PowerShell query returned nothing
  if (volumes.isEmpty) {
    final drives = List.generate(26, (i) {
      final letter = String.fromCharCode('A'.codeUnitAt(0) + i);
      return Directory('$letter:\\');
    });

    await Future.wait(
      drives.map((drive) async {
        try {
          if (await drive.exists()) {
            final deviceId = drive.path.substring(0, 2);
            volumes.add(
              StorageVolumeModel(
                directory: drive,
                name: 'Local Disk ($deviceId)',
                kind: DriveKind.fixed,
              ),
            );
          }
        } catch (_) {}
      }),
    );
  }

  volumes.sort((a, b) => a.directory.path.compareTo(b.directory.path));
  return volumes;
}

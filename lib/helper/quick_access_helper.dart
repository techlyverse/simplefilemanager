import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../model/quick_access_model.dart';

class QuickAccessHelper {
  QuickAccessHelper._();
  static final QuickAccessHelper _instance = QuickAccessHelper._();
  factory QuickAccessHelper() => _instance;

  List<QuickAccessModel>? _cachedDirs;

  Future<List<QuickAccessModel>> getDirectories({bool refresh = false}) async {
    if (!refresh && _cachedDirs != null && _cachedDirs!.isNotEmpty) {
      return _cachedDirs!;
    }

    final List<String> paths = await _platformQuickAccessPaths();
    final results = <QuickAccessModel>[];
    final seen = <String>{};

    await Future.wait(
      paths.map((rawPath) async {
        final normalized = p.normalize(rawPath);
        if (!seen.add(normalized.toLowerCase())) return;
        final dir = Directory(normalized);
        try {
          if (await dir.exists()) {
            final model = _createModel(normalized, dir);
            if (model != null) results.add(model);
          }
        } catch (_) {}
      }),
    );

    // Keep consistent display order matching input order
    final orderIndex = <String, int>{
      for (int i = 0; i < paths.length; i++)
        p.normalize(paths[i]).toLowerCase(): i,
    };
    results.sort((a, b) {
      final ia = orderIndex[a.directory.path.toLowerCase()] ?? 999;
      final ib = orderIndex[b.directory.path.toLowerCase()] ?? 999;
      return ia.compareTo(ib);
    });

    _cachedDirs = results;
    return results;
  }

  Future<List<String>> _platformQuickAccessPaths() async {
    if (Platform.isAndroid) {
      return [
        '/storage/emulated/0/Download',
        '/storage/emulated/0/Documents',
        '/storage/emulated/0/Movies',
        '/storage/emulated/0/Music',
        '/storage/emulated/0/DCIM',
      ];
    } else if (Platform.isLinux) {
      final home = Platform.environment['HOME'] ?? '/home';
      return [
        p.join(home, 'Downloads'),
        p.join(home, 'Documents'),
        p.join(home, 'Pictures'),
        p.join(home, 'Videos'),
        p.join(home, 'Music'),
      ];
    } else if (Platform.isWindows) {
      final user = Platform.environment['USERPROFILE'] ?? r'C:\Users\Public';
      return [
        p.join(user, 'Downloads'),
        p.join(user, 'Documents'),
        p.join(user, 'Pictures'),
        p.join(user, 'Videos'),
        p.join(user, 'Music'),
      ];
    } else if (Platform.isMacOS) {
      final home = Platform.environment['HOME'] ?? '/Users';
      return [
        p.join(home, 'Downloads'),
        p.join(home, 'Documents'),
        p.join(home, 'Pictures'),
        p.join(home, 'Movies'),
        p.join(home, 'Music'),
      ];
    } else if (Platform.isIOS) {
      final docs = await getApplicationDocumentsDirectory();
      return [docs.path];
    }
    return [];
  }

  static QuickAccessModel? _createModel(String path, Directory dir) {
    final lowerPath = p.basename(path).toLowerCase();
    if (lowerPath.contains('download')) {
      return QuickAccessModel(
        image: 'assets/downloads.png',
        title: 'Downloads',
        directory: dir,
      );
    } else if (lowerPath.contains('document')) {
      return QuickAccessModel(
        image: 'assets/documents.png',
        title: 'Documents',
        directory: dir,
      );
    } else if (lowerPath.contains('movie') || lowerPath.contains('video')) {
      return QuickAccessModel(
        image: 'assets/videos.png',
        title: 'Videos',
        directory: dir,
      );
    } else if (lowerPath.contains('music')) {
      return QuickAccessModel(
        image: 'assets/music.png',
        title: 'Music',
        directory: dir,
      );
    } else if (lowerPath.contains('dcim') ||
        lowerPath.contains('picture') ||
        lowerPath.contains('image')) {
      return QuickAccessModel(
        image: 'assets/image.png',
        title: 'Images',
        directory: dir,
      );
    }
    return null;
  }
}

import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import 'app_controller.dart';

class ThumbnailHelper {
  const ThumbnailHelper._();

  static const int _maxConcurrentTasks = 3;
  static const int _maxMemoryCacheEntries = 300;
  static int _activeTasks = 0;
  static final Queue<Completer<void>> _waitQueue = Queue<Completer<void>>();
  static final LinkedHashMap<String, String> _memoryCache = LinkedHashMap();

  /// Fetches a cached thumbnail or generates one in a bounded background worker pool.
  static Future<String?> fetchOrCreateThumbnail(
    String filePath, {
    DateTime? modified,
  }) async {
    final String cacheKey =
        '$filePath|${modified?.millisecondsSinceEpoch ?? 0}';
    final cached = _memoryCache[cacheKey];
    if (cached != null) {
      // Refresh LRU order
      _memoryCache.remove(cacheKey);
      _memoryCache[cacheKey] = cached;
      return cached;
    }

    final String thumbPath = await _getThumbnailPath(filePath, modified: modified);
    if (await File(thumbPath).exists()) {
      _putInMemoryCache(cacheKey, thumbPath);
      return thumbPath;
    }

    await _acquireSlot();
    try {
      // Re-check disk after acquiring slot
      if (await File(thumbPath).exists()) {
        _putInMemoryCache(cacheKey, thumbPath);
        return thumbPath;
      }

      final args = {'imagePath': filePath, 'thumbPath': thumbPath};
      final result = await compute(_generateThumbnail, args);
      if (result != null) {
        _putInMemoryCache(cacheKey, result);
      }
      return result;
    } finally {
      _releaseSlot();
    }
  }

  static void _putInMemoryCache(String key, String value) {
    if (_memoryCache.length >= _maxMemoryCacheEntries) {
      _memoryCache.remove(_memoryCache.keys.first);
    }
    _memoryCache[key] = value;
  }

  static Future<void> _acquireSlot() async {
    if (_activeTasks < _maxConcurrentTasks) {
      _activeTasks++;
      return;
    }
    final completer = Completer<void>();
    _waitQueue.addLast(completer);
    await completer.future;
  }

  static void _releaseSlot() {
    if (_waitQueue.isNotEmpty) {
      final next = _waitQueue.removeFirst();
      next.complete();
    } else if (_activeTasks > 0) {
      _activeTasks--;
    }
  }

  static Future<String> _getThumbnailPath(
    String filePath, {
    DateTime? modified,
  }) async {
    final String cacheDir = AppController().cacheDir.path;
    final String pathHash = _fnv1aHex(filePath);

    final int modifiedTimestamp;
    if (modified != null) {
      modifiedTimestamp = modified.millisecondsSinceEpoch;
    } else {
      final FileStat fileStat = await File(filePath).stat();
      modifiedTimestamp = fileStat.modified.millisecondsSinceEpoch;
    }

    return p.join(cacheDir, 'thumb_${pathHash}_$modifiedTimestamp.jpg');
  }

  /// Deterministic FNV-1a 64-bit hash so thumbnail cache keys remain stable across launches.
  static String _fnv1aHex(String input) {
    int hash = 0xcbf29ce484222325;
    for (int i = 0; i < input.length; i++) {
      hash ^= input.codeUnitAt(i);
      hash = (hash * 0x100000001b3) & 0x7FFFFFFFFFFFFFFF;
    }
    return hash.toRadixString(16);
  }

  static Future<String?> _generateThumbnail(Map<String, String> args) async {
    try {
      final String imagePath = args['imagePath']!;
      final String thumbPath = args['thumbPath']!;

      final file = File(imagePath);
      final length = await file.length();
      // Guard against decoding huge >40MB raw images into memory for thumbnails
      if (length > 40 * 1024 * 1024) return null;

      final Uint8List bytes = await file.readAsBytes();
      final img.Image? image = img.decodeImage(bytes);
      if (image == null) return null;

      final img.Image thumb = img.copyResize(image, width: 180);
      final Uint8List uint8list = img.encodeJpg(thumb, quality: 75);

      await File(thumbPath).writeAsBytes(uint8list, flush: false);
      return thumbPath;
    } catch (_) {
      return null;
    }
  }
}

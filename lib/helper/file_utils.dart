import 'dart:math';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

class FileUtils {
  const FileUtils._();

  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm');
  static final RegExp _invalidChars = RegExp(r'[<>:"/\\|?*\x00-\x1F]');

  static String formatBytes(int bytes, {int decimals = 2}) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    final int i = (log(bytes) / log(1024)).floor().clamp(0, suffixes.length - 1);
    if (i == 0) return '$bytes B';
    return '${(bytes / pow(1024, i)).toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  static String formatDate(DateTime dateTime) {
    return _dateFormat.format(dateTime.toLocal());
  }

  /// Validates a file or folder name across platforms.
  /// Returns null if valid, otherwise an error message.
  static String? validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty';
    if (trimmed == '.' || trimmed == '..') return 'Invalid name';
    if (_invalidChars.hasMatch(trimmed)) {
      return 'Name contains invalid characters (< > : " / \\ | ? *)';
    }
    if (trimmed.endsWith('.') || trimmed.endsWith(' ')) {
      return 'Name cannot end with a space or dot';
    }
    return null;
  }

  /// Returns true if [candidateChild] is equal to or nested inside [parent].
  static bool isSameOrSubPath(String parent, String candidateChild) {
    final normParent = p.normalize(parent).toLowerCase();
    final normChild = p.normalize(candidateChild).toLowerCase();
    return normParent == normChild || p.isWithin(normParent, normChild);
  }
}

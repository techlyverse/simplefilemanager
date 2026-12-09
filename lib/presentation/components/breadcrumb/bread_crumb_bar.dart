import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../data/extensions/context_extension.dart';
import '../../../helper/app_controller.dart';

class _CrumbEntry {
  const _CrumbEntry({required this.label, required this.directory});
  final String label;
  final Directory? directory; // null => Home
}

class BreadCrumbBar extends StatelessWidget {
  const BreadCrumbBar({super.key, required this.directory});
  final Directory? directory;

  static final AppController _controller = AppController();

  List<_CrumbEntry> _buildCrumbs(Directory dir) {
    final crumbs = <_CrumbEntry>[
      const _CrumbEntry(label: 'Home', directory: null),
    ];

    final parts = p.split(p.normalize(dir.path));
    if (parts.isEmpty) return crumbs;

    if (Platform.isAndroid && dir.path.startsWith('/storage/emulated/0')) {
      crumbs.add(
        _CrumbEntry(
          label: 'Internal Storage',
          directory: Directory('/storage/emulated/0'),
        ),
      );
      final remainder = p.relative(dir.path, from: '/storage/emulated/0');
      if (remainder != '.' && remainder.isNotEmpty) {
        String running = '/storage/emulated/0';
        for (final seg in p.split(remainder)) {
          running = p.join(running, seg);
          crumbs.add(_CrumbEntry(label: seg, directory: Directory(running)));
        }
      }
      return crumbs;
    }

    String accumulated = '';
    for (int i = 0; i < parts.length; i++) {
      final part = parts[i];
      if (i == 0) {
        accumulated = part;
        final label = (part == '/' || part == r'\')
            ? 'Root (/)'
            : part.replaceAll(r'\', '');
        crumbs.add(_CrumbEntry(label: label, directory: Directory(accumulated)));
      } else {
        accumulated = p.join(accumulated, part);
        crumbs.add(_CrumbEntry(label: part, directory: Directory(accumulated)));
      }
    }
    return crumbs;
  }

  @override
  Widget build(BuildContext context) {
    final dir = directory;
    if (dir == null) return const SizedBox.shrink();

    final crumbs = _buildCrumbs(dir);
    final colorScheme = context.colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          for (int i = 0; i < crumbs.length; i++) ...[
            if (i > 0)
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: i == crumbs.length - 1
                  ? null
                  : () {
                      final target = crumbs[i].directory;
                      if (target == null) {
                        _controller.goHome();
                      } else {
                        _controller.openDirectory(target);
                      }
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Text(
                  crumbs[i].label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: i == crumbs.length - 1
                        ? FontWeight.bold
                        : FontWeight.w500,
                    color: i == crumbs.length - 1
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

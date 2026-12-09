import 'dart:io';
import 'package:material_ui/material_ui.dart';

import '../../../data/enums.dart';
import '../../../data/extensions/context_extension.dart';
import '../../../helper/app_controller.dart';
import '../../../helper/quick_access_helper.dart';
import '../../../model/quick_access_model.dart';
import 'quick_access_tile.dart';

class QuickAccess extends StatefulWidget {
  const QuickAccess({super.key});

  @override
  State<QuickAccess> createState() => _QuickAccessState();
}

class _QuickAccessState extends State<QuickAccess> {
  late final Future<List<QuickAccessModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = QuickAccessHelper().getDirectories();
  }

  @override
  Widget build(BuildContext context) {
    final LayoutType layoutType = context.layoutType;

    return FutureBuilder<List<QuickAccessModel>>(
      future: _future,
      builder: (_, snap) {
        final items = snap.data ?? const <QuickAccessModel>[];
        if (layoutType == LayoutType.mobile) {
          if (items.isEmpty) return const SizedBox.shrink();
          return _mobileView(items);
        }
        return _sidebarView(
          context,
          items,
          width: layoutType == LayoutType.tablet ? 175 : 220,
        );
      },
    );
  }

  Widget _mobileView(List<QuickAccessModel> directories) {
    return GridView.builder(
      itemCount: directories.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3.2,
      ),
      itemBuilder: (_, index) {
        return QuickAccessTile(quickAccessModel: directories[index]);
      },
    );
  }

  Widget _sidebarView(
    BuildContext context,
    List<QuickAccessModel> directories, {
    required double width,
  }) {
    final controller = AppController();
    final colorScheme = context.colorScheme;

    return Row(
      children: [
        SizedBox(
          width: width,
          height: double.maxFinite,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<Directory?>(
                  valueListenable: controller.currentDirectory,
                  builder: (context, currentDir, _) {
                    final isHome = currentDir == null;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 3,
                        horizontal: 8,
                      ),
                      child: OutlinedButton(
                        onPressed: () => controller.goHome(),
                        style: OutlinedButton.styleFrom(
                          elevation: 0,
                          alignment: Alignment.centerLeft,
                          foregroundColor: isHome
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurfaceVariant,
                          backgroundColor: isHome
                              ? colorScheme.primaryContainer
                                  .withValues(alpha: 0.7)
                              : colorScheme.surfaceContainerLowest,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          side: BorderSide(
                            color: isHome
                                ? colorScheme.primary.withValues(alpha: 0.5)
                                : colorScheme.outlineVariant
                                    .withValues(alpha: 0.5),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.home_rounded,
                              size: 24,
                              color: isHome
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 14),
                            Flexible(
                              child: Text(
                                context.localization.home,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isHome
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                if (directories.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: Text(
                      'Quick Access',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  ...directories.map(
                    (e) => SizedBox(
                      height: 52,
                      child: QuickAccessTile(quickAccessModel: e),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
      ],
    );
  }
}

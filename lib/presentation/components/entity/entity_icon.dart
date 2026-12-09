import 'dart:io';
import 'package:material_ui/material_ui.dart';

import '../../../data/enums.dart';
import '../../../data/media_icons.dart';
import '../../../helper/thumbnail_helper.dart';
import '../../../model/file_item_model.dart';

class EntityIcon extends StatelessWidget {
  const EntityIcon(this.item, {super.key, this.size});
  final FileItemModel item;
  final double? size;

  @override
  Widget build(BuildContext context) {
    if (item.entityType == EntityType.image && !item.isDirectory) {
      return _thumbnail();
    }
    return _placeholder();
  }

  Widget _placeholder() {
    final asset = item.isDirectory
        ? 'assets/folder.png'
        : mediaIcons[item.extension] ?? 'assets/unknown.png';

    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }

  Widget _thumbnail() {
    return FutureBuilder<String?>(
      future: ThumbnailHelper.fetchOrCreateThumbnail(
        item.path,
        modified: item.modified,
      ),
      builder: (_, snapshot) {
        final thumbPath = snapshot.data;
        if (snapshot.connectionState == ConnectionState.done &&
            thumbPath != null) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.file(
              File(thumbPath),
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: 200,
              errorBuilder: (_, _, _) => _placeholder(),
            ),
          );
        }
        return _placeholder();
      },
    );
  }
}

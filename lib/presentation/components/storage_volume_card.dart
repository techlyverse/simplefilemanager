
import 'package:material_ui/material_ui.dart';

import '../../data/enums.dart';
import '../../data/extensions/context_extension.dart';
import '../../helper/file_utils.dart';
import '../../model/storage_volume_model.dart';

class StorageVolumeCard extends StatelessWidget {
  const StorageVolumeCard({
    super.key,
    required this.volume,
    required this.onTap,
    this.isCompact = false,
  });

  final StorageVolumeModel volume;
  final VoidCallback onTap;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final usedRatio = volume.usedRatio;
    final hasSpace = volume.totalBytes != null && volume.freeBytes != null;

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.all(16),
        foregroundColor: colorScheme.onSurface,
        backgroundColor: colorScheme.surfaceContainerLowest,
        side: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.6)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: isCompact
          ? _buildGridContent(context, colorScheme, usedRatio, hasSpace)
          : _buildListContent(context, colorScheme, usedRatio, hasSpace),
    );
  }

  Widget _buildListContent(
    BuildContext context,
    ColorScheme colorScheme,
    double? usedRatio,
    bool hasSpace,
  ) {
    return Row(
      children: [
        _buildIcon(colorScheme, 40),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      volume.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (volume.kind == DriveKind.removable) ...[
                    const SizedBox(width: 8),
                    _RemovableBadge(colorScheme: colorScheme),
                  ],
                ],
              ),
              if (hasSpace) ...[
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: usedRatio,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
                const SizedBox(height: 4),
                Text(
                  '${FileUtils.formatBytes(volume.freeBytes!)} free of ${FileUtils.formatBytes(volume.totalBytes!)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGridContent(
    BuildContext context,
    ColorScheme colorScheme,
    double? usedRatio,
    bool hasSpace,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildIcon(colorScheme, 38),
            const Spacer(),
            if (volume.kind == DriveKind.removable)
              _RemovableBadge(colorScheme: colorScheme),
          ],
        ),
        const Spacer(),
        Text(
          volume.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        if (hasSpace) ...[
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: usedRatio,
            minHeight: 5,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),
          const SizedBox(height: 4),
          Text(
            '${FileUtils.formatBytes(volume.freeBytes!)} free',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIcon(ColorScheme colorScheme, double size) {
    switch (volume.kind) {
      case DriveKind.sdCard:
        return Image.asset('assets/sd_card.png', width: size, height: size);
      case DriveKind.internal:
        return Image.asset('assets/mobile.png', width: size, height: size);
      case DriveKind.removable:
        return Icon(Icons.usb_rounded, size: size, color: colorScheme.primary);
      case DriveKind.network:
        return Icon(Icons.cloud_queue_rounded,
            size: size, color: colorScheme.secondary);
      case DriveKind.optical:
        return Image.asset('assets/disc.png', width: size, height: size);
      case DriveKind.ram:
        return Icon(Icons.memory_rounded,
            size: size, color: colorScheme.tertiary);
      case DriveKind.fixed:
      case DriveKind.systemRoot:
        return Icon(Icons.storage_rounded,
            size: size, color: colorScheme.primary);
    }
  }
}

class _RemovableBadge extends StatelessWidget {
  const _RemovableBadge({required this.colorScheme});
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'USB',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

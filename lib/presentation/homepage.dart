import 'package:material_ui/material_ui.dart';

import '../data/enums.dart';
import '../data/extensions/context_extension.dart';
import '../helper/app_controller.dart';
import '../model/storage_volume_model.dart';
import 'components/quick_access/quick_access.dart';
import 'components/storage_volume_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  static final AppController _controller = AppController();

  @override
  Widget build(BuildContext context) {
    final layoutType = context.layoutType;
    final colorScheme = context.colorScheme;

    return RefreshIndicator(
      onRefresh: _controller.refreshStorageVolumes,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (layoutType == LayoutType.mobile) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'Quick Access',
                  style: TextStyle(
                    fontSize: 15,
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const QuickAccess(),
              const SizedBox(height: 12),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'Storage Drives',
                style: TextStyle(
                  fontSize: 15,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ValueListenableBuilder<List<StorageVolumeModel>>(
              valueListenable: _controller.storageVolumes,
              builder: (context, volumes, _) {
                if (volumes.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('No storage drives detected.')),
                  );
                }
                return ValueListenableBuilder<bool>(
                  valueListenable: _controller.showGridView,
                  builder: (context, showGrid, _) {
                    return showGrid
                        ? _buildGrid(context, volumes)
                        : _buildList(volumes);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<StorageVolumeModel> volumes) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: volumes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final vol = volumes[index];
        return StorageVolumeCard(
          volume: vol,
          onTap: () => _controller.openDirectory(vol.directory),
        );
      },
    );
  }

  Widget _buildGrid(BuildContext context, List<StorageVolumeModel> volumes) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.45,
      ),
      itemCount: volumes.length,
      itemBuilder: (_, index) {
        final vol = volumes[index];
        return StorageVolumeCard(
          volume: vol,
          isCompact: true,
          onTap: () => _controller.openDirectory(vol.directory),
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../helper/app_controller.dart';
import '../../l10n/generated/app_localizations.dart';

Future<void> showSettingsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => const _SettingsDialog(),
  );
}

class _SettingsDialog extends StatelessWidget {
  const _SettingsDialog();

  @override
  Widget build(BuildContext context) {
    final controller = AppController();
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.settings),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: controller.showHidden,
              builder: (_, showHidden, _) {
                return SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show hidden files'),
                  subtitle: const Text('Display dotfiles and system entries'),
                  value: showHidden,
                  onChanged: (_) => controller.toggleShowHidden(),
                );
              },
            ),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Theme',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<ThemeMode>(
              valueListenable: controller.themeMode,
              builder: (_, mode, _) {
                return SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto, size: 16),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode, size: 16),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode, size: 16),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (set) {
                    controller.setThemeMode(set.first);
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              l10n.selectLanguage,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<Locale?>(
              valueListenable: controller.locale,
              builder: (_, currentLocale, _) {
                final selectedCode = currentLocale?.languageCode ?? 'system';
                return DropdownButtonFormField<String>(
                  initialValue: selectedCode,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'system',
                      child: Text(l10n.systemLanguage),
                    ),
                    const DropdownMenuItem(value: 'en', child: Text('English')),
                    const DropdownMenuItem(value: 'es', child: Text('Español')),
                    const DropdownMenuItem(value: 'fr', child: Text('Français')),
                    const DropdownMenuItem(value: 'de', child: Text('Deutsch')),
                    const DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                    const DropdownMenuItem(value: 'ar', child: Text('العربية')),
                  ],
                  onChanged: (val) {
                    if (val == null || val == 'system') {
                      controller.changeLanguage(null);
                    } else {
                      controller.changeLanguage(Locale(val));
                    }
                  },
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}

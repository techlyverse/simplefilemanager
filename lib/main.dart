import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import 'helper/app_controller.dart';
import 'l10n/generated/app_localizations.dart';
import 'preferences/preferences.dart';
import 'presentation/main_screen.dart';
import 'theme/dark_theme.dart';
import 'theme/light_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Preferences.initPreferences();
  if (Platform.isAndroid) {
    await _requestStoragePermission();
  }
  await AppController().init();
  runApp(const MyApp());
}

Future<void> _requestStoragePermission() async {
  if (await Permission.manageExternalStorage.isGranted ||
      await Permission.storage.isGranted) {
    return;
  }
  final status1 = await Permission.manageExternalStorage.request();
  final status2 = await Permission.storage.request();
  if (status2.isPermanentlyDenied || status1.isPermanentlyDenied) {
    await openAppSettings();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppController();

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: controller.themeMode,
      builder: (_, mode, _) {
        return ValueListenableBuilder<Locale?>(
          valueListenable: controller.locale,
          builder: (context, selectedLocale, _) {
            final resolvedLocale =
                selectedLocale != null &&
                    AppLocalizations.supportedLocales.any(
                      (l) => l.languageCode == selectedLocale.languageCode,
                    )
                ? selectedLocale
                : null;

            return MaterialApp(
              theme: lightTheme,
              darkTheme: darkTheme,
              themeMode: mode,
              debugShowCheckedModeBanner: false,
              home: const MainScreen(),
              locale: resolvedLocale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            );
          },
        );
      },
    );
  }
}

import 'package:filemanager/data/constants.dart';
import 'package:filemanager/l10n/generated/app_localizations.dart';
import 'package:filemanager/l10n/generated/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';

import '../enums.dart';

extension ContextExtension on BuildContext {
  ///
  double get width => MediaQuery.of(this).size.width;

  ///
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  ///
  AppLocalizations get localization => AppLocalizations.of(this) ?? AppLocalizationsEn();

  ///
  LayoutType get layoutType {
    if (width <= mobileMaxWidth) {
      return LayoutType.mobile;
    } else if (width <= tabletMaxWidth) {
      return LayoutType.tablet;
    } else {
      return LayoutType.desktop;
    }
  }
}

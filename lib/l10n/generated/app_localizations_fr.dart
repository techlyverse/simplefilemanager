// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Gestionnaire de fichiers';

  @override
  String get storagePermission => 'Permission de stockage';

  @override
  String get storagePermissionContent =>
      'Nous avons besoin de la permission de stockage pour accéder à vos fichiers.';

  @override
  String get openSettings => 'Ouvrir les paramètres';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Annuler';

  @override
  String get createFolder => 'Créer un dossier';

  @override
  String get folderName => 'Nom du dossier';

  @override
  String get create => 'Créer';

  @override
  String get rename => 'Renommer';

  @override
  String get delete => 'Supprimer';

  @override
  String get deleteContent => 'Êtes-vous sûr de vouloir supprimer cet élément?';

  @override
  String get selectLanguage => 'Choisir la langue';

  @override
  String get systemLanguage => 'Langue du système';

  @override
  String get home => 'Accueil';

  @override
  String get info => 'Infos';

  @override
  String get cut => 'Couper';

  @override
  String get copy => 'Copier';

  @override
  String get paste => 'Coller';

  @override
  String get settings => 'Paramètres';

  @override
  String get downloads => 'Téléchargements';

  @override
  String get documents => 'Documents';

  @override
  String get videos => 'Vidéos';

  @override
  String get music => 'Musique';

  @override
  String get images => 'Images';
}

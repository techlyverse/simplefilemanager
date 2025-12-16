// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Administrador de archivos';

  @override
  String get storagePermission => 'Permiso de almacenamiento';

  @override
  String get storagePermissionContent =>
      'Necesitamos permiso de almacenamiento para acceder a sus archivos.';

  @override
  String get openSettings => 'Abrir configuración';

  @override
  String get ok => 'Aceptar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get createFolder => 'Crear carpeta';

  @override
  String get folderName => 'Nombre de la carpeta';

  @override
  String get create => 'Crear';

  @override
  String get rename => 'Renombrar';

  @override
  String get delete => 'Eliminar';

  @override
  String get deleteContent =>
      '¿Estás seguro de que deseas eliminar este elemento?';

  @override
  String get selectLanguage => 'Seleccionar idioma';

  @override
  String get systemLanguage => 'Idioma del sistema';

  @override
  String get home => 'Inicio';

  @override
  String get info => 'Información';

  @override
  String get cut => 'Cortar';

  @override
  String get copy => 'Copiar';

  @override
  String get paste => 'Pegar';

  @override
  String get settings => 'Configuración';

  @override
  String get downloads => 'Descargas';

  @override
  String get documents => 'Documentos';

  @override
  String get videos => 'Videos';

  @override
  String get music => 'Música';

  @override
  String get images => 'Imágenes';
}

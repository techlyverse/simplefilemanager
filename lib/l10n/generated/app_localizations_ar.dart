// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مدير الملفات';

  @override
  String get storagePermission => 'إذن التخزين';

  @override
  String get storagePermissionContent =>
      'نحن بحاجة إلى إذن التخزين للوصول إلى ملفاتك.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get ok => 'موافق';

  @override
  String get cancel => 'إلغاء';

  @override
  String get createFolder => 'إنشاء مجلد';

  @override
  String get folderName => 'اسم المجلد';

  @override
  String get create => 'إنشاء';

  @override
  String get rename => 'إعادة تسمية';

  @override
  String get delete => 'حذف';

  @override
  String get deleteContent => 'هل أنت متأكد أنك تريد حذف هذا العنصر؟';

  @override
  String get selectLanguage => 'اختر اللغة';

  @override
  String get systemLanguage => 'لغة النظام';

  @override
  String get home => 'الرئيسية';

  @override
  String get info => 'معلومات';

  @override
  String get cut => 'قص';

  @override
  String get copy => 'نسخ';

  @override
  String get paste => 'لصق';

  @override
  String get settings => 'الإعدادات';

  @override
  String get downloads => 'التحميلات';

  @override
  String get documents => 'المستندات';

  @override
  String get videos => 'الفيديوهات';

  @override
  String get music => 'الموسيقا';

  @override
  String get images => 'الصور';
}

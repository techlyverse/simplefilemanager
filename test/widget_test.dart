import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:filemanager/main.dart';
import 'package:filemanager/preferences/preferences.dart';

void main() {
  testWidgets('MyApp renders File Manager home screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Preferences.initPreferences();

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('File Manager'), findsOneWidget);
    expect(find.text('Storage Drives'), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });
}

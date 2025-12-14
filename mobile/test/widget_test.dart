// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:personal_secretary_app/features/settings/data/repositories/settings_repository.dart';

import 'package:personal_secretary_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settingsRepository = SettingsRepository(prefs: prefs);
    await tester.pumpWidget(MainApp(settingsRepository: settingsRepository));

    // Verify that the app starts without crashing
    expect(find.byType(MainApp), findsOneWidget);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:folio/core/theme/dark_mode_provider.dart';
import 'package:folio/main.dart';

void main() {
  testWidgets('Folio app renders', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(ProviderScope(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ], child: const FolioApp()));
    await tester.pump();
    expect(find.byType(FolioApp), findsOneWidget);
  });
}

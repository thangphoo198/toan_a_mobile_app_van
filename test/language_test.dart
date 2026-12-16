import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:van_test/l10n/app_strings.dart';
import 'package:van_test/services/prefs_service.dart';
import 'package:van_test/state/language_provider.dart';
import 'package:van_test/widgets/language_selector.dart';

void main() {
  testWidgets('Switches language immediately and restores saved selection', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final language = LanguageProvider(prefs: PrefsService());
    await language.ready;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: language,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                context.watch<LanguageProvider>();
                return Column(
                  children: [
                    const LanguageSelector(),
                    Text('Tài Khoản'.tr(context)),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    expect(find.text('Tài Khoản'), findsOneWidget);
    await tester.tap(find.text('🇬🇧 English'));
    await tester.pumpAndSettle();
    expect(find.text('Account'), findsOneWidget);
    final restored = LanguageProvider(prefs: PrefsService());
    await restored.ready;
    expect(restored.code, 'en');
    await tester.tap(find.text('🇻🇳 Tiếng Việt'));
    await tester.pumpAndSettle();
    expect(find.text('Tài Khoản'), findsOneWidget);
    expect(await PrefsService().getLanguageCode(), 'vi');
    restored.dispose();
  });
}

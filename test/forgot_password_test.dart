import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:van_test/screens/forgot_password_screen.dart';
import 'package:van_test/services/api_service.dart';
import 'package:van_test/services/prefs_service.dart';
import 'package:van_test/state/language_provider.dart';

class ResetApi extends ApiService {
  int requests = 0;
  int resets = 0;
  bool rejectCode = false;
  @override
  Future<String> requestPasswordReset(String identifier, String email) async {
    expect(identifier, 'owner');
    expect(email, 'owner@example.com');
    requests++;
    return 'a' * 32;
  }

  @override
  Future<void> resetPassword(String challenge, String code, String password) async {
    resets++;
    if (rejectCode) {
      throw ApiException('Mã OTP không đúng, đã hết hạn hoặc đã dùng. Vui lòng yêu cầu mã mới.');
    }
    expect(code, '123456');
    expect(password, 'newpassword');
  }
}

void main() {
  testWidgets('Validates recovery details, handles wrong OTP and completes reset', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final language = LanguageProvider(prefs: PrefsService());
    await language.ready;
    final api = ResetApi();
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: language,
      child: MaterialApp(home: ForgotPasswordScreen(api: api, initialIdentifier: 'owner')),
    ));
    Future<void> tapText(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }
    await tapText('Gửi mã OTP');
    expect(api.requests, 0);
    expect(find.text('Vui lòng nhập email hợp lệ.'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('reset-email')), 'owner@example.com');
    await tapText('Gửi mã OTP');
    expect(api.requests, 1);
    expect(find.byKey(const ValueKey('reset-code')), findsOneWidget);
    await tapText('Đặt lại mật khẩu');
    expect(api.resets, 0);
    await tester.enterText(find.byKey(const ValueKey('reset-code')), '123456');
    await tester.enterText(find.byKey(const ValueKey('reset-password')), 'newpassword');
    await tester.enterText(find.byKey(const ValueKey('reset-confirmation')), 'different');
    await tapText('Đặt lại mật khẩu');
    expect(api.resets, 0);
    await tester.enterText(find.byKey(const ValueKey('reset-confirmation')), 'newpassword');
    api.rejectCode = true;
    await tapText('Đặt lại mật khẩu');
    expect(api.resets, 1);
    expect(find.text('Mã OTP không đúng, đã hết hạn hoặc đã dùng. Vui lòng yêu cầu mã mới.'), findsOneWidget);
    api.rejectCode = false;
    await tapText('Đặt lại mật khẩu');
    expect(api.resets, 2);
    expect(find.text('Về đăng nhập'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    language.dispose();
  });
}

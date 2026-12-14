import '../widgets/language_selector.dart';
import '../l10n/app_strings.dart';
import '../state/language_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import '../state/auth_provider.dart';
import 'main_shell.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isRegisterPane = false;

  final _loginUser = TextEditingController();
  final _loginPass = TextEditingController();

  final _regUser = TextEditingController();
  final _regFullName = TextEditingController();
  final _regPhone = TextEditingController();
  final _regEmail = TextEditingController();
  final _regPass = TextEditingController();
  final _regPass2 = TextEditingController();

  @override
  void dispose() {
    _loginUser.dispose();
    _loginPass.dispose();
    _regUser.dispose();
    _regFullName.dispose();
    _regPhone.dispose();
    _regEmail.dispose();
    _regPass.dispose();
    _regPass2.dispose();
    super.dispose();
  }

  Future<void> _doLogin(AuthProvider auth) async {
    final username = _loginUser.text.trim();
    final password = _loginPass.text;
    if (username.isEmpty || password.isEmpty) {
      _showMsg('Vui lòng nhập đầy đủ tên đăng nhập/SĐT và mật khẩu.'.tr(context));
      return;
    }
    final ok = await auth.login(username, password);
    if (ok && mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => MainShell()));
    } else if (mounted) {
      _showMsg(auth.error ?? 'Đăng nhập thất bại.'.tr(context));
    }
  }

  Future<void> _doRegister(AuthProvider auth) async {
    final username = _regUser.text.trim();
    final fullName = _regFullName.text.trim();
    final phone = _regPhone.text.trim();
    final email = _regEmail.text.trim();
    final password = _regPass.text;
    final password2 = _regPass2.text;

    if (username.length < 3) {
      _showMsg('Tên đăng nhập phải từ 3 ký tự trở lên.'.tr(context));
      return;
    }
    if (!RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(username)) {
      _showMsg('Tên đăng nhập chỉ được chứa chữ, số, dấu . _ -'.tr(context));
      return;
    }
    if (fullName.length < 2) {
      _showMsg('Vui lòng nhập họ và tên.'.tr(context));
      return;
    }
    if (!RegExp(r'^(\+84|0)\d{9,10}$').hasMatch(phone)) {
      _showMsg('Số điện thoại không hợp lệ (vd: 0912345678).'.tr(context));
      return;
    }
    if (password.length < 6) {
      _showMsg('Mật khẩu phải từ 6 ký tự trở lên.'.tr(context));
      return;
    }
    if (password != password2) {
      _showMsg('Mật khẩu nhập lại không khớp.'.tr(context));
      return;
    }

    final ok = await auth.register(username, password, fullName, phone, email.isEmpty ? null : email);
    if (ok && mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => MainShell()));
    } else if (mounted) {
      _showMsg(auth.error ?? 'Tạo tài khoản thất bại.'.tr(context));
    }
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Align(alignment: Alignment.centerRight, child: LanguageSelector()),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: theme.colorScheme.primary.withValues(alpha: 0.18), blurRadius: 24, offset: Offset(0, 10)),
                      ],
                    ),
                    // Logo moi la wordmark rong (~4.9:1) - tang chieu rong mot chut
                    // so voi logo cu (~1.5:1) de chu "ATV" van doc ro, khong qua nho.
                    child: Image.asset('assets/images/logo.png', width: 260, fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 18),
                  Text('AQUATECHVINA', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text('Smart Control Center', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 32),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text('Đăng Nhập'.tr(context))),
                      ButtonSegment(value: true, label: Text('Tạo Tài Khoản'.tr(context))),
                    ],
                    selected: {_isRegisterPane},
                    onSelectionChanged: (s) => setState(() => _isRegisterPane = s.first),
                    style: SegmentedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                  ),
                  const SizedBox(height: 24),
                  if (!_isRegisterPane) ...[
                    TextField(
                      controller: _loginUser,
                      decoration: InputDecoration(labelText: 'Tên đăng nhập hoặc SĐT'.tr(context), prefixIcon: Icon(Icons.person_outline)),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _loginPass,
                      obscureText: true,
                      decoration: InputDecoration(labelText: 'Mật khẩu'.tr(context), prefixIcon: Icon(Icons.lock_outline)),
                      onSubmitted: (_) => _doLogin(auth),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: auth.busy ? null : () async {
                          final reset = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(builder: (_) => ForgotPasswordScreen(initialIdentifier: _loginUser.text.trim())),
                          );
                          if (mounted && reset == true) _loginPass.clear();
                        },
                        child: Text('Quên mật khẩu?'.tr(context)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: auth.busy ? null : () => _doLogin(auth),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                      child: auth.busy
                          ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text('Đăng Nhập'.tr(context)),
                    ),
                  ] else ...[
                    TextField(
                      controller: _regUser,
                      decoration: InputDecoration(labelText: 'Tên đăng nhập (≥3 ký tự)'.tr(context), prefixIcon: Icon(Icons.person_outline)),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _regFullName,
                      decoration: InputDecoration(labelText: 'Họ và tên'.tr(context), prefixIcon: Icon(Icons.badge_outlined)),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _regPhone,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(labelText: 'Số điện thoại'.tr(context), prefixIcon: Icon(Icons.phone_outlined)),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _regEmail,
                      decoration: InputDecoration(labelText: 'Email (tuỳ chọn)'.tr(context), prefixIcon: Icon(Icons.email_outlined)),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _regPass,
                      obscureText: true,
                      decoration: InputDecoration(labelText: 'Mật khẩu (≥6 ký tự)'.tr(context), prefixIcon: Icon(Icons.lock_outline)),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _regPass2,
                      obscureText: true,
                      decoration: InputDecoration(labelText: 'Nhập lại mật khẩu'.tr(context), prefixIcon: Icon(Icons.lock_outline)),
                      onSubmitted: (_) => _doRegister(auth),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: auth.busy ? null : () => _doRegister(auth),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                      child: auth.busy
                          ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text('Tạo Tài Khoản'.tr(context)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

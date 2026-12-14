import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../services/api_service.dart';
import '../state/auth_provider.dart';
import '../state/language_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.api,
    this.initialIdentifier = '',
  });
  final ApiService? api;
  final String initialIdentifier;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _identifier = TextEditingController(
    text: widget.initialIdentifier,
  );
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _challenge;
  String? _error;
  bool _busy = false;
  bool _success = false;
  bool _obscure = true;
  DateTime? _resendAfter;
  Timer? _timer;

  ApiService get _api => widget.api ?? context.read<AuthProvider>().api;
  int get _seconds => _resendAfter == null
      ? 0
      : (_resendAfter!.difference(DateTime.now()).inMilliseconds / 1000)
            .ceil()
            .clamp(0, 60);

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in [
      _identifier,
      _email,
      _code,
      _password,
      _confirmation,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _request({bool resend = false}) async {
    if (_busy || (resend && _seconds > 0)) return;
    if (!resend && !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final challenge = await _api.requestPasswordReset(
        _identifier.text.trim(),
        _email.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _challenge = challenge;
        _code.clear();
        _resendAfter = DateTime.now().add(const Duration(seconds: 60));
      });
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || _seconds == 0) timer.cancel();
        if (mounted) setState(() {});
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Không kết nối được tới máy chủ. Thử lại sau.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.resetPassword(_challenge!, _code.text, _password.text);
      if (!mounted) return;
      _timer?.cancel();
      _password.clear();
      _confirmation.clear();
      setState(() => _success = true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Không kết nối được tới máy chủ. Thử lại sau.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    final verifying = _challenge != null;
    return Scaffold(
      appBar: AppBar(title: Text('Quên mật khẩu?'.tr(context))),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: _success
                  ? Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 64,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Đã đặt lại mật khẩu. Vui lòng đăng nhập bằng mật khẩu mới.'
                              .tr(context),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text('Về đăng nhập'.tr(context)),
                        ),
                      ],
                    )
                  : Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(Icons.lock_reset, size: 56),
                          const SizedBox(height: 20),
                          Text(
                            (verifying
                                    ? 'Nếu thông tin khớp tài khoản, mã OTP sẽ được gửi tới email đã đăng ký. Mã có hiệu lực 10 phút. Kiểm tra cả thư rác.'
                                    : 'Nhập tên đăng nhập hoặc SĐT và email đã đăng ký để nhận mã đặt lại mật khẩu. Nếu chưa có email, hãy liên hệ quản trị viên.')
                                .tr(context),
                          ),
                          const SizedBox(height: 24),
                          if (!verifying) ...[
                            TextFormField(
                              key: const ValueKey('reset-identifier'),
                              controller: _identifier,
                              enabled: !_busy,
                              maxLength: 128,
                              decoration: InputDecoration(
                                labelText: 'Tên đăng nhập hoặc SĐT'.tr(context),
                                prefixIcon: const Icon(Icons.person_outline),
                              ),
                              validator: (v) => (v ?? '').trim().isEmpty
                                  ? 'Vui lòng nhập tên đăng nhập hoặc SĐT.'.tr(
                                      context,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              key: const ValueKey('reset-email'),
                              controller: _email,
                              enabled: !_busy,
                              maxLength: 254,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              decoration: InputDecoration(
                                labelText: 'Email đã đăng ký'.tr(context),
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                              validator: (v) =>
                                  RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                      .hasMatch((v ?? '').trim())
                                  ? null
                                  : 'Vui lòng nhập email hợp lệ.'.tr(context),
                              onFieldSubmitted: (_) => _request(),
                            ),
                          ] else ...[
                            TextFormField(
                              key: const ValueKey('reset-code'),
                              controller: _code,
                              enabled: !_busy,
                              keyboardType: TextInputType.number,
                              autofillHints: const [AutofillHints.oneTimeCode],
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration: InputDecoration(
                                labelText: 'Mã OTP (6 số)'.tr(context),
                              ),
                              validator: (v) =>
                                  RegExp(r'^\d{6}$').hasMatch(v ?? '')
                                  ? null
                                  : 'Nhập đủ 6 số OTP.'.tr(context),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              key: const ValueKey('reset-password'),
                              controller: _password,
                              enabled: !_busy,
                              obscureText: _obscure,
                              maxLength: 128,
                              autocorrect: false,
                              enableSuggestions: false,
                              autofillHints: const [AutofillHints.newPassword],
                              decoration: InputDecoration(
                                labelText: 'Mật khẩu mới (ít nhất 8 ký tự)'.tr(
                                  context,
                                ),
                                suffixIcon: IconButton(
                                  tooltip:
                                      (_obscure
                                              ? 'Hiện mật khẩu'
                                              : 'Ẩn mật khẩu')
                                          .tr(context),
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (v) => (v ?? '').length < 8
                                  ? 'Mật khẩu mới phải từ 8 ký tự.'.tr(context)
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              key: const ValueKey('reset-confirmation'),
                              controller: _confirmation,
                              enabled: !_busy,
                              obscureText: _obscure,
                              maxLength: 128,
                              autocorrect: false,
                              enableSuggestions: false,
                              decoration: InputDecoration(
                                labelText: 'Nhập lại mật khẩu'.tr(context),
                              ),
                              validator: (v) => v != _password.text
                                  ? 'Mật khẩu nhập lại không khớp.'.tr(context)
                                  : null,
                              onFieldSubmitted: (_) => _reset(),
                            ),
                          ],
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Semantics(
                                liveRegion: true,
                                child: Text(
                                  _error!.tr(context),
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _busy
                                ? null
                                : verifying
                                ? _reset
                                : () => _request(),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            child: _busy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    (verifying
                                            ? 'Đặt lại mật khẩu'
                                            : 'Gửi mã OTP')
                                        .tr(context),
                                  ),
                          ),
                          if (verifying) ...[
                            TextButton(
                              onPressed: _busy || _seconds > 0
                                  ? null
                                  : () => _request(resend: true),
                              child: Text(
                                '${'Gửi lại mã'.tr(context)}${_seconds > 0 ? ' (${_seconds}s)' : ''}',
                              ),
                            ),
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () {
                                      _timer?.cancel();
                                      setState(() {
                                        _challenge = null;
                                        _error = null;
                                        _code.clear();
                                        _password.clear();
                                        _confirmation.clear();
                                      });
                                    },
                              child: Text(
                                'Sửa thông tin tài khoản'.tr(context),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

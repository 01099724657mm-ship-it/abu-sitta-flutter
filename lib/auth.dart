import 'dart:async';

import 'package:flutter/material.dart';

import 'theme.dart';

class AuthResult {
  final String method;
  final String name;
  final String phone;
  final String email;

  const AuthResult({
    required this.method,
    required this.name,
    required this.phone,
    required this.email,
  });
}

class AuthScreen extends StatefulWidget {
  final Future<bool> Function() onGoogle;
  final Future<AuthResult> Function({
    required String email,
    required String password,
    required String name,
    required bool signUp,
  }) onManualAuth;
  final Future<void> Function(String phone)? onSendPhoneOtp;
  final Future<AuthResult> Function(String phone, String code)? onVerifyPhoneOtp;
  final ValueChanged<AuthResult> onAuthenticated;
  final String? authError;

  const AuthScreen({
    super.key,
    required this.onGoogle,
    required this.onManualAuth,
    required this.onAuthenticated,
    this.onSendPhoneOtp,
    this.onVerifyPhoneOtp,
    this.authError,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _manualMode = false;
  bool _signUp = false;
  bool _showPassword = false;
  bool _googleBusy = false;
  bool _manualBusy = false;
  bool _phoneBusy = false;
  bool _otpBusy = false;
  bool _otpStage = false;
  String? _otpPhone;
  DateTime? _resendDeadline;
  int _resendSeconds = 0;
  Timer? _resendTimer;
  String? _error;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    if (_googleBusy) return;
    setState(() {
      _googleBusy = true;
      _error = null;
    });
    try {
      final launched = await widget.onGoogle();
      if (!launched && mounted) {
        setState(() {
          _error = 'لم يتم فتح تسجيل الدخول عبر Google. حاول مرة أخرى.';
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  Future<void> _submitManual() async {
    if (_manualBusy) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'اكتب بريدًا إلكترونيًا صحيحًا.');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'كلمة المرور يجب ألا تقل عن 6 أحرف.');
      return;
    }
    if (_signUp && name.isEmpty) {
      setState(() => _error = 'اكتب اسمك لإنشاء الحساب.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _manualBusy = true;
      _error = null;
    });
    try {
      final result = await widget.onManualAuth(
        email: email,
        password: password,
        name: name,
        signUp: _signUp,
      );
      if (mounted) widget.onAuthenticated(result);
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) setState(() => _manualBusy = false);
    }
  }

  bool get _canResendCode => _resendSeconds <= 0 && !_phoneBusy && !_otpBusy;

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = null;
    if (_resendSeconds <= 0) return;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        _stopResendTimer();
        return;
      }
      final left = _resendDeadline?.difference(DateTime.now()).inSeconds ?? 0;
      final remaining = left < 0 ? 0 : left;
      if (remaining <= 0) {
        _stopResendTimer();
        if (mounted) setState(() => _resendSeconds = 0);
        return;
      }
      if (mounted) setState(() => _resendSeconds = remaining);
    });
  }

  void _stopResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = null;
  }

  Future<void> _sendPhoneOtp() async {
    if (_phoneBusy || _otpBusy) return;
    final phone = _phoneController.text.trim();
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 8) {
      setState(() => _error = 'اكتب رقم هاتف صحيح مع كود الدولة، مثل +201099724657.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _phoneBusy = true;
      _error = null;
      _otpStage = true;
      _otpPhone = phone;
    });
    try {
      await widget.onSendPhoneOtp!(phone);
      if (mounted) {
        setState(() {
          _resendSeconds = 60;
          _resendDeadline = DateTime.now().add(const Duration(seconds: 60));
        });
        _startResendTimer();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _otpStage = false;
          _error = _friendlyError(error);
        });
      }
    } finally {
      if (mounted) setState(() => _phoneBusy = false);
    }
  }

  Future<void> _verifyPhoneOtp() async {
    if (_otpBusy) return;
    final phone = _otpPhone ?? _phoneController.text.trim();
    final code = _otpController.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = 'اكتب كود التحقق المكوّن من 6 أرقام.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _otpBusy = true;
      _error = null;
    });
    try {
      final result = await widget.onVerifyPhoneOtp!(phone, code);
      if (mounted) widget.onAuthenticated(result);
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) setState(() => _otpBusy = false);
    }
  }

  String _friendlyError(Object error) {
    final raw = error.toString().toLowerCase();
    if (raw.contains('email_confirmation_required') ||
        raw.contains('email not confirmed')) {
      return 'تحقق من بريدك الإلكتروني أولاً، ثم سجّل الدخول.';
    }
    if (raw.contains('invalid login credentials') ||
        raw.contains('invalid_credentials')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
    }
    if (raw.contains('user already registered') ||
        raw.contains('already registered')) {
      return 'هذا البريد مسجّل بالفعل. اختر تسجيل الدخول بدل إنشاء حساب.';
    }
    if (raw.contains('password should be') ||
        raw.contains('password must be')) {
      return 'كلمة المرور يجب ألا تقل عن 6 أحرف.';
    }
    if (raw.contains('over_email_send_rate_limit') ||
        raw.contains('over_sms_send_rate_limit') ||
        raw.contains('rate limit')) {
      return 'محاولات كثيرة. انتظر قبل إعادة الإرسال ثم حاول مجددًا.';
    }
    if (raw.contains('backend_not_configured')) {
      return 'خدمة الدخول غير مهيأة على هذا الإصدار.';
    }
    if (raw.contains('hook_not_configured')) {
      return 'خدمة التحقق برقم الهاتف غير مهيأة بعد. أكمل إعداد مزوّر الرسائل أولًا.';
    }
    if (raw.contains('invalid otp') || raw.contains('otp invalid')) {
      return 'كود التحقق غير صحيح أو منتهٍ الصلاحية. اطلب كودًا جديدًا.';
    }
    if (raw.contains('google_not_enabled')) {
      return 'تسجيل Google غير مفعّل في إعدادات الخدمة.';
    }
    return 'تعذر تسجيل الدخول. تحقق من البيانات والاتصال ثم أعد المحاولة.';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final visibleError = _error ?? widget.authError;
    final background = dark
        ? const [Color(0xFF1A1110), Color(0xFF2A1512)]
        : const [Color(0xFF3F0202), Color(0xFF6E0204)];

    return Scaffold(
      backgroundColor: dark ? espressoBg : const Color(0xFF4C0203),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: background,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset(
                  'assets/design/login_header.jpg',
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                  errorBuilder: (_, __, ___) => Container(
                    height: 200,
                    alignment: Alignment.center,
                    color: brandRedDeep,
                    child: const Icon(
                      Icons.storefront_rounded,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                  decoration: BoxDecoration(
                    color: dark ? espressoCard : const Color(0xFFFFFCF7),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: dark
                          ? const Color(0xFF5A4038)
                          : const Color(0xFFE3BE79),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: dark ? .35 : .22),
                        blurRadius: 26,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 46,
                          height: 3.5,
                          decoration: BoxDecoration(
                            color: brandRed,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _manualMode ? 'الدخول اليدوي' : 'أهلاً بك في أبو سته',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _manualMode
                            ? 'استخدم بريدك الإلكتروني وكلمة المرور.'
                            : 'سجّل الدخول بحساب Google أو اختر الدخول اليدوي بالبريد الإلكتروني.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 22),
                      if (visibleError != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: brandRed.withValues(alpha: .10),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: brandRed.withValues(alpha: .45),
                            ),
                          ),
                          child: Text(
                            visibleError,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              fontWeight: FontWeight.w800,
                              color: brandRed,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_manualMode)
                        ..._buildManualForm(dark)
                      else ...[
                        _googleButton(cs, dark),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () => setState(() {
                            _manualMode = true;
                            _error = null;
                          }),
                          child:
                              const Text('الدخول اليدوي بالبريد وكلمة المرور'),
                        ),
                        const SizedBox(height: 10),
                        _phoneButton(cs, dark),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (!dark)
                  Image.asset(
                    'assets/design/login_footer.png',
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    errorBuilder: (_, __, ___) => const SizedBox(height: 40),
                  ),
                SizedBox(
                  height: dark ? 24 + MediaQuery.of(context).padding.bottom : 8,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _googleButton(ColorScheme cs, bool dark) => OutlinedButton(
        key: const ValueKey('google-sign-in'),
        onPressed: _googleBusy ? null : _signInWithGoogle,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          backgroundColor: dark ? espressoSoft : Colors.white,
          side: BorderSide(
            color: dark ? const Color(0xFF4A3A34) : const Color(0xFFEBDCC9),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_googleBusy)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              const SizedBox(
                width: 20,
                height: 20,
                child: CustomPaint(painter: _GoogleLogoPainter()),
              ),
            const SizedBox(width: 10),
            Text(
              _googleBusy ? 'جارٍ فتح Google…' : 'المتابعة بحساب Google',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: cs.onSurface,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );

  Widget _phoneButton(ColorScheme cs, bool dark) {
    if (!_otpStage) {
      return OutlinedButton(
        key: const ValueKey('phone-sign-in'),
        onPressed: _phoneBusy ? null : _sendPhoneOtp,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          backgroundColor: dark ? espressoSoft : Colors.white,
          side: BorderSide(
            color: dark ? const Color(0xFF4A3A34) : const Color(0xFFEBDCC9),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_phoneBusy)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              const SizedBox(
                width: 20,
                height: 20,
                child: Icon(Icons.phone_outlined, size: 20),
              ),
            const SizedBox(width: 10),
            Text(
              _phoneBusy ? 'جارٍ الإرسال…' : 'المتابعة برقم الهاتف (SMS / WhatsApp)',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: cs.onSurface,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(
          controller: _phoneController,
          hint: 'رقم الهاتف مع كود الدولة (مثال: +201099724657)',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const ValueKey('phone-otp-submit'),
            onPressed: _otpBusy ? null : _verifyPhoneOtp,
            child: _otpBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('تأكيد كود التحقق'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            key: const ValueKey('phone-otp-resend'),
            onPressed: _canResendCode ? _sendPhoneOtp : null,
            child: Text(
              _resendSeconds > 0
                  ? 'إعادة الإرسال بعد ${_resendSeconds} ث'
                  : 'إعادة إرسال الكود',
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildManualForm(bool dark) => [
        if (_signUp) ...[
          _field(
            controller: _nameController,
            hint: 'الاسم',
            icon: Icons.person_outline_rounded,
            autofillHints: const [AutofillHints.name],
          ),
          const SizedBox(height: 10),
        ],
        AutofillGroup(
          child: Column(
            children: [
              _field(
                controller: _emailController,
                hint: 'البريد الإلكتروني',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 10),
              _field(
                controller: _passwordController,
                hint: 'كلمة المرور',
                icon: Icons.lock_outline_rounded,
                obscureText: !_showPassword,
                textDirection: TextDirection.ltr,
                autofillHints: [
                  _signUp ? AutofillHints.newPassword : AutofillHints.password,
                ],
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const ValueKey('manual-auth-submit'),
            onPressed: _manualBusy ? null : _submitManual,
            child: _manualBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_signUp ? 'إنشاء حساب بالبريد' : 'تسجيل الدخول'),
          ),
        ),
        TextButton(
          onPressed: _manualBusy
              ? null
              : () => setState(() {
                    _signUp = !_signUp;
                    _error = null;
                  }),
          child: Text(
            _signUp ? 'لديك حساب؟ تسجيل الدخول' : 'إنشاء حساب جديد',
          ),
        ),
        TextButton(
          onPressed: _manualBusy
              ? null
              : () => setState(() {
                    _manualMode = false;
                    _signUp = false;
                    _error = null;
                  }),
          child: const Text('العودة لتسجيل الدخول بحساب Google'),
        ),
      ];

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    TextDirection? textDirection,
    Iterable<String>? autofillHints,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: textDirection,
      textAlign:
          textDirection == TextDirection.ltr ? TextAlign.left : TextAlign.right,
      autofillHints: autofillHints,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: dark ? espressoSoft : const Color(0xFFFAF2E7),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = (Offset.zero & size).center;
    final radius = size.width / 2;
    final stroke = size.width * .22;
    const colors = [
      Color(0xFF4285F4),
      Color(0xFF34A853),
      Color(0xFFFBBC05),
      Color(0xFFEA4335),
    ];

    for (var i = 0; i < colors.length; i++) {
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - stroke / 2),
        -1.4 + i * 6.283 / 4,
        6.283 / 4,
        false,
        paint,
      );
    }

    canvas.drawRect(
      Rect.fromLTWH(
        center.dx,
        center.dy - stroke / 2,
        radius - stroke / 2,
        stroke,
      ),
      Paint()..color = colors.first,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

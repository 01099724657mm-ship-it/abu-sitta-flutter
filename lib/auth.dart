import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

class AuthResult {
  final String method; // 'phone' | 'google' | 'email'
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

/// Sign-in / sign-up screen. Signing in is mandatory: there is no guest mode.
class AuthScreen extends StatefulWidget {
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<AuthResult> onAuthenticated;
  final Future<void> Function(String phone) onSendPhoneOtp;
  final Future<void> Function(String phone, String code) onVerifyPhoneOtp;
  final Future<bool> Function() onGoogle;
  final Future<void> Function({
    required String email,
    required String password,
    required String name,
    required bool signUp,
  }) onEmailPassword;

  const AuthScreen({
    super.key,
    required this.theme,
    required this.onThemeChanged,
    required this.onAuthenticated,
    required this.onSendPhoneOtp,
    required this.onVerifyPhoneOtp,
    required this.onGoogle,
    required this.onEmailPassword,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

enum _Method { phone, email }

class _AuthScreenState extends State<AuthScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  _Method _method = _Method.phone;
  bool _signUp = false;
  bool _awaitingOtp = false;
  bool _busy = false;
  bool _obscure = true;
  bool _googleBusy = false;
  int _resendSeconds = 0;
  int _otpSeconds = 0;
  Timer? _otpTimer;
  String? _error;

  @override
  void dispose() {
    _otpTimer?.cancel();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = message);
  }

  String? _normalizedPhone() {
    var digits = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('00')) digits = digits.substring(2);
    if (digits.startsWith('0')) {
      // Keep country handling deterministic: Egypt local numbers become +20.
      digits = '20${digits.substring(1)}';
    } else if (!digits.startsWith('20') &&
        digits.startsWith('1') &&
        digits.length <= 10) {
      digits = '20$digits';
    }
    if (digits.length < 10 || digits.length > 13) return null;
    return digits;
  }

  Future<void> _submit() async {
    if (_error != null) setState(() => _error = null);
    if (_busy) return;
    if (_method == _Method.email) {
      await _submitEmail();
      return;
    }
    await _sendOtp();
  }

  Future<void> _submitEmail() async {
    if (_error != null) setState(() => _error = null);
    final email = _emailCtrl.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      _toast('اكتب بريد إلكتروني صحيح');
      return;
    }
    if (_passwordCtrl.text.length < 6) {
      _toast('كلمة المرور لازم ٦ حروف أو أرقام على الأقل');
      return;
    }
    if (_signUp && _nameCtrl.text.trim().isEmpty) {
      _toast('اكتب اسمك عشان نجهز حسابك');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.onEmailPassword(
        email: email,
        password: _passwordCtrl.text,
        name: _nameCtrl.text.trim(),
        signUp: _signUp,
      );
      if (!mounted) return;
      widget.onAuthenticated(AuthResult(
        method: 'email',
        name: _nameCtrl.text.trim(),
        phone: '',
        email: email,
      ));
    } catch (e) {
      if (!mounted) return;
      _toast(_friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendOtp() async {
    if (_error != null) setState(() => _error = null);
    if (_awaitingOtp && _resendSeconds > 0) {
      _toast('انتظر $_resendSeconds ثانية قبل إعادة إرسال الرمز');
      return;
    }
    final phone = _normalizedPhone();
    if (phone == null) {
      _toast('ادخل رقم موبايل صحيح (١١ رقم يبدأ بـ 0)');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.onSendPhoneOtp('+$phone');
      if (!mounted) return;
      setState(() {
        _awaitingOtp = true;
        _otpCtrl.clear();
        _resendSeconds = 60;
        _otpSeconds = 300;
      });
      _startOtpTimer();
      _toast(
          'سنحاول إرسال الرمز عبر SMS وWhatsApp. إذا تعطلت قناة، استخدم الرمز الذي يصلك عبر الأخرى.');
    } catch (e) {
      if (!mounted) return;
      final raw = e.toString();
      if (raw.contains('sms_not_enabled') ||
          raw.contains('hook_not_configured') ||
          raw.contains('send_sms_hook') ||
          raw.contains('otp_delivery_failed') ||
          raw.contains('sms_send_failed')) {
        setState(() {
          _method = _Method.email;
          _awaitingOtp = false;
        });
        _toast(
            'دخول الهاتف غير متاح حاليًا بسبب إعداد الرسائل. يمكنك المتابعة بالبريد الإلكتروني أو إنشاء حساب جديد.');
        return;
      }
      _toast(_friendlyError(e,
          hint:
              'تعذر إرسال رمز SMS. راجع تفعيل خدمة الرسائل على الخادم ثم حاول مجددًا.'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _startOtpTimer() {
    _otpTimer?.cancel();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_resendSeconds > 0) _resendSeconds--;
        if (_otpSeconds > 0) _otpSeconds--;
        if (_resendSeconds == 0 && _otpSeconds == 0) timer.cancel();
      });
    });
  }

  String _clockText(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  Future<void> _verifyPhone() async {
    if (_otpSeconds <= 0) {
      _toast('انتهت صلاحية الرمز. أعد إرساله للحصول على رمز جديد.');
      return;
    }
    final code = _otpCtrl.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      _toast('ادخل رمز التحقق كاملًا (٦ أرقام)');
      return;
    }
    final phone = _normalizedPhone();
    if (phone == null) return;
    setState(() => _busy = true);
    try {
      await widget.onVerifyPhoneOtp('+$phone', code);
      if (!mounted) return;
      final name = _nameCtrl.text.trim().isEmpty
          ? 'عميل أبو سته'
          : _nameCtrl.text.trim();
      widget.onAuthenticated(AuthResult(
        method: 'phone',
        name: name,
        phone: '+$phone',
        email: '',
      ));
    } catch (e) {
      if (!mounted) return;
      _toast('رمز التحقق غير صحيح أو منتهي');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    if (_googleBusy) return;
    if (_error != null) setState(() => _error = null);
    setState(() => _googleBusy = true);
    try {
      await widget.onGoogle();
    } catch (e) {
      if (!mounted) return;
      _toast(_friendlyError(e,
          hint:
              'تسجيل Google غير متاح حاليًا. استخدم رمز SMS أو البريد الإلكتروني.'));
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  String _friendlyError(Object error, {String? hint}) {
    final raw = error.toString();
    if (raw.contains('google_not_enabled')) {
      return 'دخول Google غير مفعّل حاليًا. استخدم رمز SMS أو البريد الإلكتروني.';
    }
    if (raw.contains('already registered') ||
        raw.contains('already been registered') ||
        raw.contains('User already exists')) {
      return 'تعذر إرسال رمز التحقق الآن. راجع الرقم وحاول مرة أخرى بعد قليل.';
    }
    if (raw.contains('Email not confirmed')) {
      return 'الحساب يحتاج تأكيد. تواصل معانا لتفعيله.';
    }
    if (raw.contains('Password should be')) {
      return 'كلمة المرور ضعيفة — استخدم ٦ حروف أو أرقام على الأقل';
    }
    if (raw.contains('For security purposes') ||
        raw.contains('rate limit') ||
        raw.contains('over_email_send_rate_limit') ||
        raw.contains('over_sms_send_rate_limit') ||
        raw.contains('over_request_rate_limit')) {
      return 'محاولات كتير، استنى دقيقة وجرب تاني';
    }
    if (raw.contains('sms_send_failed') ||
        raw.contains('send_sms_hook') ||
        raw.contains('otp_delivery_failed')) {
      return 'تعذر توصيل الرمز عبر SMS وWhatsApp. تحقق من الرقم وحاول بعد دقيقة.';
    }
    if (raw.contains('backend_not_configured')) {
      return 'الخدمة غير مهيأة على هذا الجهاز';
    }
    if (raw.contains('sms_not_enabled')) {
      return 'الدخول برقم الهاتف غير متاح حاليًا. اختر «بريد إلكتروني» لتسجيل الدخول أو إنشاء حساب؛ لن نقبل رمزًا غير موثّق.';
    }
    if (raw.contains('phone_not_verified')) {
      return 'لم يتم تأكيد الرقم. أدخل الرمز الصحيح لنفس رقم الهاتف.';
    }
    return hint ?? 'حصل خطأ: $raw';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final bg = dark
        ? const [Color(0xFF1A1110), Color(0xFF2A1512)]
        : const [Color(0xFF3F0202), Color(0xFF6E0204)];

    return Scaffold(
      backgroundColor: dark ? espressoBg : const Color(0xFF4C0203),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: bg,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.zero,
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
                    child: const Icon(Icons.storefront_rounded,
                        color: Colors.white, size: 64),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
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
                      const SizedBox(height: 14),
                      Text(
                        _awaitingOtp
                            ? 'تأكيد رقم الموبايل'
                            : (_signUp
                                ? 'إنشاء حساب في أبو سته'
                                : 'أهلاً بك، سجّل دخولك'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: cs.onSurface,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        _awaitingOtp
                            ? 'أدخل الرمز المرسل إلى ${_phoneCtrl.text} عبر SMS أو WhatsApp. ينتهي خلال ${_clockText(_otpSeconds)}.'
                            : 'لازم تسجّل دخول عشان تطلب وتتابع الأوردر. استخدم رقمك مع رمز التحقق أو بريدك الإلكتروني.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.55,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (!_awaitingOtp) ..._buildAuthForm(cs, dark),
                      if (_awaitingOtp) ..._buildOtpForm(cs),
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
                    height:
                        dark ? 24 + MediaQuery.of(context).padding.bottom : 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildAuthForm(ColorScheme cs, bool dark) {
    return [
      // Method switch: phone / email
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: dark ? espressoSoft : const Color(0xFFF3E8D8),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            _methodTab('رقم الموبايل', _Method.phone, cs, dark),
            _methodTab('بريد إلكتروني', _Method.email, cs, dark),
          ],
        ),
      ),
      const SizedBox(height: 14),
      if (_signUp) ...[
        _AuthField(
          controller: _nameCtrl,
          hint: 'الاسم',
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 11),
      ],
      if (_method == _Method.phone)
        _AuthField(
          controller: _phoneCtrl,
          hint: 'رقم الهاتف',
          icon: Icons.phone_android_outlined,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          suffix: '+20',
        )
      else
        _AuthField(
          controller: _emailCtrl,
          hint: 'البريد الإلكتروني',
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
        ),
      const SizedBox(height: 11),
      if (_method == _Method.email) ...[
        const SizedBox(height: 11),
        _AuthField(
          controller: _passwordCtrl,
          hint: 'كلمة المرور',
          icon: Icons.lock_outline_rounded,
          obscure: _obscure,
          textDirection: TextDirection.ltr,
          suffixIcon: IconButton(
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: Icon(
              _obscure
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              size: 19,
            ),
          ),
        ),
      ],
      const SizedBox(height: 16),
      if (_error != null) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: brandRed.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: brandRed.withValues(alpha: .45)),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 18, color: brandRed),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    fontWeight: FontWeight.w800,
                    color: brandRed,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
      _primaryButton(
        label: _method == _Method.phone
            ? 'إرسال رمز التحقق'
            : (_signUp ? 'إنشاء الحساب والدخول' : 'تسجيل الدخول'),
        icon: _method == _Method.phone
            ? Icons.sms_outlined
            : (_signUp ? Icons.person_add_alt_1_rounded : Icons.login_rounded),
        onTap: _busy ? null : _submit,
        busy: _busy,
      ),
      if (_method == _Method.phone) ...[
        const SizedBox(height: 5),
        Text('سنرسل رمزًا لمرة واحدة للتحقق من ملكية الرقم.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
      ],
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _signUp ? 'عندك حساب بالفعل؟' : 'معندكش حساب؟',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                      _signUp = !_signUp;
                      _awaitingOtp = false;
                      _error = null;
                    }),
            child: Text(
              _signUp ? 'سجّل دخول' : 'أنشئ حساب جديد',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: brandRed,
              ),
            ),
          ),
        ],
      ),
      ..._buildGoogle(cs, dark),
    ];
  }

  Widget _methodTab(String label, _Method method, ColorScheme cs, bool dark) {
    final active = _method == method;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _method = method;
          _awaitingOtp = false;
          _error = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? (dark ? espressoCard : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .12),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: active ? brandRed : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildOtpForm(ColorScheme cs) {
    return [
      TextField(
        controller: _otpCtrl,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        textAlign: TextAlign.center,
        maxLength: 6,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: 10,
        ),
        decoration: const InputDecoration(
          labelText: 'رمز التحقق',
          counterText: '',
        ),
      ),
      const SizedBox(height: 8),
      _primaryButton(
        label: 'تأكيد والدخول للمتجر',
        icon: Icons.verified_user_outlined,
        onTap: _busy ? null : _verifyPhone,
        busy: _busy,
      ),
      TextButton(
        onPressed: _busy || _resendSeconds > 0 ? null : _sendOtp,
        child: Text(
          _resendSeconds > 0
              ? 'إعادة الإرسال بعد ${_clockText(_resendSeconds)}'
              : 'إعادة إرسال الرمز',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      TextButton(
        onPressed: _busy
            ? null
            : () => setState(() {
                  _awaitingOtp = false;
                  _error = null;
                }),
        child: const Text('تغيير الرقم',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    ];
  }

  List<Widget> _buildGoogle(ColorScheme cs, bool dark) {
    return [
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(child: Divider(color: cs.outlineVariant)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'أو',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Divider(color: cs.outlineVariant)),
        ],
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _googleBusy ? null : _google,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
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
                width: 18,
                height: 18,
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
              'المتابعة بحساب Google',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: cs.onSurface,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback? onTap,
    required bool busy,
  }) {
    return Material(
      color: brandRed,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              else
                Icon(icon, size: 19, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextDirection? textDirection;
  final String? suffix;
  final Widget? suffixIcon;
  final bool obscure;

  const _AuthField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.textDirection,
    this.suffix,
    this.suffixIcon,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      textDirection: textDirection,
      textAlign:
          textDirection == TextDirection.ltr ? TextAlign.left : TextAlign.right,
      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffixIcon ??
            (suffix == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: 14, left: 6),
                    child: Text(
                      suffix!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  )),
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
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = size.width / 2;
    final stroke = size.width * .22;

    final paints = <Color, double>{
      const Color(0xFF4285F4): 0.0,
      const Color(0xFF34A853): 0.25,
      const Color(0xFFFBBC05): 0.5,
      const Color(0xFFEA4335): 0.75,
    };

    var start = -1.4;
    paints.forEach((color, sweepStart) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - stroke / 2),
        start + sweepStart * 6.283,
        6.283 * .25,
        false,
        paint,
      );
    });

    final barPaint = Paint()..color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx,
        center.dy - stroke / 2,
        radius - stroke / 2,
        stroke,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

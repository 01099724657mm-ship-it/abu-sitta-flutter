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
  final ValueChanged<AuthResult> onAuthenticated;
  final String? authError;

  const AuthScreen({
    super.key,
    required this.onGoogle,
    required this.onManualAuth,
    required this.onAuthenticated,
    this.authError,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _signUp = false;
  bool _showPassword = false;
  bool _googleBusy = false;
  bool _manualBusy = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
        raw.contains('rate limit')) {
      return 'محاولات كثيرة. انتظر قبل إعادة الإرسال ثم حاول مجددًا.';
    }
    if (raw.contains('backend_not_configured')) {
      return 'خدمة الدخول غير مهيأة على هذا الإصدار.';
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
                  'assets/design/login_hero.jpg',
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
                      Transform.translate(
                        offset: const Offset(0, -46),
                        child: Center(
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: brandRed,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.storefront_rounded,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -30),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 13),
                                  decoration: BoxDecoration(
                                    color: brandRed,
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            brandRed.withValues(alpha: .35),
                                        blurRadius: 14,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    'أهلاً بك في أبو سته',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'سجّل الدخول بحساب Google أو ببريدك الإلكتروني للمتابعة',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.6,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 20),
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
                        const SizedBox(height: 14),
                      ],
                      _googleButton(cs, dark),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 1,
                              color: dark
                                  ? const Color(0xFF4A3A34)
                                  : const Color(0xFFE9DCC9),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 7),
                              decoration: BoxDecoration(
                                color: brandRed,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const Text(
                                'أو سجّل ببريدك الإلكتروني',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: dark
                                  ? const Color(0xFF4A3A34)
                                  : const Color(0xFFE9DCC9),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ..._buildManualForm(dark),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _manualBusy
                      ? null
                      : () => setState(() {
                            _signUp = !_signUp;
                            _error = null;
                          }),
                  style: TextButton.styleFrom(
                    foregroundColor:
                        dark ? Colors.white : const Color(0xFFFFE9C9),
                  ),
                  icon: Icon(_signUp
                      ? Icons.login_rounded
                      : Icons.person_add_alt_1_rounded),
                  label: Text(
                    _signUp ? 'لديك حساب؟ تسجيل الدخول' : 'إنشاء حساب جديد',
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 18),
                if (!dark)
                  Image.asset(
                    'assets/design/login_footer_v2.jpg',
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
          child: FilledButton.icon(
            key: const ValueKey('manual-auth-submit'),
            onPressed: _manualBusy ? null : _submitManual,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: _manualBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login_rounded, size: 20),
            label: Text(_signUp ? 'إنشاء حساب بالبريد' : 'تسجيل الدخول'),
          ),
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
        hintStyle: TextStyle(
          color: dark ? const Color(0xFF9C8A80) : const Color(0xFF9A8F86),
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
        ),
        prefixIcon: Icon(icon, size: 20, color: brandRed),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: dark ? espressoSoft : const Color(0xFFF4F1ED),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(16),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: brandRed.withValues(alpha: .55)),
          borderRadius: BorderRadius.circular(16),
        ),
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

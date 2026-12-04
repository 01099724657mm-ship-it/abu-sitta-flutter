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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final visibleError = _error ?? widget.authError;

    return Scaffold(
      backgroundColor: const Color(0xFF150706),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? const [Color(0xFF1C1211), Color(0xFF100908)]
                : const [Color(0xFF430302), Color(0xFF150706)],
            stops: const [0, .62],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset(
                  'assets/design/login_hero.jpg',
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                  errorBuilder: (_, __, ___) => Container(
                    height: 220,
                    alignment: Alignment.center,
                    color: brandRedDeep,
                    child: const Icon(
                      Icons.storefront_rounded,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                ),
                _card(visibleError, dark),
                _createAccountLink(),
                if (!dark)
                  Image.asset(
                    'assets/design/login_footer_v2.jpg',
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    errorBuilder: (_, __, ___) => const SizedBox(height: 40),
                  ),
                SizedBox(
                  height: dark ? 28 + MediaQuery.of(context).padding.bottom : 0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(String? visibleError, bool dark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(8, 50, 8, 14),
            decoration: BoxDecoration(
              color: dark ? espressoCard : const Color(0xFFFFFDFB),
              borderRadius: BorderRadius.circular(34),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .38),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _welcomeBanner(),
                const SizedBox(height: 14),
                Text(
                  'سجّل الدخول بحساب Google أو بريدك الإلكتروني للمتابعة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.65,
                    fontWeight: FontWeight.w600,
                    color: dark
                        ? const Color(0xFFCDBFB4)
                        : const Color(0xFF6B5A52),
                  ),
                ),
                const SizedBox(height: 16),
                if (visibleError != null) ...[
                  _errorBox(visibleError, dark),
                  const SizedBox(height: 14),
                ],
                _googleButton(dark),
                const SizedBox(height: 16),
                _orDivider(dark),
                const SizedBox(height: 16),
                ..._buildManualForm(dark),
              ],
            ),
          ),
          const Positioned(
            top: -30,
            left: 0,
            right: 0,
            child: Center(child: _StoreBadge()),
          ),
        ],
      ),
    );
  }

  Widget _welcomeBanner() => Container(
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE41410), Color(0xFFB50404)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD60D0D).withValues(alpha: .32),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: const Text(
          'أهلاً في أبو ستّة',
          style: TextStyle(
            fontSize: 21,
            height: 1.2,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      );

  Widget _errorBox(String message, bool dark) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: brandRed.withValues(alpha: dark ? .22 : .09),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: brandRed.withValues(alpha: .45)),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            fontWeight: FontWeight.w800,
            color: dark ? const Color(0xFFFFB3AE) : brandRed,
          ),
        ),
      );

  Widget _googleButton(bool dark) => OutlinedButton(
        key: const ValueKey('google-sign-in'),
        onPressed: _googleBusy ? null : _signInWithGoogle,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          backgroundColor: dark ? espressoSoft : Colors.white,
          side: BorderSide(
            color: dark ? const Color(0xFF4A3A34) : const Color(0xFFE9E1DA),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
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
            Flexible(
              child: Text(
                _googleBusy ? 'جارٍ فتح Google…' : 'المتابعة بحساب Google',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: dark ? Colors.white : const Color(0xFF1B1512),
                  fontSize: 14.5,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _orDivider(bool dark) {
    final line = dark ? const Color(0xFF4A3A34) : const Color(0xFFE7DCD5);
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: line)),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFC40A0C),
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
        Expanded(child: Container(height: 1, color: line)),
      ],
    );
  }

  Widget _createAccountLink() => Column(
        children: [
          Container(
            height: 1,
            margin: const EdgeInsets.fromLTRB(28, 14, 28, 2),
            color: Colors.white.withValues(alpha: .14),
          ),
          TextButton.icon(
            onPressed: _manualBusy
                ? null
                : () => setState(() {
                      _signUp = !_signUp;
                      _error = null;
                    }),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            ),
            icon: Icon(
              _signUp ? Icons.login_rounded : Icons.person_add_alt_1_rounded,
              size: 18,
            ),
            label: Text(
              _signUp ? 'لديك حساب؟ تسجيل الدخول' : 'إنشاء حساب جديد',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
        ],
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
                icon: Icons.mail_outline_rounded,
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
                    color: brandRed,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 56,
          child: FilledButton(
            key: const ValueKey('manual-auth-submit'),
            onPressed: _manualBusy ? null : _submitManual,
            style: FilledButton.styleFrom(
              padding: EdgeInsets.zero,
              elevation: 0,
              backgroundColor: const Color(0xFFD20D0D),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Center(
                    child: _manualBusy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                  ),
                ),
                Expanded(
                  child: Text(
                    _signUp ? 'إنشاء حساب' : 'تسجيل الدخول',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 56),
              ],
            ),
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
      textAlign: TextAlign.right,
      autofillHints: autofillHints,
      obscureText: obscureText,
      style: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        color: dark ? Colors.white : ink,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: dark ? const Color(0xFF9C8A80) : const Color(0xFF9A8F86),
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
        prefixIcon: Icon(icon, size: 20, color: brandRed),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: dark ? espressoSoft : const Color(0xFFF4F0ED),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: dark ? const Color(0xFF3A2E29) : const Color(0xFFF1E9E3),
          ),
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

class _StoreBadge extends StatelessWidget {
  const _StoreBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE41410), Color(0xFFB50404)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .32),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Icon(
        Icons.storefront_rounded,
        color: Colors.white,
        size: 29,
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

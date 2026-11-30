import 'package:flutter/material.dart';

import 'theme.dart';

class AuthResult {
  final String method; // 'phone' | 'google' | 'guest'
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
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<AuthResult> onAuthenticated;
  final Future<void> Function(String phone) onSendPhoneOtp;
  final Future<void> Function(String phone, String code) onVerifyPhoneOtp;
  final Future<bool> Function() onGoogle;

  const AuthScreen({
    super.key,
    required this.theme,
    required this.onThemeChanged,
    required this.onAuthenticated,
    required this.onSendPhoneOtp,
    required this.onVerifyPhoneOtp,
    required this.onGoogle,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _awaitingOtp = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    var normalized = phone;
    if (normalized.startsWith('0')) normalized = '20${normalized.substring(1)}';
    if (!normalized.startsWith('20') || normalized.length < 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ادخل رقم موبايل صحيح مكوّن من 11 رقم')),
      );
      return;
    }
    try {
      await widget.onSendPhoneOtp('+${normalized}');
      if (!mounted) return;
      setState(() {
        _awaitingOtp = true;
        _otpCtrl.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال رمز التحقق إلى رقمك')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر إرسال رمز التحقق: ${e.toString()}')),
      );
    }
  }

  Future<void> _verifyPhone() async {
    final code = _otpCtrl.text.trim();
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ادخل رمز التحقق المكوّن من 4 أرقام')),
      );
      return;
    }
    var normalized = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (normalized.startsWith('0')) normalized = '20${normalized.substring(1)}';
    try {
      await widget.onVerifyPhoneOtp('+${normalized}', code);
      if (!mounted) return;
      final name = _nameCtrl.text.trim().isEmpty ? 'عميل أبو سته' : _nameCtrl.text.trim();
      widget.onAuthenticated(AuthResult(
        method: 'phone',
        name: name,
        phone: '+${normalized}',
        email: '',
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('رمز التحقق غير صحيح: ${e.toString()}')),
      );
    }
  }

  Future<void> _openGoogleSheet() async {
    try {
      await widget.onGoogle();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر فتح تسجيل Google: ${e.toString()}')),
      );
    }
  }

  void _skip() {
    widget.onAuthenticated(const AuthResult(
      method: 'guest',
      name: 'زائر',
      phone: '',
      email: '',
    ));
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
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header artwork supplied with the brand design.
              Image.asset(
                'assets/design/login_header.jpg',
                width: double.infinity,
                fit: BoxFit.fitWidth,
                errorBuilder: (_, __, ___) => Container(
                  height: 220,
                  color: brandRedDeep,
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                decoration: BoxDecoration(
                  color: dark ? espressoCard : const Color(0xFFFFFCF7),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: dark ? const Color(0xFF5A4038) : const Color(0xFFE3BE79),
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
                      _awaitingOtp ? 'تأكيد رقم الموبايل' : 'أهلاً بك، سجّل دخولك',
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
                          ? 'أدخل رمز التحقق المرسل إلى ${_phoneCtrl.text}'
                          : 'سجل برقم الهاتف أو بحساب Google للطلب السريع وتتبع المندوب.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.55,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (!_awaitingOtp) ...[
                      _AuthField(
                        controller: _nameCtrl,
                        hint: 'الاسم (اختياري)',
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 11),
                      _AuthField(
                        controller: _phoneCtrl,
                        hint: 'رقم الهاتف',
                        icon: Icons.phone_android_outlined,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        suffix: '+20',
                      ),
                      const SizedBox(height: 16),
                      Material(
                        color: brandRed,
                        borderRadius: BorderRadius.circular(15),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: _sendOtp,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.sms_outlined, size: 19, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'تسجيل الدخول برقم الهاتف',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      TextField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 4,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 12,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'رمز التحقق (4 أرقام)',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Material(
                        color: brandRed,
                        borderRadius: BorderRadius.circular(15),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: _verifyPhone,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.verified_user_outlined, size: 19, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'تأكيد والدخول للمتجر',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _awaitingOtp = false),
                        child: const Text('تغيير رقم الهاتف'),
                      ),
                    ],
                    const SizedBox(height: 12),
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
                      onPressed: _openGoogleSheet,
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
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _skip,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'تخطي وتصفح المنتجات الآن',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: dark ? .9 : .96),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Directionality(
                          textDirection: TextDirection.ltr,
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              if (!dark)
                Image.asset(
                  'assets/design/login_footer.png',
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                  errorBuilder: (_, __, ___) => const SizedBox(height: 60),
                ),
              SizedBox(height: dark ? 24 + MediaQuery.of(context).padding.bottom : 0),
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

  const _AuthField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.textDirection,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: textDirection,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: dark ? espressoSoft : const Color(0xFFFBF2E6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        prefixIcon: Icon(icon, size: 20, color: cs.onSurfaceVariant),
        suffixText: suffix,
        suffixStyle: const TextStyle(fontWeight: FontWeight.w900, color: brandRed),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: dark ? const Color(0xFF3B302A) : const Color(0xFFEFE0CE),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: brandRed, width: 1.4),
        ),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s / 2);
    final radius = s * 0.42;
    final stroke = s * 0.19;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.85, false, paint);
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.35, 1.38, false, paint);
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.72, 1.65, false, paint);
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.1, 0.85, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s * 0.52, s * 0.5), Offset(s * 0.9, s * 0.5), barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

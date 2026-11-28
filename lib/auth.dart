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

  const AuthScreen({
    super.key,
    required this.theme,
    required this.onThemeChanged,
    required this.onAuthenticated,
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

  void _sendOtp() {
    final phone = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ادخل رقم موبايل صحيح مكوّن من 11 رقم')),
      );
      return;
    }
    setState(() {
      _awaitingOtp = true;
      _otpCtrl.text = '1994';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('رمز التحقق السريع: 1994')),
    );
  }

  void _verifyPhone() {
    final code = _otpCtrl.text.trim();
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ادخل رمز التحقق المكوّن من 4 أرقام')),
      );
      return;
    }
    final name = _nameCtrl.text.trim().isEmpty ? 'عميل أبو سته' : _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    widget.onAuthenticated(AuthResult(
      method: 'phone',
      name: name,
      phone: phone,
      email: '',
    ));
  }

  void _openGoogleSheet() {
    final gName = TextEditingController();
    final gEmail = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final bottom = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, 22 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(4)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const SizedBox(width: 24, height: 24, child: CustomPaint(painter: _GoogleLogoPainter())),
                  const SizedBox(width: 10),
                  Text('الدخول بحساب Google',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: cs.onSurface)),
                ],
              ),
              const SizedBox(height: 6),
              Text('سجّل اسمك وبريدك في Google لحفظ طلباتك ونقاطك.',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              const SizedBox(height: 14),
              TextField(
                controller: gName,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: gEmail,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'example@gmail.com',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  final email = gEmail.text.trim();
                  if (!email.contains('@')) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('ادخل بريد Gmail صحيح')),
                    );
                    return;
                  }
                  final name = gName.text.trim().isEmpty
                      ? email.split('@').first
                      : gName.text.trim();
                  Navigator.pop(ctx);
                  widget.onAuthenticated(AuthResult(
                    method: 'google',
                    name: name,
                    phone: '',
                    email: email,
                  ));
                },
                child: const Text('متابعة بحساب Google'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: brandGold.withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'تأسست ١٩٩٤ · أسيوط',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: cs.onSurface),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      final next = widget.theme == ThemeMode.light
                          ? ThemeMode.dark
                          : widget.theme == ThemeMode.dark
                              ? ThemeMode.system
                              : ThemeMode.light;
                      widget.onThemeChanged(next);
                    },
                    icon: Icon(themeIcon(widget.theme)),
                    tooltip: themeLabel(widget.theme),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    colors: dark
                        ? [const Color(0xFF2B1214), espressoCard]
                        : [brandRed, brandRedDeep],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: brandRed.withValues(alpha: dark ? .18 : .26),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: creamBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: brandGoldSoft, width: 2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset('assets/icon/app_icon.png', width: 76, height: 76),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'أبو سته للحوم والدواجن',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'إدارة / سيد أبو ستة · الميدوب، أسيوط',
                      style: TextStyle(color: brandGoldSoft.withValues(alpha: .95), fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'لحوم بلدية · دواجن طازجة يومياً · مصنعات بيتي',
                      style: TextStyle(color: Colors.white.withValues(alpha: .82), fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: cs.outlineVariant.withValues(alpha: .65)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: dark ? .25 : .05),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _awaitingOtp ? 'تأكيد رقم الموبايل' : 'أهلاً بك، سجّل دخولك',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: cs.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _awaitingOtp
                          ? 'أدخل رمز التحقق المرسل إلى ${_phoneCtrl.text}'
                          : 'سجّل برقم الهاتف أو بحساب Google للطلب السريع وتتبع المندوب.',
                      style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    if (!_awaitingOtp) ...[
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'الاسم (اختياري)',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          labelText: 'رقم الهاتف',
                          hintText: '01xxxxxxxxx',
                          prefixIcon: const Icon(Icons.phone_android_outlined),
                          suffixText: '+20',
                          suffixStyle: TextStyle(fontWeight: FontWeight.w900, color: cs.primary),
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: _sendOtp,
                        icon: const Icon(Icons.sms_outlined, size: 18),
                        label: const Text('تسجيل الدخول برقم الهاتف'),
                        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      ),
                    ] else ...[
                      TextField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 4,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 12),
                        decoration: const InputDecoration(
                          labelText: 'رمز التحقق (4 أرقام)',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _verifyPhone,
                        icon: const Icon(Icons.verified_user_outlined, size: 18),
                        label: const Text('تأكيد والدخول للمتجر'),
                        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _awaitingOtp = false),
                        child: const Text('تغيير رقم الهاتف'),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: Divider(color: cs.outlineVariant)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('أو', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                        ),
                        Expanded(child: Divider(color: cs.outlineVariant)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: _openGoogleSheet,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        backgroundColor: dark ? espressoSoft : Colors.white,
                        side: BorderSide(color: cs.outlineVariant),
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
                            style: TextStyle(fontWeight: FontWeight.w800, color: cs.onSurface, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => widget.onAuthenticated(const AuthResult(
                  method: 'guest',
                  name: 'زائر',
                  phone: '',
                  email: '',
                )),
                icon: const Icon(Icons.arrow_back_rounded, size: 17),
                label: const Text('تخطي وتصفح المنتجات الآن'),
              ),
            ],
          ),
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

    // Red top
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.85, false, paint);
    // Yellow left
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.35, 1.38, false, paint);
    // Green bottom
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.72, 1.65, false, paint);
    // Blue right
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.1, 0.85, false, paint);

    // Blue crossbar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s * 0.52, s * 0.5), Offset(s * 0.9, s * 0.5), barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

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

  const AuthScreen({
    super.key,
    required this.onGoogle,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _googleBusy = false;
  String? _error;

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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error =
            'تعذر تسجيل الدخول عبر Google. تحقق من الاتصال بالإنترنت وإعداد الحساب ثم أعد المحاولة.';
      });
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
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
                        'أهلاً بك في أبو سته',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'سجّل الدخول بأمان باستخدام حساب Google للمتابعة إلى المتجر وطلباتك.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 22),
                      if (_error != null) ...[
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
                            _error!,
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
                      OutlinedButton(
                        key: const ValueKey('google-sign-in'),
                        onPressed: _googleBusy ? null : _signInWithGoogle,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          backgroundColor: dark ? espressoSoft : Colors.white,
                          side: BorderSide(
                            color: dark
                                ? const Color(0xFF4A3A34)
                                : const Color(0xFFEBDCC9),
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
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            else
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CustomPaint(
                                  painter: _GoogleLogoPainter(),
                                ),
                              ),
                            const SizedBox(width: 10),
                            Text(
                              _googleBusy
                                  ? 'جارٍ فتح Google…'
                                  : 'المتابعة بحساب Google',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: cs.onSurface,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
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

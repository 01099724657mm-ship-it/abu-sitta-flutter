import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';
import 'theme.dart';

Future<void> openExternalLink(
    String url, BuildContext context, String errorText) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorText)));
    }
  }
}

class ProductImage extends StatelessWidget {
  final String image;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;

  const ProductImage({
    super.key,
    required this.image,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  Widget _fallback(ColorScheme cs) => Container(
        width: width,
        height: height,
        color: cs.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(Icons.restaurant_menu, size: 34, color: cs.primary),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget img;
    if (image.startsWith('http://') || image.startsWith('https://')) {
      img = Image.network(
        image,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(cs),
      );
    } else if (image.startsWith('data:image')) {
      try {
        final bytes = Uint8List.fromList(base64Decode(image.split(',').last));
        img = Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _fallback(cs),
        );
      } catch (_) {
        img = _fallback(cs);
      }
    } else {
      img = Image.asset(
        image,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(cs),
      );
    }
    return ClipRRect(borderRadius: borderRadius, child: img);
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? badge;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader(
      {super.key, required this.title, this.badge, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
              color: cs.primary, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 9),
        Text(title,
            style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w900,
                color: cs.onSurface)),
        if (badge != null) ...[
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: brandGold.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(badge!,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface)),
          ),
        ],
        const Spacer(),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(action!,
                style: TextStyle(
                    color: cs.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 12)),
          ),
      ],
    );
  }
}

class QtyPill extends StatelessWidget {
  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final bool compact;

  const QtyPill({
    super.key,
    required this.qty,
    required this.onMinus,
    required this.onPlus,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      height: compact ? 30 : 34,
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onMinus,
            borderRadius: BorderRadius.circular(11),
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: compact ? 7 : 9, vertical: 5),
              child: Icon(Icons.remove,
                  size: compact ? 14 : 16, color: cs.onPrimary),
            ),
          ),
          Text(
            '$qty',
            style: TextStyle(
              color: cs.onPrimary,
              fontWeight: FontWeight.w900,
              fontSize: compact ? 11.5 : 13,
            ),
          ),
          InkWell(
            onTap: onPlus,
            borderRadius: BorderRadius.circular(11),
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: compact ? 7 : 9, vertical: 5),
              child:
                  Icon(Icons.add, size: compact ? 14 : 16, color: cs.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final int cartQty;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onOpen;
  final double imageHeight;

  const ProductCard({
    super.key,
    required this.product,
    required this.cartQty,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
    this.imageHeight = 122,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .22 : .04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(7, 7, 7, 0),
              child: Stack(
                children: [
                  ProductImage(
                    image: product.image,
                    height: imageHeight,
                    width: double.infinity,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  if (product.popular)
                    Positioned(
                      top: 7,
                      right: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: brandGold,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'الأكثر طلباً',
                          style: TextStyle(
                              color: charcoal,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Material(
                      color: cs.surface.withValues(alpha: .92),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onFavorite,
                        child: Padding(
                          padding: const EdgeInsets.all(5.5),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? brandRed : cs.onSurfaceVariant,
                            size: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 8, 11, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          color: cs.onSurface),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            product.unit,
                            style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurfaceVariant),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          product.category,
                          style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: brandGold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      product.desc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 10,
                          height: 1.4,
                          color: cs.onSurfaceVariant),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: RichText(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              style: TextStyle(
                                  fontFamily: 'Cairo', color: cs.primary),
                              children: [
                                TextSpan(
                                  text: '${product.price} ',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15.5),
                                ),
                                const TextSpan(
                                  text: 'ج.م',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (cartQty > 0)
                          QtyPill(
                              qty: cartQty,
                              onMinus: onRemove,
                              onPlus: onAdd,
                              compact: true)
                        else
                          InkWell(
                            onTap: onAdd,
                            borderRadius: BorderRadius.circular(11),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: cs.primary,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(Icons.add,
                                  size: 18, color: cs.onPrimary),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WideProductCard extends StatelessWidget {
  final Product product;
  final int cartQty;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onOpen;

  const WideProductCard({
    super.key,
    required this.product,
    required this.cartQty,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .22 : .04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 9, 9, 0),
              child: Stack(
                children: [
                  ProductImage(
                    image: product.image,
                    height: 168,
                    width: double.infinity,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: charcoal.withValues(alpha: .78),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        '${product.category} · ${product.unit}',
                        style: const TextStyle(
                            color: brandGoldSoft,
                            fontSize: 10,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Material(
                      color: cs.surface.withValues(alpha: .92),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onFavorite,
                        child: Padding(
                          padding: const EdgeInsets.all(7),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? brandRed : cs.onSurfaceVariant,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 11, 14, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15.5,
                              color: cs.onSurface),
                        ),
                      ),
                      if (product.popular)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: brandGold.withValues(alpha: .18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('مميز',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: brandGold)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product.desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12, height: 1.5, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      Text(
                        '${product.price} ج.م',
                        style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            color: cs.primary),
                      ),
                      Text(
                        ' / ${product.unit}',
                        style:
                            TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                      ),
                      const Spacer(),
                      if (cartQty > 0)
                        QtyPill(qty: cartQty, onMinus: onRemove, onPlus: onAdd)
                      else
                        FilledButton.icon(
                          onPressed: onAdd,
                          icon: const Icon(Icons.add_shopping_cart, size: 16),
                          label: const Text('اختر الكمية'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Menu page header — near-black bar with a bright red wave (mockup)   */
/* ------------------------------------------------------------------ */

class MenuHeader extends StatelessWidget {
  final String title;
  final int cartCount;
  final VoidCallback onBack;
  final VoidCallback onCart;
  final VoidCallback onFavorites;

  const MenuHeader({
    super.key,
    required this.title,
    required this.cartCount,
    required this.onBack,
    required this.onCart,
    required this.onFavorites,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? Colors.white : ink;
    return CustomPaint(
      painter: _MenuWavePainter(dark: dark),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    Material(
                      color: brandRed,
                      shape: const CircleBorder(),
                      elevation: 6,
                      shadowColor: brandRed.withValues(alpha: .5),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onBack,
                        child: const Padding(
                          padding: EdgeInsets.all(9),
                          child: Icon(Icons.arrow_back_rounded,
                              color: Colors.white, size: 22),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: fg,
                          fontWeight: FontWeight.w900,
                          fontSize: 25,
                          letterSpacing: -.4,
                          shadows: dark
                              ? [
                                  Shadow(
                                    color: brandRed.withValues(alpha: .45),
                                    blurRadius: 18,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                    InkResponse(
                      onTap: onFavorites,
                      radius: 22,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(Icons.favorite_border_rounded,
                            color: fg, size: 22),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Badge(
                      isLabelVisible: cartCount > 0,
                      backgroundColor: brandRed,
                      textColor: Colors.white,
                      label: Text(
                        '$cartCount',
                        style: const TextStyle(
                            fontSize: 9, fontWeight: FontWeight.w900),
                      ),
                      child: InkResponse(
                        onTap: onCart,
                        radius: 24,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(Icons.shopping_cart_outlined,
                              color: fg, size: 24),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _MenuWavePainter extends CustomPainter {
  final bool dark;
  const _MenuWavePainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = dark ? const Color(0xFF070404) : creamSoft,
    );

    // Faint watermarks floating in the empty part of the bar.
    final hair = Paint()
      ..color =
          (dark ? Colors.white : brandRed).withValues(alpha: dark ? .06 : .07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    _drawLeaf(canvas, Offset(w * .72, h * .16), h * .10, hair);
    _drawLeaf(canvas, Offset(w * .18, h * .30), h * .08, hair);
    _drawLeaf(canvas, Offset(w * .46, h * .10), h * .06, hair);

    // Red ribbon across the bottom of the bar: thick at the edges,
    // thin in the middle (the mockup's asymmetric swoosh).
    final ribbon = Path()
      ..moveTo(0, h * .66)
      ..quadraticBezierTo(w * .22, h * .86, w * .5, h * .90)
      ..quadraticBezierTo(w * .78, h * .84, w, h * .64)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      ribbon,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [Color(0xFFF01D24), brandRed, brandRedDeep],
        ).createShader(Rect.fromLTWH(0, h * .55, w, h * .45)),
    );

    // A deeper red shadow just above the ribbon for depth.
    final shadow = Path()
      ..moveTo(0, h * .58)
      ..quadraticBezierTo(w * .22, h * .78, w * .5, h * .82)
      ..quadraticBezierTo(w * .78, h * .76, w, h * .56)
      ..lineTo(w, h * .66)
      ..quadraticBezierTo(w * .78, h * .86, w * .5, h * .90)
      ..quadraticBezierTo(w * .22, h * .86, 0, h * .66)
      ..close();
    canvas.drawPath(
      shadow,
      Paint()..color = brandRedDeep.withValues(alpha: dark ? .55 : .30),
    );
  }

  @override
  bool shouldRepaint(covariant _MenuWavePainter old) => old.dark != dark;
}

/* ------------------------------------------------------------------ */
/* Faint food-leaf watermarks scattered on the menu backdrop           */
/* ------------------------------------------------------------------ */

class MenuBackdrop extends StatelessWidget {
  const MenuBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      painter: _MenuBackdropPainter(dark: dark),
      child: const SizedBox.expand(),
    );
  }
}

class _MenuBackdropPainter extends CustomPainter {
  final bool dark;
  const _MenuBackdropPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final ink = Paint()
      ..color =
          (dark ? Colors.white : brandRed).withValues(alpha: dark ? .055 : .06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    _drawLeaf(canvas, Offset(w * .07, h * .08), 16, ink);
    _drawLeaf(canvas, Offset(w * .86, h * .13), 14, ink);
    _drawLeaf(canvas, Offset(w * .95, h * .30), 18, ink);
    _drawLeaf(canvas, Offset(w * .52, h * .22), 15, ink);
    _drawLeaf(canvas, Offset(w * .70, h * .52), 18, ink);
    _drawLeaf(canvas, Offset(w * .10, h * .55), 17, ink);
    _drawLeaf(canvas, Offset(w * .12, h * .68), 15, ink);
    _drawLeaf(canvas, Offset(w * .92, h * .82), 16, ink);
    _drawLeaf(canvas, Offset(w * .30, h * .78), 14, ink);
    _drawDrumstick(canvas, Offset(w * .22, h * .30), 17, ink);
    _drawDrumstick(canvas, Offset(w * .82, h * .62), 16, ink);
    _drawDrumstick(canvas, Offset(w * .78, h * .92), 15, ink);
    _drawChicken(canvas, Offset(w * .45, h * .62), 22, ink);
    _drawChicken(canvas, Offset(w * .05, h * .90), 19, ink);
  }

  @override
  bool shouldRepaint(covariant _MenuBackdropPainter old) => old.dark != dark;
}

void _drawLeaf(Canvas canvas, Offset center, double radius, Paint paint) {
  final path = Path()
    ..moveTo(center.dx, center.dy - radius)
    ..cubicTo(center.dx + radius, center.dy - radius * .6, center.dx + radius,
        center.dy + radius * .6, center.dx, center.dy + radius)
    ..cubicTo(center.dx - radius, center.dy + radius * .6, center.dx - radius,
        center.dy - radius * .6, center.dx, center.dy - radius)
    ..close();
  canvas.drawPath(path, paint);
  canvas.drawLine(
    Offset(center.dx, center.dy - radius * .8),
    Offset(center.dx, center.dy + radius * .8),
    paint,
  );
}

void _drawDrumstick(Canvas canvas, Offset center, double radius, Paint paint) {
  final path = Path()
    ..addOval(Rect.fromCircle(center: center, radius: radius))
    ..moveTo(center.dx - radius * .5, center.dy + radius * .5)
    ..lineTo(center.dx - radius * 1.5, center.dy + radius * 1.6);
  canvas.drawPath(path, paint);
}

void _drawChicken(Canvas canvas, Offset center, double radius, Paint paint) {
  // Plump body + head + comb + legs, drawn as a light outline.
  final body = Path()
    ..addOval(Rect.fromCenter(
      center: Offset(center.dx, center.dy + radius * .15),
      width: radius * 2.4,
      height: radius * 1.9,
    ));
  final head = Path()
    ..addOval(Rect.fromCircle(
      center: Offset(center.dx + radius * .78, center.dy - radius * .72),
      radius: radius * .50,
    ));
  final comb = Path()
    ..moveTo(center.dx + radius * .50, center.dy - radius * 1.10)
    ..quadraticBezierTo(center.dx + radius * .75, center.dy - radius * 1.55,
        center.dx + radius * .95, center.dy - radius * 1.12);
  final legs = Path()
    ..moveTo(center.dx - radius * .10, center.dy + radius * 1.05)
    ..lineTo(center.dx - radius * .20, center.dy + radius * 1.45)
    ..moveTo(center.dx + radius * .28, center.dy + radius * 1.05)
    ..lineTo(center.dx + radius * .38, center.dy + radius * 1.45);
  canvas.drawPath(body, paint);
  canvas.drawPath(head, paint);
  canvas.drawPath(comb, paint);
  canvas.drawPath(legs, paint);
}

/* ------------------------------------------------------------------ */
/* Small capsule used for filter / sort actions                        */
/* ------------------------------------------------------------------ */

class MenuPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool iconAfter;

  const MenuPill({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.iconAfter = false,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? const Color(0xFF151010) : creamCard,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: dark ? const Color(0xFF2A1A1A) : const Color(0xFFEEDFD0),
              width: 1.1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!iconAfter) ...[
                Icon(icon, size: 16, color: dark ? Colors.white : ink),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  color: dark ? Colors.white : ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (iconAfter) ...[
                const SizedBox(width: 8),
                Icon(icon, size: 16, color: dark ? Colors.white : ink),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Menu page product card — mockup style (centered title, price row)   */
/* ------------------------------------------------------------------ */

class MenuProductCard extends StatelessWidget {
  final Product product;
  final int cartQty;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onOpen;

  const MenuProductCard({
    super.key,
    required this.product,
    required this.cartQty,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF100A0A) : creamCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color:
              dark ? brandRed.withValues(alpha: .35) : const Color(0xFFF1E2D3),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: brandRed.withValues(alpha: dark ? .38 : .10),
            blurRadius: 30,
            spreadRadius: 1,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ProductImage(
                  image: product.image,
                  height: 228,
                  width: double.infinity,
                  borderRadius: BorderRadius.zero,
                ),
                Positioned(
                  top: 18,
                  left: 18,
                  child: Material(
                    color: brandRed,
                    shape: const CircleBorder(),
                    elevation: 5,
                    shadowColor: brandRed.withValues(alpha: .5),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onFavorite,
                      child: Padding(
                        padding: const EdgeInsets.all(9),
                        child: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ),
                if (product.popular)
                  Positioned(
                    top: 18,
                    right: 18,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC400),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'الأكثر طلباً',
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 11,
                                fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.local_fire_department_rounded,
                              color: brandRed, size: 15),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    product.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: dark ? Colors.white : ink),
                  ),
                  if (product.desc.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      product.desc,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12.5,
                          color: dark ? const Color(0xFFA79B93) : mutedInk),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Divider(
                    height: 1,
                    color: dark
                        ? const Color(0xFF2A1A1A)
                        : const Color(0xFFEADCCB),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        '${product.price}',
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: dark ? Colors.white : ink),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'ج.م',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: dark ? brandRedLight : brandRed,
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Container(
                            width: 1,
                            height: 44,
                            color: dark
                                ? const Color(0xFF332222)
                                : const Color(0xFFE0D2C2),
                          ),
                        ),
                      ),
                      if (cartQty > 0)
                        QtyPill(qty: cartQty, onMinus: onRemove, onPlus: onAdd)
                      else
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: brandRed.withValues(alpha: .38),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Material(
                            color: brandRed,
                            borderRadius: BorderRadius.circular(30),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(30),
                              onTap: onAdd,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 12),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.shopping_cart_rounded,
                                        color: Colors.white, size: 19),
                                    SizedBox(width: 8),
                                    Text(
                                      'أضف للسلة',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Bottom navigation — raised active circle on a soft white pill       */
/* ------------------------------------------------------------------ */

class BasitNavDestination {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const BasitNavDestination(this.icon, this.activeIcon, this.label);
}

class BasitBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  final List<BasitNavDestination> destinations;

  const BasitBottomNav({
    super.key,
    required this.index,
    required this.onSelect,
    required this.destinations,
  });

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette.of(context);
    final children = <Widget>[];
    for (var i = 0; i < destinations.length; i++) {
      if (i > 0) children.add(const _NavDivider());
      children.add(
        Expanded(
          child: _NavItem(
            destination: destinations[i],
            selected: i == index,
            onTap: () => onSelect(i),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: SizedBox(
        height: 92,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 14,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: pal.dark
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF170C0C), Color(0xFF070303)],
                        )
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFFCF7), Color(0xFFF6EADB)],
                        ),
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(
                    color: const Color(0xFFE01A1F),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: pal.dark
                          ? const Color(0x66B8080E)
                          : const Color(0x22B8080E),
                      blurRadius: 22,
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: pal.dark
                          ? const Color(0x66000000)
                          : const Color(0x14000000),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
              ),
            ),
            Row(children: children),
          ],
        ),
      ),
    );
  }
}

class _NavDivider extends StatelessWidget {
  const _NavDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1.2,
      height: 30,
      margin: const EdgeInsets.only(top: 38),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00E01A1F), Color(0xFFE01A1F), Color(0x00E01A1F)],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final BasitNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(34)),
        ),
        child: SizedBox(
          height: 92,
          child: Center(
            child: selected
                ? Container(
                    width: 66,
                    height: 66,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFF2A31), Color(0xFF9E0509)],
                      ),
                      border: Border.fromBorderSide(
                        BorderSide(color: Color(0x66FFD9A0), width: 1.2),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x99E01A1F),
                          blurRadius: 22,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: Color(0x99000000),
                          blurRadius: 12,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(destination.activeIcon,
                            size: 26, color: Colors.white),
                        const SizedBox(height: 1),
                        Text(
                          destination.label,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 10.5,
                            height: 1.1,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(destination.icon,
                          size: 27,
                          color:
                              AppPalette.of(context).dark ? Colors.white : ink),
                      const SizedBox(height: 3),
                      Text(
                        destination.label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11.5,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          color: AppPalette.of(context).text,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class ShopBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final String cta;
  final String image;
  final IconData? leadingIcon;
  final VoidCallback? onTap;
  final double height;

  const ShopBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.image,
    this.leadingIcon,
    this.onTap,
    this.height = 148,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          height: height,
          decoration: const BoxDecoration(gradient: redGradient),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: .9,
                  child: Image.asset(
                    image,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerLeft,
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        brandRedDeep.withValues(alpha: .96),
                        brandRed.withValues(alpha: .72),
                        brandRed.withValues(alpha: .10),
                      ],
                      stops: const [0, .52, 1],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        height: 1.25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 2,
                      style: TextStyle(
                        color: brandGoldSoft.withValues(alpha: .95),
                        fontSize: 11.5,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: brandGold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (leadingIcon != null) ...[
                            Icon(leadingIcon, size: 13, color: charcoal),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            cta,
                            style: const TextStyle(
                              color: charcoal,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Icon(Icons.chevron_left_rounded,
                              size: 15, color: charcoal),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Square department card with a photo, a title and a round arrow.
class CategoryTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String image;
  final VoidCallback onTap;
  final double height;

  const CategoryTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.onTap,
    this.height = 96,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ProductImage(image: image, borderRadius: BorderRadius.zero),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [Color(0xE0140809), Color(0x00140809)],
                    stops: [0, .85],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: brandRed,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.chevron_left_rounded,
                          color: Colors.white, size: 19),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: .82),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small red ribbon that shows a real discount percentage.
class DiscountRibbon extends StatelessWidget {
  final int percent;
  final bool large;

  const DiscountRibbon({super.key, required this.percent, this.large = false});

  @override
  Widget build(BuildContext context) {
    if (percent <= 0) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 10 : 7,
        vertical: large ? 6 : 3,
      ),
      decoration: const BoxDecoration(
        color: brandRed,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(6),
          bottomLeft: Radius.circular(6),
          topRight: Radius.circular(2),
          bottomRight: Radius.circular(2),
        ),
      ),
      child: Text(
        'خصم $percent%',
        style: TextStyle(
          color: Colors.white,
          fontSize: large ? 11 : 9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

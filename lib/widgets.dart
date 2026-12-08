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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
          child: Row(
            children: [
              Material(
                color: brandRed,
                shape: const CircleBorder(),
                elevation: 6,
                shadowColor: brandRed.withValues(alpha: .45),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBack,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.arrow_back_rounded,
                        color: Colors.white, size: 21),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w900,
                    fontSize: 21,
                  ),
                ),
              ),
              IconButton(
                onPressed: onFavorites,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                icon: Icon(Icons.favorite_border_rounded, color: fg, size: 22),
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
                    child: Icon(Icons.shopping_bag_outlined,
                        color: fg, size: 23),
                  ),
                ),
              ),
            ],
          ),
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
      Paint()..color = dark ? const Color(0xFF0A0505) : creamSoft,
    );

    // Faint decorative rings in the empty part of the bar.
    final hair = Paint()
      ..color = (dark ? Colors.white : brandRed)
          .withValues(alpha: dark ? .05 : .06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(Offset(w * .78, h * .08), h * .24, hair);
    canvas.drawCircle(Offset(w * .12, h * .24), h * .16, hair);

    // Softer darker wave behind the bright one.
    final back = Path()
      ..moveTo(0, h * .74)
      ..cubicTo(w * .20, h * .58, w * .32, h * 1.02, w * .55, h * .90)
      ..cubicTo(w * .76, h * .80, w * .86, h * .64, w, h * .74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      back,
      Paint()..color = brandRedDeep.withValues(alpha: dark ? .55 : .32),
    );

    // Bright red wave along the bottom edge.
    final front = Path()
      ..moveTo(0, h * .84)
      ..cubicTo(w * .16, h * .72, w * .28, h * 1.04, w * .50, h * .93)
      ..cubicTo(w * .72, h * .83, w * .84, h * .72, w, h * .82)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      front,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [Color(0xFFF01D24), brandRed, brandRedDeep],
        ).createShader(Rect.fromLTWH(0, h * .6, w, h * .4)),
    );
  }

  @override
  bool shouldRepaint(covariant _MenuWavePainter old) => old.dark != dark;
}

/* ------------------------------------------------------------------ */
/* Small dark capsule used for filter / sort actions                   */
/* ------------------------------------------------------------------ */

class MenuPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;

  const MenuPill({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: active
          ? brandRed
          : (dark ? const Color(0xFF1A1010) : creamCard),
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: active
                  ? brandRed
                  : (dark
                      ? const Color(0xFF2C1818)
                      : const Color(0xFFEEDFD0)),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 15, color: active ? Colors.white : brandRedLight),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: active
                      ? Colors.white
                      : (dark ? Colors.white : ink),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Menu page product card — single column, large image, mockup style   */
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
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: dark ? espressoCard : creamCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: dark ? const Color(0xFF2A1414) : const Color(0xFFF1E2D3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .45 : .08),
            blurRadius: 22,
            offset: const Offset(0, 10),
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
                  height: 215,
                  width: double.infinity,
                  borderRadius: BorderRadius.zero,
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Material(
                    color: brandRed,
                    shape: const CircleBorder(),
                    elevation: 4,
                    shadowColor: brandRed.withValues(alpha: .45),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onFavorite,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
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
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD600),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'الأكثر طلباً',
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.local_fire_department_rounded,
                              color: Colors.black, size: 14),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: cs.onSurface),
                  ),
                  if (product.desc.trim().isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      product.desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12, color: cs.onSurfaceVariant),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    color: dark
                        ? const Color(0xFF2A1818)
                        : const Color(0xFFF0E3D6),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        '${product.price}',
                        style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            color: dark ? Colors.white : ink),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'ج.م',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: dark ? brandRedLight : brandRed,
                        ),
                      ),
                      const Spacer(),
                      if (cartQty > 0)
                        QtyPill(qty: cartQty, onMinus: onRemove, onPlus: onAdd)
                      else
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: brandRed.withValues(alpha: .35),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Material(
                            color: dark ? brandRedLight : brandRed,
                            borderRadius: BorderRadius.circular(30),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(30),
                              onTap: onAdd,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 9),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'أضف للسلة',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(Icons.shopping_bag_outlined,
                                        color: Colors.white, size: 16),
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
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: SizedBox(
        height: 92,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 18,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(48),
                  border: Border.all(color: cs.outlineVariant, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: dark ? .36 : .17),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < destinations.length; i++)
                  Expanded(
                    child: _NavItem(
                      destination: destinations[i],
                      selected: i == index,
                      onTap: () => onSelect(i),
                    ),
                  ),
              ],
            ),
          ],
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
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final inactiveColor = cs.onSurfaceVariant;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(42),
        child: SizedBox(
          height: 92,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              if (selected) ...[
                Positioned(
                  top: -3,
                  child: Container(
                    width: 72,
                    height: 72,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: dark ? espressoSoft : const Color(0xFFE7E7E7),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                            dark ? cs.outlineVariant : const Color(0xFFB8B8B8),
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x44000000),
                          blurRadius: 9,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: dark ? cs.primary : brandRed,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        destination.activeIcon,
                        size: 31,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 70,
                  left: 2,
                  right: 2,
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: cs.primary,
                    ),
                  ),
                ),
              ] else ...[
                Positioned(
                  top: 20,
                  left: 2,
                  right: 2,
                  child: Column(
                    children: [
                      Icon(destination.icon, size: 34, color: inactiveColor),
                      const SizedBox(height: 8),
                      Text(
                        destination.label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: inactiveColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Shared shop building blocks                                         */
/* ------------------------------------------------------------------ */

/// Big red promotional banner with a product photo on one side.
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

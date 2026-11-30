import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';
import 'theme.dart';

Future<void> openExternalLink(String url, BuildContext context, String errorText) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText)));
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

  const SectionHeader({super.key, required this.title, this.badge, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 9),
        Text(title, style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: cs.onSurface)),
        if (badge != null) ...[
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: brandGold.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(badge!, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: cs.onSurface)),
          ),
        ],
        const Spacer(),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(action!, style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800, fontSize: 12)),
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
              padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 9, vertical: 5),
              child: Icon(Icons.remove, size: compact ? 14 : 16, color: cs.onPrimary),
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
              padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 9, vertical: 5),
              child: Icon(Icons.add, size: compact ? 14 : 16, color: cs.onPrimary),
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
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: brandGold,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'الأكثر طلباً',
                          style: TextStyle(color: charcoal, fontSize: 8.5, fontWeight: FontWeight.w900),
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
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: cs.onSurface),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            product.unit,
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: cs.onSurfaceVariant),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          product.category,
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: brandGold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      product.desc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, height: 1.4, color: cs.onSurfaceVariant),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: RichText(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              style: TextStyle(fontFamily: 'Cairo', color: cs.primary),
                              children: [
                                TextSpan(
                                  text: '${product.price} ',
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5),
                                ),
                                const TextSpan(
                                  text: 'ج.م',
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 10.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (cartQty > 0)
                          QtyPill(qty: cartQty, onMinus: onRemove, onPlus: onAdd, compact: true)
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
                              child: Icon(Icons.add, size: 18, color: cs.onPrimary),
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
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: charcoal.withValues(alpha: .78),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        '${product.category} · ${product.unit}',
                        style: const TextStyle(color: brandGoldSoft, fontSize: 10, fontWeight: FontWeight.w800),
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
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, color: cs.onSurface),
                        ),
                      ),
                      if (product.popular)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: brandGold.withValues(alpha: .18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('مميز', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: brandGold)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product.desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, height: 1.5, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      Text(
                        '${product.price} ج.م',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: cs.primary),
                      ),
                      Text(
                        ' / ${product.unit}',
                        style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                      ),
                      const Spacer(),
                      if (cartQty > 0)
                        QtyPill(qty: cartQty, onMinus: onRemove, onPlus: onAdd)
                      else
                        FilledButton.icon(
                          onPressed: onAdd,
                          icon: const Icon(Icons.add_shopping_cart, size: 16),
                          label: const Text('أضف للسلة'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
/* Bottom navigation — floating white pill, red active item            */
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? espressoCard : Colors.white;
    final inactiveColor = dark ? const Color(0xFFB7AAA0) : const Color(0xFF8C8C8C);
    final activeColor = dark ? brandRedLight : brandRed;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: dark ? const Color(0xFF352C28) : const Color(0xFFF1E4D3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? .38 : .09),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < destinations.length; i++)
              Expanded(
                child: _NavItem(
                  destination: destinations[i],
                  selected: i == index,
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  onTap: () => onSelect(i),
                ),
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
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.destination,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: 50,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? activeColor : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: activeColor.withValues(alpha: .35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                selected ? destination.activeIcon : destination.icon,
                size: 23,
                color: selected ? Colors.white : inactiveColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              destination.label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                color: selected ? activeColor : inactiveColor,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: selected ? 16 : 0,
              height: 2.5,
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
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
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                          const Icon(Icons.chevron_left_rounded, size: 15, color: charcoal),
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

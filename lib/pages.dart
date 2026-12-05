import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

/* ------------------------------------------------------------------ */
/* Shared design pieces (matching the supplied screens)                */
/* ------------------------------------------------------------------ */

class _BlushBackdrop extends StatelessWidget {
  const _BlushBackdrop();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: dark
                      ? [espressoCard, espressoBg]
                      : [const Color(0xFFFFEDE4), creamBg],
                  stops: const [0, .32],
                ),
              ),
            ),
            Positioned(
              top: -90,
              right: -60,
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: brandRed.withValues(alpha: dark ? .12 : .045),
                ),
              ),
            ),
            Positioned(
              top: 40,
              left: -80,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: brandRed.withValues(alpha: dark ? .08 : .03),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final int badge;
  final bool plain;
  final double size;

  const _RoundIcon({
    required this.icon,
    this.onTap,
    this.badge = 0,
    this.plain = false,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg =
        plain ? Colors.transparent : (dark ? espressoSoft : Colors.white);
    final fg = dark ? const Color(0xFFF6EFE7) : brandRed;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: bg,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(icon, size: size * .48, color: fg),
                if (badge > 0)
                  Positioned(
                    top: 3,
                    right: 3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4.5, vertical: 1),
                      constraints: const BoxConstraints(minWidth: 15),
                      decoration: BoxDecoration(
                        color: brandRed,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      child: Text(
                        badge > 9 ? '9+' : '$badge',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          height: 1.35,
                        ),
                      ),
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

class _StoreTopBar extends StatelessWidget {
  final ShopCatalog catalog;
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onNotifications;
  final VoidCallback onCart;
  final int cartCount;
  final int unread;

  const _StoreTopBar({
    required this.catalog,
    required this.theme,
    required this.onThemeChanged,
    required this.onNotifications,
    required this.onCart,
    required this.cartCount,
    required this.unread,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 2),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                color: dark ? espressoSoft : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: brandGold.withValues(alpha: .85), width: 1.3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? .25 : .06),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.asset(
                  'assets/icon/app_icon.png',
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ابو سته',
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    color: dark ? const Color(0xFFF6EFE7) : brandRed,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'أسيوط . الميدوب',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: dark
                        ? const Color(0xFFBBAFA4)
                        : const Color(0xFF8C6F63),
                  ),
                ),
              ],
            ),
            const Spacer(),
            _RoundIcon(
              icon: Icons.notifications_none_rounded,
              badge: unread,
              plain: true,
              size: 38,
              onTap: onNotifications,
            ),
            _RoundIcon(
              icon: themeIcon(theme),
              plain: true,
              size: 38,
              onTap: () {
                final next = theme == ThemeMode.light
                    ? ThemeMode.dark
                    : theme == ThemeMode.dark
                        ? ThemeMode.system
                        : ThemeMode.light;
                onThemeChanged(next);
              },
            ),
            _RoundIcon(
              icon: Icons.shopping_bag_outlined,
              badge: cartCount,
              plain: true,
              size: 38,
              onTap: onCart,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  final String hint;
  final VoidCallback onTap;

  const _SearchPill({required this.hint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? espressoSoft : Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: dark ? const Color(0xFF352C28) : const Color(0xFFF3E7DC),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? .2 : .035),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: brandRed, size: 23),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hint,
                  textAlign: TextAlign.start,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: dark
                        ? const Color(0xFFBBAFA4)
                        : const Color(0xFFB39C90),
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

class _GoldPill extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _GoldPill({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: brandGold,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: colorInk,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 3),
              const Icon(Icons.chevron_left_rounded, size: 16, color: colorInk),
            ],
          ),
        ),
      ),
    );
  }
}

const Color colorInk = Color(0xFF3A1D12);

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionTitle({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 4,
          height: 21,
          decoration: BoxDecoration(
            color: brandRed,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 17.5,
            fontWeight: FontWeight.w900,
            color: dark ? const Color(0xFFF6EFE7) : const Color(0xFF2A1A17),
          ),
        ),
        const Spacer(),
        if (actionLabel != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  Text(
                    actionLabel!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: brandRed,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.grid_view_rounded,
                      size: 15, color: brandRed),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Ribbon extends StatelessWidget {
  final int percent;

  const _Ribbon({required this.percent});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: brandRed,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(22),
          bottomLeft: Radius.circular(14),
          bottomRight: Radius.circular(4),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'خصم',
            style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                height: 1.2),
          ),
          Text(
            '$percent%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

int _offerPercent(Offer o) => o.oldPrice > o.price
    ? (((o.oldPrice - o.price) * 100) / o.oldPrice).round()
    : 0;

class _OfferCard extends StatelessWidget {
  final Offer offer;
  final VoidCallback onAdd;
  final VoidCallback? onOpen;
  final bool poster;

  const _OfferCard(
      {required this.offer,
      required this.onAdd,
      this.onOpen,
      this.poster = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final pct = _offerPercent(offer);
    final imageW = 118.0;

    if (poster) {
      return _buildPoster(context, cs, dark, pct);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: dark
            ? const LinearGradient(colors: [espressoCard, espressoSoft])
            : const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFFFFFBF4), Color(0xFFFDF0E3)],
              ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: dark ? const Color(0xFF352C28) : const Color(0xFFF4E4D5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .22 : .05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductImage(
                      image: offer.image,
                      width: imageW,
                      height: 146,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              offer.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.25,
                                fontWeight: FontWeight.w900,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              offer.desc,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                height: 1.4,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (offer.oldPrice > offer.price) ...[
                                  Text(
                                    '${offer.oldPrice} ج.م',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: cs.onSurfaceVariant,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  '${offer.price} ج.م',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: brandRed,
                                    height: 1.05,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Text(
                                    '/ باقة',
                                    style: TextStyle(
                                        fontSize: 9,
                                        color: cs.onSurfaceVariant),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Material(
                              color: brandRed,
                              borderRadius: BorderRadius.circular(99),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(99),
                                onTap: onAdd,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 13, vertical: 8),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.shopping_cart_outlined,
                                          size: 15, color: Colors.white),
                                      const SizedBox(width: 5),
                                      Text(
                                        'اختر الكمية',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: pct > 0 ? _Ribbon(percent: pct) : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildPoster(
      BuildContext context, ColorScheme cs, bool dark, int pct) {
    final bg = dark ? espressoCard : const Color(0xFFFDEEDB);
    final fallback = Container(
      color: dark ? espressoSoft : const Color(0xFFF2DFC9),
      alignment: Alignment.center,
      child: Icon(Icons.restaurant_menu,
          size: 34, color: brandRed.withValues(alpha: .7)),
    );
    final Widget photo = offer.image.startsWith('http')
        ? Image.network(offer.image,
            fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback)
        : Image.asset(offer.image,
            fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback);

    return Container(
      height: 172,
      decoration: BoxDecoration(
        gradient: dark
            ? const LinearGradient(colors: [espressoCard, espressoSoft])
            : const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFFFFF7EC), Color(0xFFFBE3C9)],
              ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: dark ? const Color(0xFF352C28) : const Color(0xFFF3DFC8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .22 : .06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(right: 0, top: 0, bottom: 0, width: 172, child: photo),
          Positioned(
            right: 146,
            top: 0,
            bottom: 0,
            width: 64,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [bg.withValues(alpha: 0), bg],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onOpen,
                child: const SizedBox.expand(),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.only(
                    left: 62, right: 176, top: 10, bottom: 52),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      offer.name,
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        color: dark
                            ? const Color(0xFFF6EFE7)
                            : const Color(0xFF2A1A17),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      offer.desc,
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        height: 1.3,
                        color: dark
                            ? const Color(0xFFBBAFA4)
                            : const Color(0xFF7C5A46),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${offer.price} ج.م',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: brandRed,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 14,
            bottom: 13,
            child: Material(
              color: brandRed,
              borderRadius: BorderRadius.circular(99),
              child: InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: onAdd,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.shopping_cart_outlined,
                          size: 15, color: Colors.white),
                      SizedBox(width: 5),
                      Text(
                        'حدد الكمية',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: pct > 0 ? _Ribbon(percent: pct) : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Home                                                                */
/* ------------------------------------------------------------------ */

class HomePage extends StatefulWidget {
  final ShopCatalog catalog;
  final String address;
  final String selectedSlot;
  final String userName;
  final Map<String, int> cartQtyByName;
  final Set<String> favorites;
  final bool syncing;
  final Future<void> Function() onRefresh;
  final Function(Product) onAdd;
  final Function(Product) onRemove;
  final Function(Product) onOpen;
  final ValueChanged<String> onToggleFavorite;
  final Function(Offer) onAddOffer;
  final Function(String category) goMenu;
  final ValueChanged<String> onOpenCategory;
  final VoidCallback onEditDelivery;
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenNotifications;
  final int cartCount;
  final int unreadAnnouncements;

  const HomePage({
    super.key,
    required this.catalog,
    required this.address,
    required this.selectedSlot,
    required this.userName,
    required this.cartQtyByName,
    required this.favorites,
    required this.syncing,
    required this.onRefresh,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
    required this.onToggleFavorite,
    required this.onAddOffer,
    required this.goMenu,
    required this.onOpenCategory,
    required this.onEditDelivery,
    required this.theme,
    required this.onThemeChanged,
    required this.onOpenCart,
    required this.onOpenNotifications,
    required this.cartCount,
    required this.unreadAnnouncements,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController _offersCtrl = PageController(viewportFraction: 1);
  int _offerIdx = 0;
  Timer? _timer;

  static const List<Map<String, String>> _chips = [
    {
      'label': 'الدواجن',
      'category': 'فراخ كاملة',
      'image': 'assets/products/chicken_whole.jpeg'
    },
    {
      'label': 'أجزاء الدجاج',
      'category': 'قطع الدواجن',
      'image': 'assets/products/chicken_thighs.jpg'
    },
    {
      'label': 'المصنعات',
      'category': 'مشويات ومصنعات',
      'image': 'assets/products/mortadella.jpg'
    },
    {'label': 'مجمدات', 'category': 'مفرزنات', 'image': ''},
  ];

  static const List<Map<String, String>> _tiles = [
    {
      'title': 'فراخ كاملة',
      'category': 'فراخ كاملة',
      'image': 'assets/products/chicken_whole.jpeg'
    },
    {
      'title': 'أوراك وبدبوس',
      'category': 'قطع الدواجن',
      'image': 'assets/products/chicken_thighs.jpg'
    },
    {
      'title': 'سجق ومرتديلا',
      'category': 'كفتة وسجق',
      'image': 'assets/products/sausage.jpg'
    },
    {
      'title': 'بانيه ومقرمشات',
      'category': 'مشويات ومصنعات',
      'image': 'assets/products/nuggets.jpg'
    },
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_offersCtrl.hasClients) return;
      final count = widget.catalog.offers.length;
      if (count < 2) return;
      final next = (_offerIdx + 1) % count;
      _offersCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _offersCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final offers = widget.catalog.offers;
    final popular =
        widget.catalog.products.where((p) => p.popular).take(8).toList();

    return Stack(
      children: [
        const _BlushBackdrop(),
        RefreshIndicator(
          onRefresh: widget.onRefresh,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 150),
            children: [
              _StoreTopBar(
                catalog: widget.catalog,
                theme: widget.theme,
                onThemeChanged: widget.onThemeChanged,
                onNotifications: widget.onOpenNotifications,
                onCart: widget.onOpenCart,
                cartCount: widget.cartCount,
                unread: widget.unreadAnnouncements,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HomeBanner(
                        onTap: () => widget.onOpenCategory('فراخ كاملة')),
                    const SizedBox(height: 13),
                    _SearchPill(
                      hint: 'ابحث عن منتج أو صنف...',
                      onTap: () => widget.goMenu('الكل'),
                    ),
                    const SizedBox(height: 13),
                    SizedBox(
                      height: 80,
                      child: Row(
                        children: [
                          for (var i = 0; i < _chips.length; i++) ...[
                            if (i > 0) const SizedBox(width: 7),
                            Expanded(
                                child: _HomeChip(
                              chip: _chips[i],
                              selected: i == 0,
                              onTap: () =>
                                  widget.onOpenCategory(_chips[i]['category']!),
                            )),
                          ],
                        ],
                      ),
                    ),
                    if (offers.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 172,
                        child: PageView.builder(
                          controller: _offersCtrl,
                          onPageChanged: (i) => setState(() => _offerIdx = i),
                          itemCount: offers.length,
                          itemBuilder: (_, i) => _OfferCard(
                            offer: offers[i],
                            poster: true,
                            onOpen: () => widget.onAddOffer(offers[i]),
                            onAdd: () => widget.onAddOffer(offers[i]),
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(offers.length, (i) {
                          final active = i == _offerIdx;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            width: active ? 18 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: active ? brandRed : cs.outlineVariant,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          );
                        }),
                      ),
                    ],
                    const SizedBox(height: 15),
                    _SectionTitle(
                      title: 'تسوق حسب القسم',
                      actionLabel: 'عروض الكل',
                      onAction: () => widget.goMenu('الكل'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                            child: _CategoryTile(
                                tile: _tiles[0], onTap: widget.onOpenCategory)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _CategoryTile(
                                tile: _tiles[1], onTap: widget.onOpenCategory)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                            child: _CategoryTile(
                                tile: _tiles[2], onTap: widget.onOpenCategory)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _CategoryTile(
                                tile: _tiles[3], onTap: widget.onOpenCategory)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _PromoBanner(
                        onTap: () => widget.onOpenCategory('مشويات ومصنعات')),
                    if (popular.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const _SectionTitle(title: 'الأكثر طلباً من أبو سته'),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 278,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: popular.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 11),
                          itemBuilder: (_, i) {
                            final p = popular[i];
                            return SizedBox(
                              width: 174,
                              child: ProductCard(
                                product: p,
                                imageHeight: 116,
                                cartQty: widget.cartQtyByName[p.name] ?? 0,
                                isFavorite: widget.favorites.contains(p.name),
                                onFavorite: () =>
                                    widget.onToggleFavorite(p.name),
                                onAdd: () => widget.onOpen(p),
                                onRemove: () => widget.onRemove(p),
                                onOpen: () => widget.onOpen(p),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _HomeBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 172,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [Color(0xFFD10A11), Color(0xFF7C0306)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 158,
                child: Image.asset(
                  'assets/design/home_chicken.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              Positioned(
                left: 132,
                top: 0,
                bottom: 0,
                width: 46,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFD10A11).withValues(alpha: 0),
                        const Color(0xFFD10A11),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 14,
                top: 10,
                child: Icon(
                  Icons.auto_awesome,
                  size: 16,
                  color: brandGold.withValues(alpha: .75),
                ),
              ),
              Positioned(
                right: 34,
                bottom: 12,
                child: Icon(
                  Icons.auto_awesome,
                  size: 12,
                  color: brandGold.withValues(alpha: .55),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                    left: 146, right: 12, top: 12, bottom: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'عروض الدواجن',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Text(
                      'والمصنعات',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: brandGold,
                        fontSize: 24,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _GoldPill(label: 'بأفضل الأسعار', onTap: onTap),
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

class _HomeChip extends StatelessWidget {
  final Map<String, String> chip;
  final bool selected;
  final VoidCallback onTap;

  const _HomeChip({
    required this.chip,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final hasImage = (chip['image'] ?? '').isNotEmpty;
    return Material(
      color: selected ? brandRed : (dark ? espressoSoft : Colors.white),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? brandRed
                  : (dark ? const Color(0xFF352C28) : const Color(0xFFF1E5DA)),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? .18 : .04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? Colors.white
                      : (dark ? espressoCard : creamSoft),
                ),
                child: hasImage
                    ? Image.asset(
                        chip['image']!,
                        width: 38,
                        height: 38,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.restaurant_rounded,
                          size: 20,
                          color: selected ? brandRed : brandRed,
                        ),
                      )
                    : const Icon(
                        Icons.ac_unit_rounded,
                        size: 22,
                        color: Color(0xFF2E7DD1),
                      ),
              ),
              const SizedBox(height: 5),
              Text(
                chip['label']!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Map<String, String> tile;
  final ValueChanged<String> onTap;

  const _CategoryTile({required this.tile, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(17),
      clipBehavior: Clip.antiAlias,
      color: brandRedDeep,
      child: InkWell(
        onTap: () => onTap(tile['category']!),
        child: SizedBox(
          height: 96,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                tile['image']!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const ColoredBox(color: brandRedDeep),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      brandRedDeep.withValues(alpha: .82),
                      brandRedDeep.withValues(alpha: .12),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Text(
                    tile['title']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 7)],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 9,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.chevron_left_rounded,
                        size: 19, color: brandRed),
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

class _PromoBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _PromoBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [Color(0xFFB8080E), Color(0xFF8C0306)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 148,
                child: Image.asset(
                  'assets/products/sausage.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              Positioned(
                right: 118,
                top: 0,
                bottom: 0,
                width: 40,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF8C0306).withValues(alpha: 0),
                        const Color(0xFF8C0306),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 130, left: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: const [
                          Text(
                            'مصنعات دجاج',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              height: 1.2,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'بمذاق مميز',
                            style: TextStyle(
                              color: brandGold,
                              fontSize: 17,
                              height: 1.2,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _GoldPill(label: 'تسوق الآن', onTap: onTap),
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

/* ------------------------------------------------------------------ */
/* Products / menu                                                     */
/* ------------------------------------------------------------------ */

class ProductsPage extends StatefulWidget {
  final ShopCatalog catalog;
  final Map<String, int> cartQtyByName;
  final Function(Product) onAdd;
  final Function(Product) onRemove;
  final Function(Product) onOpen;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final ValueNotifier<String> categoryFilter;

  const ProductsPage({
    super.key,
    required this.catalog,
    required this.cartQtyByName,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
    required this.favorites,
    required this.onToggleFavorite,
    required this.categoryFilter,
  });

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late String _category;
  String _query = '';
  int _sort = 0;
  bool _wideLayout = false;

  @override
  void initState() {
    super.initState();
    _category = widget.categoryFilter.value;
    widget.categoryFilter.addListener(_syncCategory);
  }

  @override
  void dispose() {
    widget.categoryFilter.removeListener(_syncCategory);
    super.dispose();
  }

  void _syncCategory() {
    if (_category != widget.categoryFilter.value) {
      setState(() => _category = widget.categoryFilter.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filters = <String>[...widget.catalog.categories, 'المفضلة'];
    var list = widget.catalog.products.where((p) {
      final catOk = _category == 'الكل' ||
          (_category == 'المفضلة'
              ? widget.favorites.contains(p.name)
              : p.category == _category);
      final qOk =
          _query.isEmpty || p.name.contains(_query) || p.desc.contains(_query);
      return catOk && qOk;
    }).toList();
    if (_sort == 1) list.sort((a, b) => a.price.compareTo(b.price));
    if (_sort == 2) list.sort((a, b) => b.price.compareTo(a.price));
    if (_sort == 3) list.sort((a, b) => a.name.compareTo(b.name));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _query = v.trim()),
            decoration: InputDecoration(
              hintText: 'ابحث في المنيو...',
              prefixIcon: const Icon(Icons.search_rounded, color: brandRed),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() => _query = ''),
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final label = filters[i];
              final selected = _category == label;
              return Material(
                color: selected ? brandRed : cs.surface,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _category = label),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? brandRed
                            : cs.outlineVariant.withValues(alpha: .7),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: TextStyle(
                        color: selected ? Colors.white : cs.onSurface,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 2),
          child: Row(
            children: [
              Text(
                '${list.length} منتج',
                style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
              ),
              const Spacer(),
              DropdownButton<int>(
                value: _sort,
                underline: const SizedBox(),
                icon: const Icon(Icons.swap_vert, size: 18, color: brandRed),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('الترتيب الافتراضي')),
                  DropdownMenuItem(value: 1, child: Text('الأقل سعراً')),
                  DropdownMenuItem(value: 2, child: Text('الأعلى سعراً')),
                  DropdownMenuItem(value: 3, child: Text('حسب الاسم')),
                ],
                onChanged: (v) => setState(() => _sort = v ?? 0),
              ),
              IconButton(
                onPressed: () => setState(() => _wideLayout = !_wideLayout),
                icon: Icon(
                  _wideLayout
                      ? Icons.grid_view_rounded
                      : Icons.view_agenda_outlined,
                  color: brandRed,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off_outlined,
                          size: 44, color: cs.outlineVariant),
                      const SizedBox(height: 10),
                      Text('لا توجد نتائج مطابقة',
                          style: TextStyle(color: cs.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => setState(() {
                          _query = '';
                          _category = 'الكل';
                        }),
                        child: const Text('عرض كل المنتجات'),
                      ),
                    ],
                  ),
                )
              : _wideLayout
                  ? ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 140),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final p = list[i];
                        return WideProductCard(
                          product: p,
                          cartQty: widget.cartQtyByName[p.name] ?? 0,
                          isFavorite: widget.favorites.contains(p.name),
                          onFavorite: () => widget.onToggleFavorite(p.name),
                          onAdd: () => widget.onOpen(p),
                          onRemove: () => widget.onRemove(p),
                          onOpen: () => widget.onOpen(p),
                        );
                      },
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 760
                            ? 4
                            : constraints.maxWidth >= 520
                                ? 3
                                : 2;
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 140),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 11,
                            crossAxisSpacing: 11,
                            mainAxisExtent: 268,
                          ),
                          itemCount: list.length,
                          itemBuilder: (_, i) {
                            final p = list[i];
                            return ProductCard(
                              product: p,
                              imageHeight: 118,
                              cartQty: widget.cartQtyByName[p.name] ?? 0,
                              isFavorite: widget.favorites.contains(p.name),
                              onFavorite: () => widget.onToggleFavorite(p.name),
                              onAdd: () => widget.onOpen(p),
                              onRemove: () => widget.onRemove(p),
                              onOpen: () => widget.onOpen(p),
                            );
                          },
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

/* ------------------------------------------------------------------ */
/* Orders                                                              */
/* ------------------------------------------------------------------ */

class OrdersPage extends StatelessWidget {
  final List<OrderRecord> orders;
  final String shopName;
  final String shopPhone;
  final Function(OrderRecord) onReorder;
  final VoidCallback onClear;
  final VoidCallback onBrowse;
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenNotifications;
  final int cartCount;
  final int unreadAnnouncements;
  final ShopCatalog catalog;

  const OrdersPage({
    super.key,
    required this.orders,
    required this.shopName,
    required this.shopPhone,
    required this.onReorder,
    required this.onClear,
    required this.onBrowse,
    required this.catalog,
    required this.theme,
    required this.onThemeChanged,
    required this.onOpenCart,
    required this.onOpenNotifications,
    required this.cartCount,
    required this.unreadAnnouncements,
  });

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تفريغ سجل الطلبات؟'),
          content: const Text('سيتم حذف كل الطلبات المحفوظة على جهازك.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('إلغاء')),
            FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('تفريغ')),
          ],
        ),
      ),
    );
    if (ok == true) onClear();
  }

  void _sendOrderWhatsapp(BuildContext context, OrderRecord o) {
    final digits = shopPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;
    final b =
        StringBuffer('السلام عليكم، بخصوص طلبي في $shopName (${o.id}):\n');
    for (final i in o.items) {
      b.writeln('• ${i.name} × ${i.qty} = ${i.qty * i.price} ج.م');
    }
    b.writeln('الإجمالي: ${o.total} ج.م');
    b.writeln('العنوان: ${o.address}');
    b.writeln('ميعاد وصول المندوب: ${o.deliverySlot}');
    openExternalLink(
      'https://wa.me/$digits?text=${Uri.encodeComponent(b.toString())}',
      context,
      'تعذر فتح واتساب',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        const _BlushBackdrop(),
        if (orders.isEmpty)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Opacity(
                opacity: dark ? .25 : .55,
                child: Image.asset(
                  'assets/design/orders_farm.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ListView(
          padding: const EdgeInsets.only(bottom: 150),
          children: [
            _StoreTopBar(
              catalog: catalog,
              theme: theme,
              onThemeChanged: onThemeChanged,
              onNotifications: onOpenNotifications,
              onCart: onOpenCart,
              cartCount: cartCount,
              unread: unreadAnnouncements,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 16, 20, 18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [Color(0xFFC00A10), Color(0xFF7C0306)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: brandRed.withValues(alpha: .28),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'طلباتي والتوصيل',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${orders.length} طلب محفوظ على جهازك',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: .85),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.assignment_outlined,
                          color: Colors.white,
                          size: 46,
                        ),
                        if (orders.isNotEmpty) ...[
                          const SizedBox(width: 2),
                          IconButton(
                            tooltip: 'تفريغ السجل',
                            onPressed: () => _confirmClear(context),
                            icon: Icon(
                              Icons.delete_outline,
                              color: Colors.white.withValues(alpha: .85),
                              size: 21,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (orders.isEmpty)
                    _EmptyOrders(onBrowse: onBrowse)
                  else
                    ...orders.map(
                      (o) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: cs.outlineVariant.withValues(alpha: .7)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: dark ? .2 : .04),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  o.id,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 9, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: o.step >= 3
                                        ? successGreen.withValues(alpha: .15)
                                        : brandGold.withValues(alpha: .18),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    o.statusLabel,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: o.step >= 3
                                          ? successGreen
                                          : cs.onSurface,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${o.total} ج.م',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                    color: brandRed,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${o.date} · ميعاد المندوب: ${o.deliverySlot}',
                              style: TextStyle(
                                  fontSize: 11, color: cs.onSurfaceVariant),
                            ),
                            if (o.address.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                'العنوان: ${o.address}',
                                style: TextStyle(
                                    fontSize: 11, color: cs.onSurfaceVariant),
                              ),
                            ],
                            const SizedBox(height: 10),
                            _OrderProgressBar(step: o.step),
                            const SizedBox(height: 10),
                            Text(
                              o.items
                                  .map((i) => '${i.name} × ${i.qty}')
                                  .join(' · '),
                              style:
                                  TextStyle(fontSize: 12, color: cs.onSurface),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                if (o.step < 3)
                                  Text(
                                    'الحالة تُحدّث من المتجر',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: cs.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                const Spacer(),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      _sendOrderWhatsapp(context, o),
                                  icon: const Icon(Icons.chat_bubble_outline,
                                      size: 15),
                                  label: const Text('واتساب',
                                      style: TextStyle(fontSize: 11)),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.icon(
                                  onPressed: () => onReorder(o),
                                  icon: const Icon(Icons.replay, size: 15),
                                  label: const Text('إعادة الطلب',
                                      style: TextStyle(fontSize: 11)),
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
          ],
        ),
      ],
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  final VoidCallback onBrowse;

  const _EmptyOrders({required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/design/empty_orders.jpg',
              width: 240,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.egg_alt_outlined, size: 120),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -6),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              decoration: BoxDecoration(
                color: cs.brightness == Brightness.dark
                    ? espressoSoft
                    : const Color(0xFFFBE3E2),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: brandRed.withValues(alpha: .08),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'لا توجد طلبات بعد',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'بعد تأكيد أي طلب سيظهر هنا لتتبع الطلبات وتفاصيلها.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 220,
            child: Material(
              color: brandRed,
              borderRadius: BorderRadius.circular(99),
              child: InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: onBrowse,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          color: Colors.white, size: 20),
                      SizedBox(width: 7),
                      Text(
                        'تسوق الآن',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _OrderProgressBar extends StatelessWidget {
  final int step;
  const _OrderProgressBar({required this.step});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          children: List.generate(4, (i) {
            final active = i <= step;
            return Expanded(
              child: Container(
                height: 5,
                margin: EdgeInsets.only(left: i < 3 ? 4 : 0),
                decoration: BoxDecoration(
                  color: active
                      ? (step >= 3 ? successGreen : cs.primary)
                      : cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(4, (i) {
            final active = i <= step;
            return Text(
              OrderRecord.stageLabels[i],
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: active ? cs.onSurface : cs.onSurfaceVariant,
              ),
            );
          }),
        ),
      ],
    );
  }
}

/* ------------------------------------------------------------------ */
/* Account / Settings                                                  */
/* ------------------------------------------------------------------ */

enum _ProfilePhotoAction { gallery, camera, remove }

class SettingsPage extends StatefulWidget {
  final ShopCatalog catalog;
  final ThemeMode theme;
  final String authMethod;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String customerPhotoPath;
  final String address;
  final String selectedSlot;
  final String lastSynced;
  final bool syncing;
  final List<OrderRecord> orders;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onEditDelivery;
  final Future<void> Function({
    required String name,
    required String contactPhone,
  }) onSavePersonalInfo;
  final Future<void> Function(String? path) onSaveProfilePhoto;
  final Future<void> Function() onSyncCatalog;
  final VoidCallback onOpenAuth;
  final VoidCallback onOpenNotifications;
  final int unreadAnnouncements;
  final VoidCallback onOpenFavorites;
  final bool profileVerified;

  const SettingsPage({
    super.key,
    required this.catalog,
    required this.theme,
    required this.authMethod,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.customerPhotoPath,
    required this.address,
    required this.selectedSlot,
    required this.lastSynced,
    required this.syncing,
    required this.orders,
    required this.onThemeChanged,
    required this.onEditDelivery,
    required this.onSavePersonalInfo,
    required this.onSaveProfilePhoto,
    required this.onSyncCatalog,
    required this.onOpenAuth,
    required this.onOpenNotifications,
    required this.unreadAnnouncements,
    required this.onOpenFavorites,
    required this.profileVerified,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String? _copied;

  Future<void> _showAccountDetails() async {
    final formKey = GlobalKey<FormState>();
    var name = widget.customerName;
    var contactPhone = widget.customerPhone;
    try {
      final details = await showDialog<(String, String)>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('البيانات الشخصية'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: name,
                    textDirection: TextDirection.rtl,
                    decoration: const InputDecoration(
                      labelText: 'الاسم',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    onSaved: (value) => name = value?.trim() ?? '',
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'اكتب الاسم'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: contactPhone,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'رقم للتواصل والتوصيل',
                      prefixIcon: Icon(Icons.phone_android_rounded),
                    ),
                    onSaved: (value) => contactPhone = value?.trim() ?? '',
                    validator: (value) {
                      final phone = value?.trim() ?? '';
                      if (phone.isNotEmpty &&
                          !RegExp(r'^\+?[0-9\s()-]{7,20}$').hasMatch(phone)) {
                        return 'اكتب رقم هاتف صحيحًا';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'رقم التواصل غير موثّق ويُستخدم للتوصيل فقط. لا يغيّر رقم تسجيل الدخول ولا يتجاوز التحقق.',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  if (widget.customerEmail.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text('البريد: ${widget.customerEmail}'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                formKey.currentState!.save();
                Navigator.pop(
                  context,
                  (name, contactPhone),
                );
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      );
      if (details == null || !mounted) return;
      await widget.onSavePersonalInfo(
        name: details.$1,
        contactPhone: details.$2,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ بيانات التواصل')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حفظ البيانات: $error')),
      );
    }
  }

  Future<void> _changeProfilePhoto() async {
    final action = await showModalBottomSheet<_ProfilePhotoAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('اختيار من الصور'),
              onTap: () => Navigator.pop(context, _ProfilePhotoAction.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('التقاط صورة'),
              onTap: () => Navigator.pop(context, _ProfilePhotoAction.camera),
            ),
            if (widget.customerPhotoPath.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: const Text('إزالة الصورة'),
                onTap: () => Navigator.pop(context, _ProfilePhotoAction.remove),
              ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;

    try {
      if (action == _ProfilePhotoAction.remove) {
        await widget.onSaveProfilePhoto(null);
      } else {
        final picked = await ImagePicker().pickImage(
          source: action == _ProfilePhotoAction.camera
              ? ImageSource.camera
              : ImageSource.gallery,
          imageQuality: 85,
          maxWidth: 1200,
        );
        if (picked == null) return;
        await widget.onSaveProfilePhoto(picked.path);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(action == _ProfilePhotoAction.remove
              ? 'تمت إزالة الصورة الشخصية'
              : 'تم تحديث الصورة الشخصية'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تحديث الصورة: $error')),
      );
    }
  }

  void _showInfo(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, textAlign: TextAlign.right),
        content: Text(body, textAlign: TextAlign.right),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  void _showThemePicker() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'مظهر التطبيق',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 10),
              for (final item in [
                (ThemeMode.light, 'فاتح', Icons.light_mode_rounded),
                (ThemeMode.dark, 'داكن', Icons.dark_mode_rounded),
                (ThemeMode.system, 'حسب الجهاز', Icons.brightness_auto_rounded),
              ])
                ListTile(
                  leading: Icon(item.$3, color: brandRed),
                  title: Text(item.$2),
                  trailing: widget.theme == item.$1
                      ? const Icon(Icons.check_circle, color: brandRed)
                      : null,
                  onTap: () {
                    widget.onThemeChanged(item.$1);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copyCoupon(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    setState(() => _copied = code);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('تم نسخ كود $code')));
  }

  @override
  Widget build(BuildContext context) {
    final inheritedTheme = Theme.of(context);
    final dark = inheritedTheme.brightness == Brightness.dark;
    final cs = inheritedTheme.colorScheme;
    final surface = cs.surface;
    final border = cs.outlineVariant;
    final iconSurface = cs.surfaceContainerHighest;
    final digits = widget.catalog.phone.replaceAll(RegExp(r'[^0-9]'), '');
    final guest = widget.authMethod == 'guest';
    final displayName = widget.customerName.isNotEmpty
        ? widget.customerName
        : (widget.customerPhone.isNotEmpty
            ? widget.customerPhone
            : (widget.customerEmail.isNotEmpty
                ? widget.customerEmail
                : 'عميل أبو سته'));

    Future<void> _confirmSignOut(BuildContext context) async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('تسجيل الخروج'),
          content:
              const Text('هتخرج من حسابك وهتحتاج تسجّل دخول تاني عشان تطلب.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('خروج'),
            ),
          ],
        ),
      );
      if (ok == true) widget.onOpenAuth();
    }

    Widget menuGroup(List<Widget> children) => Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: border.withValues(alpha: .8)),
            boxShadow: [
              BoxShadow(
                color: brandRed.withValues(alpha: dark ? .12 : .06),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        );

    Widget row({
      required IconData icon,
      required String title,
      String? detail,
      required VoidCallback onTap,
      bool redDetail = false,
    }) =>
        InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 70,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: iconSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: border),
                      boxShadow: [
                        BoxShadow(
                          color:
                              Colors.black.withValues(alpha: dark ? .18 : .04),
                          blurRadius: 7,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: cs.primary, size: 29),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (detail != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      detail,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: redDetail ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                  Icon(Icons.chevron_left_rounded, color: cs.primary, size: 31),
                ],
              ),
            ),
          ),
        );

    return Stack(
      children: [
        const _BlushBackdrop(),
        ListView(
          padding: const EdgeInsets.only(bottom: 154),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 42),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: dark
                      ? [const Color(0xFF7F080D), const Color(0xFF350305)]
                      : [const Color(0xFFE4131B), const Color(0xFF790006)],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(42),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Stack(
                            children: [
                              Container(
                                width: 116,
                                height: 116,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: dark
                                      ? espressoCard
                                      : const Color(0xFFFFF9F3),
                                  border: Border.all(
                                    color: brandGold,
                                    width: 4,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 12,
                                      offset: Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  backgroundColor: iconSurface,
                                  child: ClipOval(
                                    child: widget.customerPhotoPath.isEmpty
                                        ? Icon(
                                            Icons.person_rounded,
                                            size: 72,
                                            color: cs.primary
                                                .withValues(alpha: .82),
                                          )
                                        : Image.file(
                                            File(widget.customerPhotoPath),
                                            width: 104,
                                            height: 104,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Icon(
                                              Icons.person_rounded,
                                              size: 72,
                                              color: cs.primary
                                                  .withValues(alpha: .82),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Material(
                                  color: cs.primary,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: guest
                                        ? widget.onOpenAuth
                                        : _changeProfilePhoto,
                                    child: const Padding(
                                      padding: EdgeInsets.all(10),
                                      child: Icon(
                                        Icons.camera_alt_rounded,
                                        color: Colors.white,
                                        size: 21,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  displayName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 23,
                                    fontWeight: FontWeight.w900,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (widget.profileVerified) ...[
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.verified_rounded,
                                  color: brandGold,
                                  size: 22,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black38,
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                          InkWell(
                            onTap: _showAccountDetails,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.customerPhone.isNotEmpty
                                      ? widget.customerPhone
                                      : (widget.customerEmail.isNotEmpty
                                          ? widget.customerEmail
                                          : 'أضف رقمك'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                const Icon(
                                  Icons.edit_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                          if (widget.customerPhone.isNotEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: Text(
                                'رقم تواصل للتوصيل · غير موثّق',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      width: 104,
                      height: 104,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: dark ? espressoCard : const Color(0xFFFFF8EE),
                        shape: BoxShape.circle,
                        border: Border.all(color: brandGold, width: 3),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -22),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Container(
                      height: 146,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: border),
                        boxShadow: [
                          BoxShadow(
                            color: brandRed.withValues(alpha: .08),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _AccountMetric(
                              icon: Icons.workspace_premium_rounded,
                              title: 'طلباتي',
                              value: '${widget.orders.length}',
                              color: cs.primary,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 90,
                            color: brandGold.withValues(alpha: .65),
                          ),
                          Expanded(
                            child: _AccountMetric(
                              icon: Icons.local_offer_rounded,
                              title: 'الكوبونات',
                              value: '${widget.catalog.coupons.length}',
                              color: cs.primary,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 90,
                            color: brandGold.withValues(alpha: .65),
                          ),
                          Expanded(
                            child: _AccountMetric(
                              icon: Icons.favorite_rounded,
                              title: 'المفضلة',
                              value: 'متاحة',
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    menuGroup([
                      row(
                        icon: Icons.person_rounded,
                        title: 'البيانات الشخصية',
                        onTap: guest ? widget.onOpenAuth : _showAccountDetails,
                      ),
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: border,
                      ),
                      row(
                        icon: Icons.favorite_rounded,
                        title: 'قائمتي المفضلة',
                        onTap: widget.onOpenFavorites,
                      ),
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: border,
                      ),
                      row(
                        icon: Icons.notifications_active_rounded,
                        title: 'الإشعارات',
                        detail: widget.unreadAnnouncements > 0
                            ? '${widget.unreadAnnouncements} جديدة'
                            : null,
                        onTap: widget.onOpenNotifications,
                      ),
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: border,
                      ),
                      row(
                        icon: Icons.location_on_rounded,
                        title: 'عناويني',
                        detail: widget.address.isEmpty ? null : 'مضاف',
                        onTap: widget.onEditDelivery,
                      ),
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: border,
                      ),
                      row(
                        icon: Icons.credit_card_rounded,
                        title: 'البطاقات المحفوظة',
                        onTap: () => _showInfo(
                          'البطاقات المحفوظة',
                          'لا توجد بطاقات دفع محفوظة. يمكنك اختيار طريقة الدفع المتاحة عند تأكيد الطلب.',
                        ),
                      ),
                    ]),
                    menuGroup([
                      row(
                        icon: Icons.language_rounded,
                        title: 'اللغة',
                        detail: 'العربية',
                        redDetail: true,
                        onTap: () => _showInfo(
                          'لغة التطبيق',
                          'واجهة التطبيق متاحة باللغة العربية.',
                        ),
                      ),
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: border,
                      ),
                      row(
                        icon: Icons.settings_rounded,
                        title: 'الإعدادات',
                        detail: themeLabel(widget.theme),
                        onTap: _showThemePicker,
                      ),
                    ]),
                    menuGroup([
                      row(
                        icon: Icons.headset_mic_rounded,
                        title: 'تواصل معنا',
                        onTap: () => _showContact(digits),
                      ),
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: border,
                      ),
                      row(
                        icon: Icons.groups_rounded,
                        title: 'اعمل معنا',
                        onTap: () => _showWorkWithUs(context),
                      ),
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: border,
                      ),
                      row(
                        icon: Icons.info_rounded,
                        title: 'عن التطبيق',
                        onTap: () => _showInfo(
                          widget.catalog.appName,
                          '${widget.catalog.tagline}\n\nتطبيق طلبات الفراخ والدواجن والمصنعات.',
                        ),
                      ),
                    ]),
                    if (!guest)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: OutlinedButton.icon(
                          onPressed: () => _confirmSignOut(context),
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('تسجيل الخروج'),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'مزامنة المتجر',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.lastSynced.isEmpty
                                ? 'الأسعار والمنتجات تتحدث من إدارة المحل.'
                                : 'آخر تحديث: ${widget.lastSynced}',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed:
                                widget.syncing ? null : widget.onSyncCatalog,
                            icon: widget.syncing
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.sync_rounded),
                            label: Text(
                              widget.syncing
                                  ? 'جاري التحديث...'
                                  : 'تحديث الأسعار والمنتجات',
                            ),
                          ),
                          for (final c in widget.catalog.coupons)
                            _CouponCard(
                              code: c.code,
                              label: c.label,
                              copied: _copied == c.code,
                              onCopy: () => _copyCoupon(c.code),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        '${widget.catalog.appName} · ${widget.catalog.tagline}',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showWorkWithUs(BuildContext context) {
    final digits =
        widget.catalog.phone.replaceAll(RegExp(r'[^0-9]'), '');
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (sheetContext) => _WorkWithUsPage(
          catalog: widget.catalog,
          phoneDigits: digits,
        ),
      ),
    );
  }

  void _showContact(String digits) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (sheetContext) => _ShopAssistantSheet(
          catalog: widget.catalog,
          phoneDigits: digits,
        ),
      ),
    );
  }
}

class _AssistantMessage {
  final String text;
  final bool fromUser;
  final String? imagePath;
  const _AssistantMessage(this.text, {this.fromUser = false, this.imagePath});
}

/// A lightweight, on-device shop assistant. It answers questions from the
/// live catalog and the app flows (products, offers, coupons, delivery,
/// orders, account, sign-in), walks the user through fixing common problems,
/// and escalates to WhatsApp/call when a real person is needed.
class _ShopAssistantSheet extends StatefulWidget {
  final ShopCatalog catalog;
  final String phoneDigits;
  const _ShopAssistantSheet({required this.catalog, required this.phoneDigits});

  @override
  State<_ShopAssistantSheet> createState() => _ShopAssistantSheetState();
}

class _ShopAssistantSheetState extends State<_ShopAssistantSheet> {
  static const _assistantLogo = 'assets/design/support_logo.jpg';

  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_AssistantMessage> _messages = [
    const _AssistantMessage(
      'السلام عليكم ورحمة الله وبركاته 🤝\nأهلاً بك في أبو سته — نسعد بخدمتك والاستماع إلى استفساراتك وملاحظاتك.',
    ),
  ];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  static String _normalize(String input) {
    var s = input.toLowerCase();
    s = s.replaceAll(RegExp(r'[\u0640\u064B-\u065F]'), '');
    for (final entry in {
      'أ': 'ا',
      'إ': 'ا',
      'آ': 'ا',
      'ى': 'ي',
      'ة': 'ه',
      'ؤ': 'و',
      'ئ': 'ي',
    }.entries) {
      s = s.replaceAll(entry.key, entry.value);
    }
    s = s.replaceAll(RegExp(r'[^0-9a-z\u0621-\u064A ]'), ' ');
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  List<Product> _findProducts(String nq) {
    final qTokens =
        nq.split(' ').where((t) => t.length >= 3).toSet().toList();
    if (qTokens.isEmpty) return const [];
    final scored = <MapEntry<Product, int>>[];
    for (final p in widget.catalog.products) {
      final nameTokens = _normalize(p.name)
          .split(' ')
          .where((t) => t.length >= 3)
          .toSet();
      if (nameTokens.isEmpty) continue;
      final score = nameTokens
          .where((t) => qTokens.any((qt) =>
              qt == t || (qt.length > t.length && qt.contains(t))))
          .length;
      if (score > 0) scored.add(MapEntry(p, score));
    }
    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.take(3).map((e) => e.key).toList();
  }

  String get _contactHint =>
      '\nولو محتاج موظف، استخدم زر «موظف على واتساب» أو «اتصال» تحت.';

  String _loginHelp() =>
      'لتسجيل الدخول:\n1) اضغط «المتابعة بحساب Google» واختار حسابك، أو\n2) استخدم البريد الإلكتروني وكلمة المرور في نفس الشاشة.\nلو الدخول مش ماشي:\n• اتأكد إن النت شغال.\n• اقفل التطبيق من الخلف وافتحه تاني.\n• لو نسيت كلمة المرور، جرّب «إنشاء حساب جديد» بنفس البريد أو كلم المحل.\n$_contactHint';

  String _orderIssueHelp() =>
      'لو فيه مشكلة في طلبك:\n1) افتح تبويب «الطلبات» وشوف حالته (قيد التحضير / في الطريق / تم التسليم).\n2) لو الطلب متأخر عن المدة المعتادة (${widget.catalog.deliveryTime}) كلم المحل فورًا وابعت رقم الطلب.\n3) لو اتحسب منك مرتين أو فيه بند غلط، ابعت لقطة من تفاصيل الطلب للمحل وهيتظبط.\n4) لو الطلب وصل ناقص أو مختلف، صوّره وابعتها للمحل وهيتعوض أو يترجع الفرق.';

  String _performanceHelp() =>
      'لو التطبيق بطيء أو بيقفل:\n1) اقفل التطبيق من الخلف وافتحه تاني.\n2) اتأكد من قوة النت.\n3) امسح بعض المساحة من الهاتف لو ممتلئة.\n4) لو المشكلة مستمرة كلم المحل وهيتوصل بنسخة محدّثة.';

  String _damagedHelp() =>
      'لو الطلب وصل فيه مشكلة (تالف، مختلف، ناقص):\n1) متستهلكش من المنتج وصوّره أول حاجة.\n2) كلم المحل فورًا من زر «موظف على واتساب» تحت وابعت الصورة ورقم الطلب.\n3) هيتحدد معاك الاستبدال أو رجوع الفرق — والدفع كاش، فأي تصحيح بيتم مباشرة.';

  String _answer(String raw) {
    final nq = _normalize(raw);
    bool has(List<String> keys) => keys.any(nq.contains);

    // Religious greeting gets a full, polite reply.
    if (has(['السلام عليكم', 'سلام عليكم'])) {
      return 'وعليكم السلام ورحمة الله وبركاته 🌟\nنورت خدمة عملاء أبو سته، وتحت أمرك في أي وقت.\nاسألني عن أي حاجة: المنتجات والأسعار، العروض والكوبونات، التوصيل، طريقة الطلب، أو قولي «عندي مشكلة» وهنساعدك فورًا.';
    }

    // A named product: price, availability and its details.
    final matches = _findProducts(nq);
    if (matches.isNotEmpty) {
      final p = matches.first;
      if (has(['مكونات', 'محشو', 'تتبيله'])) {
        return '${p.name} — المكونات:\n${p.ingredients.isEmpty ? 'اسأل المحل عن المكونات بالتفصيل من الأزرار تحت.' : p.ingredients}';
      }
      if (has(['تخزين', 'تلاجه', 'فريزر', 'حفظ'])) {
        return '${p.name} — طريقة التخزين:\n${p.storageInstructions.isEmpty ? 'يفضل حفظه في الثلاجة، واسأل المحل لأي تفاصيل تخزين خاصة.' : p.storageInstructions}';
      }
      if (has(['صلاحيه', 'تاريخ', 'انتهاء', 'انتاج', 'طازه'])) {
        return '${p.name} — الصلاحية:\n${p.expiryDate.isEmpty ? 'المنتجات بتتحضر طازة يوم التوصيل، واسأل المحل عن أي تفاصيل.' : 'الإنتاج: ${p.productionDate} — ينتهي: ${p.expiryDate}'}';
      }
      if (has(['حساسيه', 'مكسرات', 'جلوتين'])) {
        return '${p.name} — مسببات الحساسية:\n${p.allergens.isEmpty ? 'مش مسجل مسببات حساسية له، واسأل المحل قبل الطلب لو عندك حساسية.' : p.allergens}';
      }
      if (has(['وزن', 'كيلو', 'جرام'])) {
        return 'تقدر تختار وزن ${p.name} بنفسك من شاشة المنتج: أوزان جاهزة أو وزن مخصص بالجرام، والسعر بيتحسب بالوزن المختار.';
      }
      final details = matches.length > 1
          ? '\n\n${matches.skip(1).map((m) => '${m.name}: ${m.available ? '${m.price} جنيه / ${m.unit}' : 'غير متاح حالياً'}').join('\n')}'
          : '';
      return '${p.name}: ${p.available ? '${p.price} جنيه / ${p.unit}' : 'غير متاح حالياً'}${p.desc.isEmpty ? '' : '\n${p.desc}'}$details\nاسألني عن المكونات أو التخزين أو الصلاحية لو حابب، أو افتح المنتج من التطبيق لاختيار الوزن والكمية.';
    }

    // Problem solving — specific causes first.
    if (has([
      'مشكله',
      'مش شغال',
      'مش راضي',
      'مش بيمشي',
      'موش',
      'بيقفل',
      'تهنج',
      'بطي',
      'بظ',
      'خطا',
      'غلط',
      'تالف',
      'فساد',
      'اتخر',
      'ناقص',
      'مرتين',
      'مشكلتي',
      'حل',
      'عطل',
      'مسحوب',
    ])) {
      if (has([
        'تسجيل',
        'دخول',
        'جوجل',
        'بريد',
        'حساب',
        'كلمه السر',
        'ايميل',
        'باسورد',
      ])) {
        return _loginHelp();
      }
      if (has([
        'طلب',
        'وصل',
        'فين',
        'فلوس',
        'دفع',
        'مبلغ',
      ])) {
        return _orderIssueHelp();
      }
      if (has(['بطي', 'تهنج', 'بيقفل', 'بظ', 'يقل', 'نت'])) {
        return _performanceHelp();
      }
      if (has(['تالف', 'فساد', 'غلط', 'مختلف', 'كبه', 'ناقص', 'مسحوب'])) {
        return _damagedHelp();
      }
      if (has([
        'خريطه',
        'خرايط',
        'موقعي',
        'gps',
        'موقع',
        'بن',
        'دبوس',
      ])) {
        return 'لو تحديد المكان على الخريطة مش شغال:\n1) افتح «حسابي» ثم «تعديل بيانات التوصيل».\n2) اسمح للتطبيق بصلاحية الموقع لما يسألك (ده بيخلّي زر «موقعي الحالي» يشتغل).\n3) اسحب الخريطة بحرص والدبوس هيتحرك، والعنوان هيتكتب تلقائي.\n4) لو الخريطة فضيت (سودا)، ده غالبًا نت ضعيف — جرّب واي فاي أو شوف التطبيق تاني بعد شوية.\n$_contactHint';
      }
      if (has(['اشعار', 'اشعارات', 'تنبيه', 'الجرس'])) {
        return 'لو الإشعارات مش بتوصلك:\n1) افتح إعدادات الهاتف > التطبيقات > أبو سته > فعّل الإشعارات.\n2) افتح جرس الإشعارات جوه التطبيق، تأكيد الطلب وتغيّر حالته بيظهر هناك دايمًا حتى لو الإشعارات مقفولة.\n$_contactHint';
      }
      if (has(['سله', 'عربه', 'بيضيف', 'مش بضيف', 'بضيف'])) {
        return 'لو منتج مش بيضيف للسلة:\n1) اتأكد إنك اخترت الوزن أو الكمية من شاشة المنتج نفسها (الزر بيفتحها).\n2) اقفل التطبيق من الخلف وافتحه تاني.\n3) لو السلة فضيت فجأة، ده ممكن يحصل بعد تحديث البيانات — المنتجات ثابتة والأسعار هي نفسها، أضفها تاني.\n$_contactHint';
      }
      return 'قولي تفاصيل المشكلة وأنا هوجهك للحل:\n• مشكلة في طلب (متأخر / ناقص / غلط / اتحسب مرتين)؟\n• مشكلة في تسجيل الدخول؟\n• التطبيق بطيء أو بيقفل؟\n• مشكلة في السلة أو الخريطة أو الإشعارات؟\nاكتب نوع المشكلة، أو كلم موظف المحل مباشرة من الأزرار تحت.';
    }

    // Coupons (before offers: «كود» is more specific).
    if (has(['كوبون', 'كود', 'خصم اضافي'])) {
      final coupons = widget.catalog.coupons;
      if (coupons.isEmpty)
        return 'مفيش كوبونات متاحة حالياً — تابع صفحة العروض، بنضيف خصومات باستمرار.';
      return 'الكوبونات المتاحة دلوقتي:\n${coupons.take(4).map((c) => '• ${c.code} — ${c.label} (${c.discountPercent}% خصم)').join('\n')}\nاكتب الكود في صفحة السلة قبل تأكيد الطلب.';
    }

    if (has(['عرض', 'عروض', 'اوفر', 'خصم', 'تخفيض', 'بومبه'])) {
      final offers = widget.catalog.offers;
      if (offers.isEmpty)
        return 'مفيش عروض ظاهرة حالياً. راجع صفحة العروض داخل التطبيق عشان تشوف آخر تحديث.';
      return 'العروض المتاحة حالياً:\n${offers.take(5).map((o) => '• ${o.name} — ${o.price} جنيه${o.desc.isEmpty ? '' : '\n  ${o.desc}'}').join('\n')}\nافتح العرض من صفحة العروض لمشاهدة التفاصيل واختيار الكمية.';
    }

    if (has(['منطقه', 'مناطق', 'احياء', 'حي ', 'بتوصلوا', 'تغطيه', 'موصلولي'])) {
      final zones = widget.catalog.deliveryZones;
      if (zones.isEmpty)
        return 'بنوصل في أسيوط والمناطق المحيطة. اكتب منطقتك في العنوان عند الطلب أو كلم المحل يتأكدلك. $_contactHint';
      return 'مناطق التوصيل والرسوم:\n${zones.map((z) => '• ${z.name}: ${z.fee} جنيه (أقل طلب ${z.minimumOrder} جنيه)').join('\n')}\nحدد مكانك على الخريطة في «حسابي» والمندوب هيوصلك.';
    }

    if (has([
      'توصيل',
      'شحن',
      'دليفري',
      'رسوم',
      'مجاني',
      'وصول',
      'مدة',
      'ميعاد',
      'يلحق',
    ])) {
      final fee = widget.catalog.deliveryFee;
      final freeAbove = widget.catalog.freeDeliveryAbove;
      final feeText = fee <= 0
          ? 'التوصيل مجاني حالياً'
          : 'رسوم التوصيل $fee جنيه${freeAbove > 0 ? '، ومجاني للطلبات فوق $freeAbove جنيه' : ''}';
      return '$feeText.\nمدة التوصيل: ${widget.catalog.deliveryTime}.\nتحدد عنوانك ومكانك على الخريطة من «حسابي» قبل تأكيد الطلب، وتقدر تختار ميعاد التوصيل المناسب.';
    }

    if (has([
      'دفع',
      'كاش',
      'فيزا',
      'محفظه',
      'انستا باي',
      'محفظة',
      'فلوس',
    ])) {
      return 'الدفع حالياً كاش عند الاستلام (الدفع للمندوب).\nمفيش أي مبلغ بيتحاسب أونلاين، ولو اتحسب منك غلط كلم المحل فورًا وهيترد المبلغ.';
    }

    if (has([
      'ازاي اطلب',
      'اطلب',
      'اطلوب',
      'اوردر',
      'اشتري',
      'سله',
      'عربه',
      'خطوات',
      'شراء',
    ])) {
      return 'الطلب بياخد دقيقة:\n1) اختار المنتج من الرئيسية أو الأقسام واضغط عليه.\n2) حدد الوزن أو الكمية من شاشة المنتج واضغط «إضافة للسلة».\n3) افتح السلة، اكتب كود الخصم لو عندك، واضغط إتمام الطلب.\n4) اتأكد من عنوانك وميعاد التوصيل وأكّد — والدفع كاش عند الاستلام.';
    }

    if (has([
      'طلبي',
      'طلباتي',
      'حاله',
      'تتبع',
      'مين واصل',
      'الغاء',
      'الغي',
      'تعديل طلب',
    ])) {
      return 'طلباتك كلها في تبويب «الطلبات» تحت: الحالة بتتحدث (قيد التحضير، في الطريق، تم التسليم)، وتقدر تفتح أي طلب تشوف تفاصيله بالكامل.\nللإلغاء أو التعديل كلم المحل من الأزرار تحت مع رقم الطلب وهنظبطها.';
    }

    if (has([
      'حسابي',
      'بياناتي',
      'تعديل',
      'رقمي',
      'عنواني',
      'صورتي',
      'توثيق',
      'موثق',
      'بروفايل',
      'ملف',
    ])) {
      return 'من «حسابي» تقدر:\n• تعدّل اسمك ورقم موبايلك (اضغط على اسمك في الأعلى).\n• تغيّر عنوانك وتحدد مكانك على الخريطة بدقة من «تعديل بيانات التوصيل».\n• تضيف أو تغيّر صورتك الشخصية، وبعد إكمال بياناتك بياخد اسمك علامة التوثيق ✓.\nبياناتك محفوظة على حسابك — حتى لو مسحت التطبيق ونزلته من جديد هترجع تلقائي بدون إعادة إدخال.';
    }

    if (has([
      'تسجيل',
      'دخول',
      'جوجل',
      'بريد',
      'كلمه السر',
      'ايميل',
      'باسورد',
      'انشاء حساب',
    ])) {
      return _loginHelp();
    }

    if (has([
      'فينكم',
      'مكانكم',
      'مكان',
      'عنوان المحل',
      'موقع المحل',
      'فين',
      'مقر',
    ])) {
      final location = widget.catalog.location;
      return location.isEmpty
          ? 'المحل في أسيوط. تقدر تتواصل مع المحل من الأزرار تحت لأي استفسار.'
          : 'مكاننا: $location.\nنشتغل أونلاين طول اليوم، والتوصيل يوصلك لحد البيت خلال ${widget.catalog.deliveryTime}.';
    }

    if (has(['مواعيد', 'ساعات', 'بتفتحوا', 'مسكرين', 'شغالين', 'وقت العمل'])) {
      return 'المحل بيستقبل طلبات أونلاين طول اليوم، والطلبات بتتجهز وتتوصّل خلال ${widget.catalog.deliveryTime}.\nلأي حالة خاصة تواصل مع المحل من الأزرار تحت.';
    }

    if (has(['مفضله', 'القلب', 'محفوظات'])) {
      return 'اضغط على القلب في أي منتج عشان يتحفظ في «المفضلة» من صفحة حسابي، وتلاقيه هناك في أي وقت بضغطة واحدة.';
    }

    if (has(['اشعار', 'اشعارات', 'تنبيه', 'الجرس'])) {
      return 'الإشعارات بتوصلك جوه التطبيق من جرس الإشعارات فوق: تأكيد الطلب، تغيّر حالته، والعروض الجديدة.\nلو مش بتوصلك، فعّل إشعارات التطبيق من إعدادات الهاتف.';
    }

    final available =
        widget.catalog.products.where((p) => p.available).take(8).toList();
    if (has([
      'اسعار',
      'سعر',
      'بكام',
      'كام',
      'منتجات',
      'قايمه',
      'منيو',
      'غالي',
      'رخيص',
      'ايه عندكم',
      'متوفر',
    ]) &&
        available.isNotEmpty) {
      return 'دي بعض المنتجات المتاحة وأسعارها الآن:\n${available.map((p) => '• ${p.name} — ${p.price} جنيه / ${p.unit}').join('\n')}\n\nاكتب اسم المنتج عشان أقولك تفاصيله كاملة.';
    }

    if (has(['شكرا', 'تسلم', 'تمام', 'جزاك الله'])) {
      return 'العفو، تحت أمرك دايمًا 🌟\nلو احتجت أي حاجة تانية أنا موجود، ولو الموضوع محتاج موظف عندك أزرار واتساب واتصال تحت.';
    }

    if (has(['سلام', 'باي', 'مع السلامه'])) {
      return 'في أمان الله، ولو احتجت أي حاجة أنا موجود، وطلباتك على طول من التطبيق.';
    }

    if (has(['انت مين', 'انت ايه', 'بوت', 'روبوت', 'ذكاء'])) {
      return 'أنا المساعد الرسمي لخدمة عملاء أبو سته، شغال جوه التطبيق وبجاوب من بيانات المتجر الحقيقية — المنتجات والعروض والتوصيل — وبساعدك تحل أي مشكلة في الطلب أو الحساب خطوة بخطوة. ولو الموضوع محتاج موظف، عندك أزرار واتساب واتصال تحت.';
    }

    if (has(['اهلا', 'سلام', 'هاي', 'مرحبا', 'ازيك', 'عامل ايه', 'صباح', 'مساء'])) {
      return 'السلام عليكم ورحمة الله! نورت خدمة عملاء أبو سته 🌟\nاسألني عن أي حاجة: الأسعار، العروض، الكوبونات، التوصيل، طريقة الطلب — أو قولي «عندي مشكلة» وأنا أساعدك تحلها خطوة بخطوة.';
    }

    return 'أنا بجاوب على كل حاجة عن المتجر: المنتجات والأسعار والأوزان، العروض والكوبونات، التوصيل والمناطق، طريقة الطلب، حالات الطلبات، بيانات حسابك، تسجيل الدخول، وحل المشاكل الشائعة.\nاكتب سؤالك بتفصيل (مثلاً: «بكام الفراخ»، «إزاي ألغي طلب»، «الطلب متأخر»)، أو كلم موظف المتجر من الأزرار تحت.';
  }

  void _send([String? suggested]) {
    final text = (suggested ?? _input.text).trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_AssistantMessage(text, fromUser: true));
      _messages.add(_AssistantMessage(_answer(text)));
      _input.clear();
    });
    _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF7F4),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
              children: [
                for (final message in _messages)
                  _messageTile(context, message),
                if (_messages.length == 1) ..._buildSuggestions(),
              ],
            ),
          ),
          _buildComposer(context),
        ],
      ),
    );
  }

  void _openWhatsapp(BuildContext context) {
    if (widget.phoneDigits.isEmpty) return;
    openExternalLink('https://wa.me/${widget.phoneDigits}', context,
        'تعذر فتح واتساب');
  }

  void _openCall(BuildContext context) {
    if (widget.phoneDigits.isEmpty) return;
    openExternalLink('tel:+${widget.phoneDigits}', context, 'تعذر الاتصال');
  }

  bool _pickingPhoto = false;

  Future<void> _pickPhoto({required bool fromCamera}) async {
    if (_pickingPhoto) return;
    setState(() => _pickingPhoto = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1400,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      setState(() {
        _messages.add(_AssistantMessage(
          'أرسلت صورة',
          fromUser: true,
          imagePath: picked.path,
        ));
        _messages.add(const _AssistantMessage(
          'وصلتني الصورة ✅\n'
          'لو دي صورة منتج أو مشكلة في طلب، اكتبلي تفاصيلها (اسم المنتج أو رقم الطلب) وأنا أساعدك.\n'
          'ولو عايز توصّل الصورة لموظف خدمة العملاء، اضغط «إرسال الصورة للموظف» تحت الصورة واختار واتساب.',
        ));
      });
      _scrollToEnd();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر اختيار الصورة. حاول مرة أخرى.')),
      );
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  void _choosePhotoSource() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('اختيار من الصور'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(fromCamera: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('التقاط صورة'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(fromCamera: true);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sharePhoto(String path) async {
    try {
      await Share.shareXFiles(
        [XFile(path)],
        text: 'صورة من عميل تطبيق أبو سته',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر مشاركة الصورة. حاول مرة أخرى.')),
      );
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDF3A2E), Color(0xFFB3120B)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    _assistantLogo,
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'خدمة عملاء أبو سته',
                      textDirection: TextDirection.rtl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'نحن دائمًا في خدمتك',
                      textDirection: TextDirection.rtl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFFFFDED8),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _HeaderCircleButton(
                icon: Icons.call_outlined,
                light: true,
                onTap: () => _openCall(context),
              ),
              const SizedBox(width: 6),
              _HeaderCircleButton(
                icon: Icons.close_rounded,
                light: true,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSuggestions() {
    return [
      Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(99),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Text(
            'ما الذي تحب نسأل عنه؟',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: Color(0xFF2A1A16),
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      for (var i = 0; i < _faqQuestions.length; i += 2) ...[
        if (i > 0) const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _faqChip(_faqQuestions[i])),
            if (i + 1 < _faqQuestions.length) ...[
              const SizedBox(width: 10),
              Expanded(child: _faqChip(_faqQuestions[i + 1])),
            ],
          ],
        ),
      ],
    ];
  }

  static const _faqQuestions = [
    'أسعار المنتجات',
    'العروض والكوبونات',
    'مواعيد التوصيل',
    'الدفع وطرق السداد',
    'طريقة الطلب',
    'مشكلة في الطلب',
    'التواصل مع الدعم الفني',
  ];

  static const _faqIcons = {
    'أسعار المنتجات': Icons.sell_outlined,
    'العروض والكوبونات': Icons.local_offer_outlined,
    'مواعيد التوصيل': Icons.local_shipping_outlined,
    'الدفع وطرق السداد': Icons.payments_outlined,
    'طريقة الطلب': Icons.shopping_cart_outlined,
    'مشكلة في الطلب': Icons.report_problem_outlined,
    'التواصل مع الدعم الفني': Icons.support_agent_rounded,
  };

  Widget _faqChip(String question) {
    final icon = _faqIcons[question] ?? Icons.help_outline_rounded;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _send(question),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(9, 9, 12, 9),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: brandRed,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  question,
                  textDirection: TextDirection.rtl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF2A1A16),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComposer(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD22A1E), Color(0xFFA80F09)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsetsDirectional.only(start: 4, end: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Row(
                        children: [
                          Tooltip(
                            message: 'إضافة صورة',
                            child: Material(
                              color: Colors.transparent,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _pickingPhoto ? null : _choosePhotoSource,
                                child: const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: Icon(
                                    Icons.add_photo_alternate_outlined,
                                    size: 21,
                                    color: brandRed,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _input,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _send(),
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                  fontSize: 13, color: Color(0xFF2A1A16)),
                              decoration: const InputDecoration(
                                hintText: 'اكتب رسالتك هنا',
                                filled: false,
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 13),
                                hintStyle: TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFFADADAD),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _send(),
                      child: const SizedBox(
                        width: 46,
                        height: 46,
                        child: Icon(Icons.send_rounded,
                            size: 20, color: brandRed),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  _contactLink(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'واتساب',
                    onTap: () => _openWhatsapp(context),
                  ),
                  const SizedBox(width: 16),
                  _contactLink(
                    icon: Icons.call_outlined,
                    label: 'اتصال',
                    onTap: () => _openCall(context),
                  ),
                  const Spacer(),
                  const Text(
                    'لم تجد إجابتك؟',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: Color(0xFFFFDED8),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contactLink({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _messageTile(BuildContext context, _AssistantMessage message) {
    final mine = message.fromUser;
    if (mine) {
      final imagePath = message.imagePath;
      if (imagePath != null) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * .7),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.file(
                      File(imagePath),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => Container(
                        height: 130,
                        color: const Color(0xFFF3ECE8),
                        alignment: Alignment.center,
                        child: const Icon(Icons.broken_image_outlined,
                            color: Color(0xFF9C8B84)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _sharePhoto(imagePath),
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.send_rounded,
                                size: 14, color: brandRed),
                            SizedBox(width: 5),
                            Text(
                              'إرسال الصورة للموظف',
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                color: brandRed,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * .8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: brandRed,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Text(
              message.text,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          message.text,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            color: Color(0xFF2A1A16),
            fontSize: 12.5,
            height: 1.6,
          ),
        ),
      ),
    );
  }
}

class _WorkWithUsPage extends StatefulWidget {
  final ShopCatalog catalog;
  final String phoneDigits;
  const _WorkWithUsPage({required this.catalog, required this.phoneDigits});

  @override
  State<_WorkWithUsPage> createState() => _WorkWithUsPageState();
}

class _WorkWithUsPageState extends State<_WorkWithUsPage> {
  static const _headerAsset = 'assets/design/delivery_header.jpg';
  static const _footerAsset = 'assets/design/delivery_footer.png';
  static const _flagAsset = 'assets/design/egypt_flag.png';
  static const _watermarkAsset = 'assets/design/delivery_watermark.jpg';
  static const _red = Color(0xFFD6231C);
  static const _redDark = Color(0xFFA80F09);

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _age = TextEditingController();
  final _details = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _age.dispose();
    _details.dispose();
    super.dispose();
  }

  String get _message {
    final parts = <String>['السلام عليكم — أنا عايز أشتغل مندوب توصيل في أبو ستة.'];
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    final age = _age.text.trim();
    final details = _details.text.trim();
    if (name.isNotEmpty) parts.add('الاسم: $name');
    if (phone.isNotEmpty) parts.add('رقم الهاتف: $phone');
    if (age.isNotEmpty) parts.add('السن: $age');
    if (details.isNotEmpty) parts.add('تفاصيل أكثر: $details');
    return parts.join('\n');
  }

  void _send() {
    if (widget.phoneDigits.isEmpty) return;
    openExternalLink(
      'https://wa.me/${widget.phoneDigits}?text=${Uri.encodeComponent(_message)}',
      context,
      'تعذر فتح واتساب',
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: _red,
        systemNavigationBarColor: _redDark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF2EFEC),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final headerH = w * 300 / 1024;
            final footerH = w * 296 / 1024;
            return Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: _red,
                    padding: EdgeInsets.only(top: topInset),
                    child: Image.asset(
                      _headerAsset,
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Padding(
                      padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).padding.bottom),
                      child: Image.asset(
                        _footerAsset,
                        fit: BoxFit.fitWidth,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                        18, topInset + headerH - 34, 18, footerH - 26),
                    children: [
                      _buildJoinPill(),
                      const SizedBox(height: 22),
                      _fieldPill(
                        icon: Icons.person_rounded,
                        hint: 'الاسم',
                        controller: _name,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _fieldPill(
                        icon: Icons.call_rounded,
                        hint: 'رقم الهاتف (+20)',
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        flagAsset: _flagAsset,
                      ),
                      const SizedBox(height: 14),
                      _fieldPill(
                        icon: Icons.calendar_month_rounded,
                        hint: 'السن',
                        controller: _age,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _detailsPill(),
                      const SizedBox(height: 26),
                      Center(child: _sendButton()),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildJoinPill() {
    const pin = Icon(Icons.location_on_rounded, color: _red, size: 17);
    const dash = Color(0xFFE0554A);
    Widget side({required bool leadingPin}) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingPin) pin,
            Container(
              width: 14,
              height: 4,
              decoration: BoxDecoration(
                color: dash,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 8,
              height: 4,
              decoration: BoxDecoration(
                color: dash.withValues(alpha: .7),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            if (!leadingPin) ...[
              const SizedBox(width: 4),
              pin,
            ],
          ],
        );
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.rtl,
          children: [
            side(leadingPin: true),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE8432F), Color(0xFFC01A0F)],
            ),
            borderRadius: BorderRadius.circular(99),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD6231C).withValues(alpha: .35),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Text(
            'انضم إلى فريق أبو ستة',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        side(leadingPin: false),
          ],
        ),
      ),
    );
  }

  Widget _fieldPill({
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    String? flagAsset,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFFF0DFD3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0x141E100C),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: _red,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          if (flagAsset != null) ...[
            const SizedBox(width: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.asset(flagAsset, width: 26, height: 18, fit: BoxFit.cover),
            ),
          ],
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              textDirection: TextDirection.rtl,
              cursorColor: _red,
              style: const TextStyle(
                color: Color(0xFF241512),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                hintText: hint,
                filled: false,
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                hintStyle: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFB29A8D),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _detailsPill() {
    return Container(
      height: 210,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFF0DFD3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0x141E100C),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: 6,
            left: 6,
            child: Opacity(
              opacity: .55,
              child: Image.asset(
                _watermarkAsset,
                width: 92,
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            textDirection: TextDirection.rtl,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: _red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.description_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _details,
                  maxLines: 6,
                  textDirection: TextDirection.rtl,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _send(),
                  cursorColor: _red,
                  style: const TextStyle(
                    color: Color(0xFF241512),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'تفاصيل أكثر',
                    filled: false,
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                    hintStyle: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFB29A8D),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sendButton() {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE8432F), Color(0xFFB71309)],
          ),
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD6231C).withValues(alpha: .45),
              blurRadius: 20,
              offset: const Offset(0, 7),
            ),
            BoxShadow(
              color: const Color(0x33F5B301),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: _send,
          child: Container(
            width: 230,
            padding: const EdgeInsets.symmetric(vertical: 16),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: TextDirection.rtl,
              children: [
                Transform.flip(
                  flipX: true,
                  child: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                const Text(
                  'إرسال',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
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

class _HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool light;
  const _HeaderCircleButton({
    required this.icon,
    required this.onTap,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: light ? const Color(0x33FFFFFF) : const Color(0xFFF5F5F5),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            icon,
            size: 19,
            color: light ? Colors.white : const Color(0xFF6E5B53),
          ),
        ),
      ),
    );
  }
}

class _AccountMetric extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  const _AccountMetric({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 34, color: color),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: brandRedDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
}

class _CouponCard extends StatelessWidget {
  final String code;
  final String label;
  final bool copied;
  final VoidCallback onCopy;

  const _CouponCard({
    required this.code,
    required this.label,
    required this.copied,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: dark ? const Color(0xFF352C28) : const Color(0xFFF3E7DC),
        ),
      ),
      child: Row(
        children: [
          Transform.rotate(
            angle: -.12,
            child: const Icon(Icons.local_offer_rounded,
                color: brandRed, size: 32),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  code,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: brandRed,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Container(
              width: 1,
              height: 40,
              color: cs.outlineVariant.withValues(alpha: .7)),
          const SizedBox(width: 10),
          InkWell(
            onTap: onCopy,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: copied ? brandRed : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: brandRed, width: 2),
              ),
              child: copied
                  ? const Icon(Icons.check_rounded,
                      size: 17, color: Colors.white)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Offers                                                              */
/* ------------------------------------------------------------------ */

class OffersPage extends StatefulWidget {
  final ShopCatalog catalog;
  final Function(Offer) onAddOffer;
  final Future<void> Function() onRefresh;
  final VoidCallback onBrowse;
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenNotifications;
  final int cartCount;
  final int unreadAnnouncements;

  const OffersPage({
    super.key,
    required this.catalog,
    required this.onAddOffer,
    required this.onRefresh,
    required this.onBrowse,
    required this.theme,
    required this.onThemeChanged,
    required this.onOpenCart,
    required this.onOpenNotifications,
    required this.cartCount,
    required this.unreadAnnouncements,
  });

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
  int _filter = 0;

  static const List<String> _filters = [
    'كل العروض',
    'فراخ طازجة',
    'دواجن',
    'مصنعات'
  ];

  bool _matches(Offer o) {
    switch (_filter) {
      case 1:
        return o.name.contains('فراخ') ||
            o.desc.contains('فراخ') ||
            o.desc.contains('دجاج');
      case 2:
        return o.name.contains('دجاج') ||
            o.desc.contains('دجاج') ||
            o.name.contains('فراخ');
      case 3:
        return o.desc.contains('سجق') ||
            o.desc.contains('كفتة') ||
            o.desc.contains('بانيه') ||
            o.name.contains('مشويات');
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final offers = widget.catalog.offers.where(_matches).toList();

    return Stack(
      children: [
        const _BlushBackdrop(),
        RefreshIndicator(
          onRefresh: widget.onRefresh,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 150),
            children: [
              _StoreTopBar(
                catalog: widget.catalog,
                theme: widget.theme,
                onThemeChanged: widget.onThemeChanged,
                onNotifications: widget.onOpenNotifications,
                onCart: widget.onOpenCart,
                cartCount: widget.cartCount,
                unread: widget.unreadAnnouncements,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _OffersBanner(onTap: widget.onBrowse),
                    const SizedBox(height: 13),
                    _SearchPill(
                        hint: 'ابحث عن منتج أو صنف...', onTap: widget.onBrowse),
                    const SizedBox(height: 13),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final selected = _filter == i;
                          return Material(
                            color: selected
                                ? brandRed
                                : (dark ? espressoSoft : Colors.white),
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => setState(() => _filter = i),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selected
                                        ? brandRed
                                        : (dark
                                            ? const Color(0xFF352C28)
                                            : const Color(0xFFF1E5DA)),
                                  ),
                                ),
                                child: Text(
                                  _filters[i],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color:
                                        selected ? Colors.white : cs.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (offers.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: cs.outlineVariant.withValues(alpha: .7)),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.local_offer_outlined,
                                size: 46, color: cs.outlineVariant),
                            const SizedBox(height: 12),
                            Text(
                              'لا توجد عروض في هذا القسم',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'تصفح كل العروض أو المنيو، نضيف باقات جديدة باستمرار.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                  height: 1.6),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () => setState(() => _filter = 0),
                              icon: const Icon(Icons.local_offer_outlined,
                                  size: 17),
                              label: const Text('كل العروض'),
                            ),
                          ],
                        ),
                      )
                    else
                      ...offers.map(
                        (offer) => _OfferCard(
                          offer: offer,
                          onOpen: () => widget.onAddOffer(offer),
                          onAdd: () => widget.onAddOffer(offer),
                        ),
                      ),
                    const SizedBox(height: 4),
                    _OfferPromo(onTap: widget.onBrowse),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: brandGold.withValues(alpha: dark ? .16 : .13),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline,
                              color: brandRed, size: 19),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'الأسعار تشمل تجهيز الطلب. يمكنك تحديد ميعاد وصول المندوب عند إتمام الطلب.',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurface,
                                  height: 1.5),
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
      ],
    );
  }
}

class _OffersBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _OffersBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 158,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [Color(0xFFC40A11), Color(0xFF7C0306)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 122,
                child: Image.asset(
                  'assets/design/home_chicken.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerLeft,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              Positioned(
                right: 100,
                top: 0,
                bottom: 0,
                width: 62,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFB8080E).withValues(alpha: 0),
                        const Color(0xFF9E0509),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 140, left: 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'عروض وخصومات التوفير',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        height: 1.25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'على فراخ ودواجن ومصنعاتنا الطازجة',
                      style: TextStyle(
                        color: Color(0xFFFFE7DE),
                        fontSize: 11.5,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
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

class _OfferPromo extends StatelessWidget {
  final VoidCallback onTap;

  const _OfferPromo({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 104,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [Color(0xFFA8060B), Color(0xFF6B0203)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 150,
                child: Image.asset(
                  'assets/products/sausage.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              Positioned(
                right: 120,
                top: 0,
                bottom: 0,
                width: 40,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF6B0203).withValues(alpha: 0),
                        const Color(0xFF6B0203),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 132, left: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'عروض خاصة',
                      style: TextStyle(
                        color: brandGold,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Text(
                      'لفترة محدودة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _GoldPill(label: 'استغل العرض الآن', onTap: onTap),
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

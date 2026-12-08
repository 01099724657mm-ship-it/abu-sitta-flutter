import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'models.dart';
import 'backend.dart';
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

int _offerPercent(Offer o) => o.oldPrice > o.price
    ? (((o.oldPrice - o.price) * 100) / o.oldPrice).round()
    : 0;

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
    {'label': 'الدواجن', 'category': 'فراخ كاملة', 'emoji': '🐔'},
    {'label': 'أجزاء الدجاج', 'category': 'قطع الدواجن', 'emoji': '🍗'},
    {'label': 'المصنعات', 'category': 'مشويات ومصنعات', 'emoji': '🥓'},
    {'label': 'مجمدات', 'category': 'مفرزنات', 'emoji': '❄️'},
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
    final offers = widget.catalog.offers;
    final popular = widget.catalog.products
        .where((p) => p.popular && p.available)
        .take(8)
        .toList();

    return Stack(
      children: [
        const _PremBackdrop(),
        RefreshIndicator(
          color: brandRed,
          onRefresh: widget.onRefresh,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 150),
            children: [
              _PremHeader(
                theme: widget.theme,
                onThemeChanged: widget.onThemeChanged,
                onNotifications: widget.onOpenNotifications,
                onCart: widget.onOpenCart,
                cartCount: widget.cartCount,
                unread: widget.unreadAnnouncements,
                address: widget.address,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PremHero(
                      onShop: () => widget.goMenu('الكل'),
                    ),
                    const SizedBox(height: 14),
                    _PremSearch(
                      onTap: () => widget.goMenu('الكل'),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 88,
                      child: Row(
                        children: [
                          for (var i = 0; i < _chips.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: _PremChip(
                                chip: _chips[i],
                                selected: i == 0,
                                onTap: () => widget
                                    .onOpenCategory(_chips[i]['category']!),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (popular.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _PremSectionRow(
                        title: 'الأكثر مبيعاً',
                        actionLabel: 'عرض الكل',
                        onAction: () => widget.goMenu('الكل'),
                      ),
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
                    const SizedBox(height: 20),
                    _PremSectionRow(
                      title: 'تسوق حسب القسم',
                      actionLabel: 'عرض الكل',
                      onAction: () => widget.goMenu('الكل'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                            child: _PremTile(
                                tile: _tiles[0],
                                onTap: () => widget
                                    .onOpenCategory(_tiles[0]['category']!))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _PremTile(
                                tile: _tiles[1],
                                onTap: () => widget
                                    .onOpenCategory(_tiles[1]['category']!))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                            child: _PremTile(
                                tile: _tiles[2],
                                onTap: () => widget
                                    .onOpenCategory(_tiles[2]['category']!))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _PremTile(
                                tile: _tiles[3],
                                onTap: () => widget
                                    .onOpenCategory(_tiles[3]['category']!))),
                      ],
                    ),
                    if (offers.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _PremSectionRow(
                        title: 'عروض اليوم',
                        actionLabel: 'كل العروض',
                        onAction: () => widget.goMenu('الكل'),
                      ),
                      const SizedBox(height: 10),
                      ...offers.take(3).map((o) {
                        final pct = _offerPercent(o);
                        return _PremOfferCard(
                          name: o.name,
                          image: o.image,
                          price: o.price,
                          oldPrice: o.oldPrice,
                          percent: pct,
                          onOpen: () => widget.onAddOffer(o),
                        );
                      }),
                    ],
                    const SizedBox(height: 16),
                    _PremSausageBanner(
                      onTap: () => widget.onOpenCategory('مشويات ومصنعات'),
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

/* ------------------------------------------------------------------ */
/* Premium home widgets                                                */
/* ------------------------------------------------------------------ */

class _PremBackdrop extends StatelessWidget {
  const _PremBackdrop();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.9),
            radius: 1.6,
            colors: const [Color(0xFF240608), Color(0xFF0C0505)],
          ),
        ),
      ),
    );
  }
}

class _PremHeader extends StatelessWidget {
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onNotifications;
  final VoidCallback onCart;
  final int cartCount;
  final int unread;
  final String address;

  const _PremHeader({
    required this.theme,
    required this.onThemeChanged,
    required this.onNotifications,
    required this.onCart,
    required this.cartCount,
    required this.unread,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: CustomPaint(painter: _PremHeaderPainter()),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      padding: const EdgeInsets.all(2.2),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: goldGradient,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x59E8B54A),
                            blurRadius: 16,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/design/brand_rooster.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const Positioned(
                      top: -13,
                      left: 0,
                      right: 0,
                      child: Text(
                        '👑',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 19, height: 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'أبو سته',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded,
                              color: brandGold, size: 13),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              'أسيوط – المندوب',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFE8C97C),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _PremIcon(
                    icon: Icons.shopping_bag_outlined,
                    badge: cartCount,
                    onTap: onCart),
                const SizedBox(width: 6),
                _PremIcon(
                  icon: themeIcon(theme),
                  onTap: () {
                    final next = theme == ThemeMode.light
                        ? ThemeMode.dark
                        : theme == ThemeMode.dark
                            ? ThemeMode.system
                            : ThemeMode.light;
                    onThemeChanged(next);
                  },
                ),
                const SizedBox(width: 6),
                _PremIcon(
                    icon: Icons.notifications_none_rounded,
                    badge: unread,
                    onTap: onNotifications),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PremHeaderPainter extends CustomPainter {
  const _PremHeaderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF120505), Color(0xFF1E0708)],
        ).createShader(rect),
    );

    // red glow top-right (behind the rooster seal)
    final glow =
        Rect.fromCircle(center: Offset(w * .88, h * .10), radius: w * .55);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xA6C40A10), Color(0x00C40A10)],
        ).createShader(glow),
    );

    // red swoosh along the bottom edge
    final swoosh = Path()
      ..moveTo(0, h * .78)
      ..quadraticBezierTo(w * .35, h * .58, w * .62, h * .82)
      ..quadraticBezierTo(w * .82, h * .98, w, h * .74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      swoosh,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE01A1F), Color(0xFF7C0407)],
        ).createShader(Rect.fromLTWH(0, h * .55, w, h * .45)),
    );
    final goldLine = Path()
      ..moveTo(0, h * .78)
      ..quadraticBezierTo(w * .35, h * .58, w * .62, h * .82)
      ..quadraticBezierTo(w * .82, h * .98, w, h * .74);
    canvas.drawPath(
      goldLine,
      Paint()
        ..color = brandGold.withValues(alpha: .85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PremIcon extends StatelessWidget {
  final IconData icon;
  final int badge;
  final VoidCallback? onTap;

  const _PremIcon({required this.icon, this.badge = 0, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: badge > 0,
      backgroundColor: brandRed,
      textColor: Colors.white,
      offset: const Offset(-2, 2),
      label: Text(
        '$badge',
        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, color: Colors.white, size: 23),
          ),
        ),
      ),
    );
  }
}

class _PremHero extends StatelessWidget {
  final VoidCallback onShop;

  const _PremHero({required this.onShop});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFD10A11), Color(0xFF6E0204)],
        ),
        boxShadow: [
          BoxShadow(
            color: brandRed.withValues(alpha: .40),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 200,
            child: Image.asset(
              'assets/design/home_rooster.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          Positioned(
            left: 150,
            top: 0,
            bottom: 0,
            width: 70,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFFC40A10).withValues(alpha: 0),
                    const Color(0xFFC40A10),
                  ],
                ),
              ),
            ),
          ),
          // golden light streaks sweeping across the red background
          Positioned(
            right: -60,
            top: -70,
            height: 420,
            child: Transform.rotate(
              angle: -0.6,
              child: Container(
                width: 26,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFFFFD24D).withValues(alpha: 0),
                      const Color(0xFFFFD24D).withValues(alpha: .50),
                      const Color(0xFFFFD24D).withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 60,
            top: -80,
            height: 420,
            child: Transform.rotate(
              angle: -0.6,
              child: Container(
                width: 10,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFFFFE9A8).withValues(alpha: 0),
                      const Color(0xFFFFE9A8).withValues(alpha: .38),
                      const Color(0xFFFFE9A8).withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 16,
            bottom: 16,
            left: 168,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'عرض الدواجن',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(color: Color(0x99000000), blurRadius: 10),
                    ],
                  ),
                ),
                const Text(
                  'والمصنعات',
                  style: TextStyle(
                    color: Color(0xFFFFD24D),
                    fontSize: 24,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(color: Color(0x99000000), blurRadius: 12),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onShop,
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFC933), Color(0xFFF0A72E)],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFFFFC933).withValues(alpha: .45),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'بافضل الأسعار',
                            style: TextStyle(
                              color: Color(0xFF2A1A17),
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: const Icon(Icons.chevron_left_rounded,
                                color: Color(0xFF2A1A17), size: 19),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PremSearch extends StatelessWidget {
  final VoidCallback onTap;

  const _PremSearch({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: .35),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          height: 54,
          padding: const EdgeInsets.only(right: 18, left: 6),
          alignment: Alignment.center,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'ابحث عن منتج أو صنف...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFE01A1F), Color(0xFF9E0509)],
                  ),
                ),
                child: const Icon(Icons.search_rounded,
                    color: Colors.white, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremChip extends StatelessWidget {
  final Map<String, String> chip;
  final bool selected;
  final VoidCallback onTap;

  const _PremChip({
    required this.chip,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final emoji = chip['emoji']!;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: selected ? null : const Color(0xFFFFF6E8),
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFE01A1F), Color(0xFF9E0509)],
                  )
                : null,
            border: Border.all(
              color:
                  selected ? const Color(0xFFFFD98A) : const Color(0xFFF2C64D),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? brandRed.withValues(alpha: .40)
                    : Colors.black.withValues(alpha: .30),
                blurRadius: selected ? 12 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 30, height: 1)),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  chip['label']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: selected ? Colors.white : const Color(0xFF2A1A17),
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

class _PremSectionRow extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _PremSectionRow({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.grid_view_rounded, color: brandRed, size: 20),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
        if (actionLabel != null)
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.sell_outlined, color: brandGold, size: 15),
                    const SizedBox(width: 4),
                    Text(
                      actionLabel!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: brandGold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PremTile extends StatelessWidget {
  final Map<String, String> tile;
  final VoidCallback onTap;

  const _PremTile({required this.tile, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 96,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFF2C64D).withValues(alpha: .85),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .35),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                tile['image']!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const ColoredBox(color: Color(0xFF241616)),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      Color(0xF2070303),
                      Color(0xC2070303),
                      Colors.transparent,
                    ],
                    stops: [0, .55, 1],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tile['title']!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: brandRed,
                      ),
                      child: const Icon(Icons.chevron_left_rounded,
                          color: Colors.white, size: 19),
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

class _PremOfferCard extends StatelessWidget {
  final String name;
  final String image;
  final int price;
  final int oldPrice;
  final int percent;
  final VoidCallback onOpen;

  const _PremOfferCard({
    required this.name,
    required this.image,
    required this.price,
    required this.oldPrice,
    required this.percent,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            height: 172,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [Color(0xFFFFF3DC), Color(0xFFF7DFAE)],
              ),
              border: Border.all(
                color: const Color(0xFFF2C64D),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF2C64D).withValues(alpha: .30),
                  blurRadius: 20,
                  offset: const Offset(0, 9),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: .35),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // product photo on the right (mockup)
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: 150,
                  child: Image.asset(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const ColoredBox(color: Color(0xFFE7D3A8)),
                  ),
                ),
                Positioned(
                  right: 118,
                  top: 0,
                  bottom: 0,
                  width: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          const Color(0xFFF7DFAE).withValues(alpha: 0),
                          const Color(0xFFF7DFAE),
                        ],
                      ),
                    ),
                  ),
                ),
                // scalloped discount seal on the left (mockup)
                if (percent > 0)
                  Positioned(
                    left: 10,
                    top: 12,
                    child: Transform.rotate(
                      angle: -0.14,
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFE01A1F), Color(0xFF9E0509)],
                          ),
                          border: Border.all(
                            color: const Color(0xFFFFD98A),
                            width: 2.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: brandRed.withValues(alpha: .45),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'خصم',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                height: 1.05,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '$percent%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                height: 1.05,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                // content between seal and photo
                Positioned(
                  left: 12,
                  right: 138,
                  top: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Color(0xFF2A1A17),
                          fontSize: 18,
                          height: 1.15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: brandRed,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'جودة عالية .. سعر مناسب',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Text(
                            '$price',
                            style: const TextStyle(
                              fontSize: 26,
                              height: 1,
                              fontWeight: FontWeight.w900,
                              color: brandRed,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 3),
                            child: Text(
                              'ج.م',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF8E0509),
                              ),
                            ),
                          ),
                          if (oldPrice > price) ...[
                            const SizedBox(width: 7),
                            Text(
                              '$oldPrice ج.م',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF8A7A6A),
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: onOpen,
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFE01A1F),
                                    Color(0xFF9E0509)
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: brandRed.withValues(alpha: .45),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.shopping_cart_rounded,
                                      color: Colors.white, size: 14),
                                  SizedBox(width: 6),
                                  Text(
                                    'اطلب الآن',
                                    style: TextStyle(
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
                      ),
                    ],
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

class _PremSausageBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _PremSausageBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 108,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFE01A1F), Color(0xFF7C0407)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 160,
                child: Image.asset(
                  'assets/products/sausage.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              Positioned(
                right: 130,
                top: 0,
                bottom: 0,
                width: 44,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        const Color(0xFF7C0407).withValues(alpha: 0),
                        const Color(0xFF7C0407),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 14, right: 140),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'مصنعات دجاج بمداق مميز',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onTap,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFFC933), Color(0xFFF0A72E)],
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.chevron_left_rounded,
                                  color: Color(0xFF2A1A17), size: 16),
                              SizedBox(width: 3),
                              Text(
                                'تسوق الآن',
                                style: TextStyle(
                                  color: Color(0xFF2A1A17),
                                  fontSize: 12,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _RoyalBackdrop extends StatelessWidget {
  const _RoyalBackdrop();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.35),
            radius: 1.45,
            colors: dark
                ? const [Color(0xFF1B0809), Color(0xFF080303)]
                : const [creamBg, creamSoft],
          ),
        ),
      ),
    );
  }
}

class _RoyalHeader extends StatelessWidget {
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onNotifications;
  final int unread;

  const _RoyalHeader({
    required this.theme,
    required this.onThemeChanged,
    required this.onNotifications,
    required this.unread,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: CustomPaint(painter: _RoyalHeaderPainter()),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  padding: const EdgeInsets.all(2.4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: goldGradient,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x66E8B54A),
                        blurRadius: 18,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/design/brand_rooster.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Image.asset(
                    'assets/design/brand_logo.png',
                    height: 94,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 8),
                _RoyalIconButton(
                  icon: Icons.notifications_none_rounded,
                  badge: unread,
                  onTap: onNotifications,
                ),
                const SizedBox(width: 7),
                _RoyalIconButton(
                  icon: themeIcon(theme),
                  onTap: () {
                    final next = theme == ThemeMode.light
                        ? ThemeMode.dark
                        : theme == ThemeMode.dark
                            ? ThemeMode.system
                            : ThemeMode.light;
                    onThemeChanged(next);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RoyalHeaderPainter extends CustomPainter {
  const _RoyalHeaderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B0505), Color(0xFF1D0809)],
        ).createShader(rect),
    );

    final glowRect =
        Rect.fromCircle(center: Offset(w * .17, h * .92), radius: w * .62);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x99B8080E), Color(0x00B8080E)],
        ).createShader(glowRect),
    );

    // Diagonal red ribbons across the top corners (mockup).
    Path cornerRibbon(Alignment side) {
      return Path()
        ..moveTo(side == Alignment.centerLeft ? 0 : w, 0)
        ..lineTo(side == Alignment.centerLeft ? w * .34 : w * .66, 0)
        ..lineTo(side == Alignment.centerLeft ? w * .17 : w * .83, h * .40)
        ..lineTo(side == Alignment.centerLeft ? 0 : w, h * .30)
        ..close();
    }

    for (final side in const [Alignment.centerLeft, Alignment.centerRight]) {
      final ribbon = cornerRibbon(side);
      canvas.drawPath(
        ribbon,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE01A1F), Color(0xFF7C0407)],
          ).createShader(Offset.zero & size),
      );
      canvas.drawPath(
        ribbon,
        Paint()
          ..color = brandGold.withValues(alpha: .75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    final back = Path()
      ..moveTo(0, h * .80)
      ..quadraticBezierTo(w * .30, h * .62, w * .58, h * .80)
      ..quadraticBezierTo(w * .80, h * .94, w, h * .74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..color = brandRedDeep);

    final front = Path()
      ..moveTo(0, h * .88)
      ..quadraticBezierTo(w * .28, h * .72, w * .56, h * .88)
      ..quadraticBezierTo(w * .80, h * 1.0, w, h * .84)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      front,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE01A1F), brandRed],
        ).createShader(Rect.fromLTWH(0, h * .65, w, h * .35)),
    );

    final goldLine = Path()
      ..moveTo(0, h * .88)
      ..quadraticBezierTo(w * .28, h * .72, w * .56, h * .88)
      ..quadraticBezierTo(w * .80, h * 1.0, w, h * .84);
    canvas.drawPath(
      goldLine,
      Paint()
        ..color = brandGold.withValues(alpha: .8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoyalIconButton extends StatelessWidget {
  final IconData icon;
  final int badge;
  final VoidCallback? onTap;

  const _RoyalIconButton({required this.icon, this.badge = 0, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: badge > 0,
      backgroundColor: brandRed,
      textColor: Colors.white,
      label: Text(
        '$badge',
        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900),
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF140B0B),
              border: Border.all(
                color: brandGold.withValues(alpha: .8),
                width: 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .45),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 21),
          ),
        ),
      ),
    );
  }
}

class _RoyalSeal extends StatelessWidget {
  final String line1;
  final String line2;
  final double size;

  const _RoyalSeal({
    required this.line1,
    required this.line2,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: goldGradient,
        border: Border.all(color: const Color(0xFF7A5200), width: 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: brandGold.withValues(alpha: .35),
            blurRadius: 14,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            line1,
            style: TextStyle(
              color: charcoal,
              fontSize: size * .20,
              height: 1.05,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            line2,
            style: TextStyle(
              color: charcoal,
              fontSize: size * .19,
              height: 1.05,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoyalHeroOffer extends StatelessWidget {
  final Offer offer;
  final VoidCallback onTap;

  const _RoyalHeroOffer({required this.offer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _RoyalHeroCard(
      image: offer.image,
      onTap: onTap,
    );
  }
}

class _RoyalHeroStatic extends StatelessWidget {
  final VoidCallback onTap;

  const _RoyalHeroStatic({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _RoyalHeroCard(
      image: 'assets/products/chicken_whole.jpeg',
      onTap: onTap,
    );
  }
}

class _RoyalHeroCard extends StatelessWidget {
  final String image;
  final VoidCallback onTap;

  const _RoyalHeroCard({required this.image, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: brandGold.withValues(alpha: .9),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .5),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: brandGold.withValues(alpha: .18),
            blurRadius: 26,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ProductImage(image: image, borderRadius: BorderRadius.zero),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFA080404),
                  Color(0xE6080404),
                  Color(0x99100505),
                  Colors.transparent,
                ],
                stops: [0, .42, .68, .95],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66000000),
                  Colors.transparent,
                  Color(0x88000000)
                ],
                stops: [0, .45, 1],
              ),
            ),
          ),
          Positioned(
            left: 14,
            top: 12,
            bottom: 12,
            right: 138,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'عروض خاصة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: royalGold,
                    fontSize: 27,
                    height: 1.02,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(color: Color(0xCC000000), blurRadius: 10),
                    ],
                  ),
                ),
                const Text(
                  'من أبو ستّه',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 31,
                    height: 1.02,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(color: Color(0xAA000000), blurRadius: 12),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: royalRedGradient,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: brandGold.withValues(alpha: .55),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Text(
                    'جودة عالية .. أسعار مناسبة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const _RoyalSeal(line1: '100%', line2: 'طازة', size: 62),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _RoyalHeroCurls()),
            ),
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(onTap: onTap),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoyalHeroCurls extends CustomPainter {
  const _RoyalHeroCurls();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void curl(Offset center, double radius) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = const Color(0xFFC40A10)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7,
      );
      canvas.drawCircle(
        center,
        radius + 4.5,
        Paint()
          ..color = brandGold.withValues(alpha: .9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    curl(const Offset(0, 0), w * .20);
    curl(Offset(0, h), w * .15);
    curl(Offset(w, h), w * .13);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoyalSearchPill extends StatelessWidget {
  final String hint;
  final VoidCallback onTap;

  const _RoyalSearchPill({required this.hint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF120B0B),
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: brandGold.withValues(alpha: .9),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: brandGold.withValues(alpha: .16),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  hint,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFBFB2A8),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.search_rounded, color: brandGold, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoyalSectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _RoyalSectionTitle(
      {required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 4,
          height: 21,
          decoration: BoxDecoration(
            gradient: goldGradient,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 17.5,
              fontWeight: FontWeight.w900,
              color: dark ? Colors.white : ink,
            ),
          ),
        ),
        if (actionLabel != null)
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      actionLabel!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: brandGold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_left_rounded,
                        size: 16, color: brandGold),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RoyalFeatureCard extends StatelessWidget {
  final String name;
  final String desc;
  final String image;
  final int price;
  final int oldPrice;
  final String ribbon;
  final IconData ribbonIcon;
  final VoidCallback onAdd;
  final VoidCallback onOpen;

  const _RoyalFeatureCard({
    required this.name,
    required this.desc,
    required this.image,
    required this.price,
    required this.ribbon,
    required this.ribbonIcon,
    required this.onAdd,
    required this.onOpen,
    this.oldPrice = 0,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          gradient: goldBorderGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: brandGold.withValues(alpha: .20),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: .40),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(2.4),
        child: Material(
          color: dark ? const Color(0xFF120A0A) : creamCard,
          borderRadius: BorderRadius.circular(21.6),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen,
            child: Stack(
              children: [
                SizedBox(
                  height: 176,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 128,
                        height: double.infinity,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ProductImage(
                                image: image,
                                borderRadius: BorderRadius.zero,
                              ),
                            ),
                            const Positioned(
                              right: 5,
                              top: 44,
                              child: _RoyalSeal(
                                  line1: '100%', line2: 'طازة', size: 40),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(13, 12, 8, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 17.5,
                                  height: 1.15,
                                  fontWeight: FontWeight.w900,
                                  color: dark ? royalGold : ink,
                                ),
                              ),
                              if (desc.isNotEmpty)
                                Text(
                                  desc,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: dark
                                        ? const Color(0xFFA79B93)
                                        : mutedInk,
                                  ),
                                ),
                              const Spacer(),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$price',
                                    style: const TextStyle(
                                      fontSize: 25,
                                      height: 1,
                                      fontWeight: FontWeight.w900,
                                      color: brandGold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 3),
                                    child: Text(
                                      'ج.م',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                        color: brandRed,
                                      ),
                                    ),
                                  ),
                                  if (oldPrice > price) ...[
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 3),
                                        child: Text(
                                          '$oldPrice ج.م',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            color: Color(0xFF9E9089),
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  gradient: royalRedGradient,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: brandGold.withValues(alpha: .35),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: brandRed.withValues(alpha: .45),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.shopping_cart_rounded,
                                        color: Colors.white, size: 14),
                                    SizedBox(width: 5),
                                    Text(
                                      'أضف للسلة',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 22,
                  right: -58,
                  width: 170,
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: Container(
                      height: 27,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFE01A1F), Color(0xFF8E0509)],
                        ),
                        border: Border.all(
                          color: brandGold.withValues(alpha: .85),
                          width: 1.1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .4),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(ribbonIcon, color: brandGold, size: 12),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              ribbon,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                              ),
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
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Products / menu                                                     */
/* ------------------------------------------------------------------ */

/* ------------------------------------------------------------------ */
/* Category icon used by the menu chips                                */
/* ------------------------------------------------------------------ */

IconData _menuCategoryIcon(String label) {
  if (label.contains('مفضل')) return Icons.favorite_rounded;
  if (label.contains('فراخ') || label.contains('دواجن')) {
    return Icons.set_meal_rounded;
  }
  if (label.contains('صدور') || label.contains('أجنحة')) {
    return Icons.restaurant_rounded;
  }
  if (label.contains('لحوم') ||
      label.contains('كفتة') ||
      label.contains('سجق')) {
    return Icons.kebab_dining_rounded;
  }
  if (label.contains('الكل')) return Icons.apps_rounded;
  return Icons.local_dining_rounded;
}

class ProductsPage extends StatefulWidget {
  final ShopCatalog catalog;
  final Map<String, int> cartQtyByName;
  final Function(Product) onAdd;
  final Function(Product) onRemove;
  final Function(Product) onOpen;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final ValueNotifier<String> categoryFilter;
  final Widget? footer;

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
    this.footer,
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

  void _openFilterSheet() => _showMenuOptions(sortOnly: false);

  void _openSortSheet() => _showMenuOptions(sortOnly: true);

  void _showMenuOptions({required bool sortOnly}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: dark ? espressoCard : creamCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Widget option(String label, bool active, VoidCallback onTap) {
            return Material(
              color: active
                  ? (dark ? brandRed : brandRedDeep)
                  : (dark ? const Color(0xFF1A1010) : creamSoft),
              borderRadius: BorderRadius.circular(30),
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: onTap,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: active
                          ? brandRedLight
                          : (dark
                              ? const Color(0xFF2C1818)
                              : const Color(0xFFEEDFD0)),
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: active
                          ? Colors.white
                          : Theme.of(ctx).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(ctx).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  sortOnly ? 'ترتيب حسب' : 'فلترة المنتجات',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(ctx).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 14),
                if (!sortOnly) ...[
                  Text(
                    'طريقة العرض',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      option('قائمة', !_wideLayout, () {
                        setState(() => _wideLayout = false);
                        setSheet(() {});
                      }),
                      option('شبكة', _wideLayout, () {
                        setState(() => _wideLayout = true);
                        setSheet(() {});
                      }),
                    ],
                  ),
                  const SizedBox(height: 18),
                ],
                Text(
                  'الترتيب',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    option('الافتراضي', _sort == 0, () {
                      setState(() => _sort = 0);
                      setSheet(() {});
                    }),
                    option('الأقل سعراً', _sort == 1, () {
                      setState(() => _sort = 1);
                      setSheet(() {});
                    }),
                    option('الأعلى سعراً', _sort == 2, () {
                      setState(() => _sort = 2);
                      setSheet(() {});
                    }),
                    option('حسب الاسم', _sort == 3, () {
                      setState(() => _sort = 3);
                      setSheet(() {});
                    }),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filters = <String>[...widget.catalog.categories, 'المفضلة'];
    var list = widget.catalog.products.where((p) {
      if (!p.available) return false;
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

    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: dark
                    ? [
                        BoxShadow(
                          color: brandRed.withValues(alpha: .16),
                          blurRadius: 24,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: TextField(
                textAlign: TextAlign.left,
                onChanged: (v) => setState(() => _query = v.trim()),
                style:
                    TextStyle(color: cs.onSurface, fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  hintText: 'ابحث في المنيو...',
                  hintStyle: TextStyle(
                      color: cs.onSurfaceVariant, fontWeight: FontWeight.w700),
                  filled: true,
                  fillColor: dark ? const Color(0xFF141010) : creamCard,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(27),
                    borderSide: BorderSide(
                      color: dark
                          ? brandRed.withValues(alpha: .40)
                          : const Color(0xFFF1DCCB),
                      width: dark ? 1.3 : 1.2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(
                      color: dark ? brandRedLight : brandRed,
                      width: 1.6,
                    ),
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(Icons.search_rounded,
                        color: dark ? brandRedLight : brandRed, size: 21),
                  ),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 38, minHeight: 38),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() => _query = ''),
                        ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: filters.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              if (i == filters.length) {
                return Material(
                  color: _wideLayout
                      ? brandRed
                      : (dark ? const Color(0xFF1A1010) : creamCard),
                  borderRadius: BorderRadius.circular(30),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: () => setState(() => _wideLayout = !_wideLayout),
                    child: Container(
                      width: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: _wideLayout
                              ? brandRedLight
                              : (dark
                                  ? const Color(0xFF2C1818)
                                  : const Color(0xFFEEDFD0)),
                          width: 1.2,
                        ),
                      ),
                      child: Icon(
                        Icons.grid_view_rounded,
                        size: 19,
                        color: _wideLayout
                            ? Colors.white
                            : (dark ? Colors.white : ink),
                      ),
                    ),
                  ),
                );
              }
              final label = filters[i];
              final selected = _category == label;
              return Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(30),
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => setState(() => _category = label),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: selected
                          ? (dark ? brandRed : brandRedDeep)
                          : (dark ? const Color(0xFF171213) : creamCard),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: selected
                            ? brandRedLight
                            : (dark
                                ? const Color(0xFF352626)
                                : const Color(0xFFEEDFD0)),
                        width: 1.1,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: brandRed.withValues(
                                    alpha: dark ? .55 : .35),
                                blurRadius: 16,
                                offset: const Offset(0, 5),
                              ),
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _menuCategoryIcon(label),
                          size: 17,
                          color: selected
                              ? Colors.white
                              : (dark ? const Color(0xFFE7DCD4) : brandRed),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          label,
                          style: TextStyle(
                            color: selected ? Colors.white : cs.onSurface,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: MenuPill(
                  icon: Icons.filter_alt_rounded,
                  label: 'فلتر',
                  iconAfter: true,
                  onTap: _openFilterSheet,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MenuPill(
                  icon: Icons.swap_vert_rounded,
                  label: 'ترتيب حسب',
                  onTap: _openSortSheet,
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
                        if (constraints.maxWidth >= 760) {
                          // Wide screens keep a grid.
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 140),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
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
                                onFavorite: () =>
                                    widget.onToggleFavorite(p.name),
                                onAdd: () => widget.onOpen(p),
                                onRemove: () => widget.onRemove(p),
                                onOpen: () => widget.onOpen(p),
                              );
                            },
                          );
                        }
                        // Phone: mockup-style single-column menu cards.
                        final footer = widget.footer;
                        return ListView.builder(
                          padding: EdgeInsets.only(
                              top: 8, bottom: footer != null ? 0 : 140),
                          itemCount: list.length + (footer != null ? 1 : 0),
                          itemBuilder: (_, i) {
                            if (i >= list.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: footer,
                              );
                            }
                            final p = list[i];
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: MenuProductCard(
                                product: p,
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

class OrdersPage extends StatefulWidget {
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

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  List<OrderRecord> _serverOrders = const [];
  bool _fetching = true;

  @override
  void initState() {
    super.initState();
    unawaited(_fetchServerOrders());
  }

  Future<void> _fetchServerOrders() async {
    try {
      final rows = await BasitBackend.myOrders();
      if (!mounted) return;
      setState(() {
        _serverOrders = rows
            .where((row) => (row['id'] ?? '').toString().isNotEmpty)
            .map(OrderRecord.fromServerRow)
            .toList(growable: false);
        _fetching = false;
      });
    } catch (_) {
      if (mounted) setState(() => _fetching = false);
    }
  }

  /// Server orders first (they carry live tracking), then any local-only
  /// records that have not been confirmed by the server yet.
  List<OrderRecord> get _mergedOrders {
    final serverIds = _serverOrders.map((o) => o.id).toSet();
    return [
      ..._serverOrders,
      ...widget.orders.where((o) => !serverIds.contains(o.id)),
    ];
  }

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
    if (ok == true) widget.onClear();
  }

  void _sendOrderWhatsapp(BuildContext context, OrderRecord o) {
    final digits = widget.shopPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;
    final b = StringBuffer(
        'السلام عليكم، بخصوص طلبي في ${widget.shopName} (${o.id}):\n');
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
    final orders = _mergedOrders;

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
        RefreshIndicator(
          onRefresh: _fetchServerOrders,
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
                                  _fetching
                                      ? 'جاري تحديث حالة الطلبات...'
                                      : _serverOrders.isNotEmpty
                                          ? '${orders.length} طلب · الحالة محدّثة لحظياً من المتجر'
                                          : '${orders.length} طلب محفوظ على جهازك',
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
                      _EmptyOrders(onBrowse: widget.onBrowse)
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
                                style: TextStyle(
                                    fontSize: 12, color: cs.onSurface),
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
                                    onPressed: () => widget.onReorder(o),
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
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _PersonalInfoScreen(
          name: widget.customerName,
          phone: widget.customerPhone,
          email: widget.customerEmail,
          readPhotoPath: () => widget.customerPhotoPath,
          onChangePhoto: _changeProfilePhoto,
          onSave: widget.onSavePersonalInfo,
        ),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ بياناتك الشخصية')),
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
    final options = [
      (
        ThemeMode.light,
        'مظهر فاتح',
        'مظهر فاتح مع ألوان مريحة للعين',
        Icons.light_mode_rounded,
      ),
      (
        ThemeMode.dark,
        'مظهر داكن',
        'راحة أكبر في الإضاءة المنخفضة',
        Icons.dark_mode_rounded,
      ),
      (
        ThemeMode.system,
        'حسب النظام',
        'يتبع إعدادات النظام تلقائياً',
        Icons.brightness_auto_rounded,
      ),
    ];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        final cs = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'اختر المظهر المناسب لك',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  'يمكنك تغييره في أي وقت من الإعدادات',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                for (final item in options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        widget.onThemeChanged(item.$1);
                        Navigator.pop(sheetContext);
                      },
                      child: Builder(
                        builder: (context) {
                          final selected = widget.theme == item.$1;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            decoration: BoxDecoration(
                              color: selected
                                  ? cs.primary.withValues(alpha: .07)
                                  : cs.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color:
                                    selected ? cs.primary : cs.outlineVariant,
                                width: selected ? 1.6 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: selected
                                        ? cs.primary
                                        : cs.primary.withValues(alpha: .09),
                                  ),
                                  child: Icon(
                                    item.$4,
                                    size: 22,
                                    color: selected ? cs.onPrimary : cs.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.$2,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.$3,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  selected
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked,
                                  size: 22,
                                  color: selected ? cs.primary : cs.outline,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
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
    final digits = widget.catalog.phone.replaceAll(RegExp(r'[^0-9]'), '');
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
  final bool isNetworkImage;
  const _AssistantMessage(this.text,
      {this.fromUser = false, this.imagePath, this.isNetworkImage = false});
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
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_AssistantMessage> _messages = [
    const _AssistantMessage(
      'السلام عليكم ورحمة الله وبركاته 👋🏻\nأهلًا بك في أبو ستة — نسعد بخدمتكم ونستقبل استفساراتكم وملاحظاتكم.',
    ),
  ];

  static const _ackText = 'مرحبًا بك في أبو سته 🌟\n\n'
      'شكرًا لتواصلك معنا.\n'
      'لقد استلمنا رسالتك بنجاح، ويعمل فريق خدمة العملاء على مراجعتها، '
      'وسيتم الرد عليك في أقرب وقت ممكن.\n\n'
      'نقدّر ثقتك بنا، ونسعد دائمًا بخدمتك ❤️\n\n'
      'فريق خدمة عملاء أبو سته';

  Timer? _chatPoll;
  final Set<String> _seenServerIds = {};

  @override
  void initState() {
    super.initState();
    _syncChat();
    // Keep the conversation live: new support replies arrive while open.
    _chatPoll = Timer.periodic(const Duration(seconds: 4), (_) => _syncChat());
  }

  @override
  void dispose() {
    _chatPoll?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Merges the server conversation into the local bubble list without
  /// duplicating messages the user already sees (locally echoed sends).
  Future<void> _syncChat() async {
    if (!BasitBackend.hasSession) return;
    try {
      final rows = await BasitBackend.chatHistory();
      if (!mounted) return;
      final fresh = <_AssistantMessage>[];
      for (final row in rows) {
        final id = row['id']?.toString() ?? '';
        if (_seenServerIds.contains(id)) continue;
        final mine = row['sender']?.toString() == 'customer';
        final body = (row['body'] ?? '').toString();
        final imagePath = (row['image_path'] ?? '').toString();
        // A customer bubble the user already sees locally (optimistic echo).
        if (mine && _messages.any((m) => m.fromUser && m.text == body)) {
          _seenServerIds.add(id);
          continue;
        }
        _seenServerIds.add(id);
        fresh.add(_AssistantMessage(
          mine
              ? body
              : 'رد خدمة العملاء 📩\n\n$body\n\nفريق خدمة عملاء أبو سته',
          fromUser: mine,
          imagePath: imagePath.isNotEmpty ? imagePath : null,
          isNetworkImage: imagePath.startsWith('http'),
        ));
      }
      if (fresh.isEmpty) return;
      setState(() => _messages.addAll(fresh));
      _scrollToEnd();
    } catch (_) {
      // Silent: the next poll retries.
    }
  }

  void _send([String? suggested]) {
    final text = (suggested ?? _input.text).trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_AssistantMessage(text, fromUser: true));
      _messages.add(const _AssistantMessage(_ackText));
      _input.clear();
    });
    _scrollToEnd();
    // Best-effort delivery to the support team (visible in the admin app).
    if (BasitBackend.hasSession) {
      BasitBackend.sendSupportMessage(body: text).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: const Color(0xFFEF1F27),
        systemNavigationBarColor: const Color(0xFFC31414),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFCFAFC),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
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
      ),
    );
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
          'بجهز الصورة…',
          fromUser: true,
          imagePath: picked.path,
        ));
      });
      _scrollToEnd();
      var sentToStaff = false;
      try {
        final url = await BasitBackend.uploadSupportImage(picked.path);
        await BasitBackend.sendSupportMessage(
            body: 'أرسلت صورة', imagePath: url);
        sentToStaff = true;
      } catch (_) {
        sentToStaff = false;
      }
      if (!mounted) return;
      setState(() {
        _messages[_messages.length - 1] = _AssistantMessage(
          'أرسلت صورة',
          fromUser: true,
          imagePath: picked.path,
        );
        _messages.add(_AssistantMessage(
          sentToStaff
              ? 'وصلتني الصورة ✅ واتبعتت لموظف خدمة العملاء.\n'
                  'لو في تفاصيل، اكتبلي هنا (اسم المنتج أو رقم الطلب).'
              : 'وصلتني الصورة ✅ بس ماتبعتتش للموظف لأن النت ضعيف — جرّب تاني أو كلم المحل من أيقونة التليفون فوق.',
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
    final topInset = MediaQuery.of(context).padding.top;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final headerH = w * 328 / 1199;
        return SizedBox(
          width: w,
          height: headerH + topInset,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: const Color(0xFFEF1F27),
                  padding: EdgeInsets.only(top: topInset),
                  child: Image.asset(
                    'assets/design/support_header.jpg',
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
              // Tappable phone circle (top-right corner of the design).
              Positioned(
                top: topInset + headerH * 0.30,
                right: w * 0.04,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openCall(context),
                  child: SizedBox(
                    width: w * 0.16,
                    height: w * 0.16,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildSuggestions() {
    Widget row(String a, String b) => Row(
          children: [
            Expanded(child: _faqChip(a)),
            const SizedBox(width: 10),
            Expanded(child: _faqChip(b)),
          ],
        );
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
      row('أسعار المنتجات', 'العروض والكوبونات'),
      const SizedBox(height: 10),
      row('العروض الخاصة', 'مواعيد التوصيل'),
      const SizedBox(height: 10),
      row('مشكلة في الطلب', 'طريقة الطلب'),
      const SizedBox(height: 12),
      _faqChip('التواصل مع الدعم الفني'),
    ];
  }

  static const _faqIcons = {
    'أسعار المنتجات': Icons.sell_outlined,
    'العروض والكوبونات': Icons.redeem_rounded,
    'العروض الخاصة': Icons.percent_rounded,
    'مواعيد التوصيل': Icons.local_shipping_outlined,
    'مشكلة في الطلب': Icons.report_problem_outlined,
    'طريقة الطلب': Icons.shopping_cart_outlined,
    'التواصل مع الدعم الفني': Icons.support_agent_rounded,
  };

  Widget _faqChip(String question) {
    final icon = _faqIcons[question] ?? Icons.help_outline_rounded;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: () => _send(question),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: const Color(0xFFF0C24B), width: 1.6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFE33A2B), Color(0xFFB71309)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    question,
                    textDirection: TextDirection.rtl,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Color(0xFF241512),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComposer(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              // Send (right edge in RTL)
              Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _send,
                  child: Ink(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFE33A2B), Color(0xFFB71309)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33C31414),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Transform.flip(
                      flipX: true,
                      child: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 22),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFFF0E3DC)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _input,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    textDirection: TextDirection.rtl,
                    cursorColor: brandRed,
                    style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF241512),
                        fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(
                      hintText: 'اكتب رسالتك هنا',
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: Color(0xFFB29A8D),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Photo (left edge in RTL)
              Tooltip(
                message: 'إضافة صورة',
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _pickingPhoto ? null : _choosePhotoSource,
                    child: Ink(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFE33A2B), Color(0xFFB71309)],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x33C31414),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.photo_rounded,
                          color: Colors.white, size: 22),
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
                    child: message.isNetworkImage
                        ? Image.network(
                            imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) => Container(
                              height: 130,
                              color: const Color(0xFFF3ECE8),
                              alignment: Alignment.center,
                              child: const Icon(Icons.broken_image_outlined,
                                  color: Color(0xFF9C8B84)),
                            ),
                          )
                        : Image.file(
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
                            Icon(Icons.send_rounded, size: 14, color: brandRed),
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
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _age.dispose();
    _details.dispose();
    super.dispose();
  }

  String get _message {
    final parts = <String>[
      'السلام عليكم — أنا عايز أشتغل مندوب توصيل في أبو ستة.'
    ];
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

  Future<void> _send() async {
    if (_sending) return;
    setState(() => _sending = true);
    try {
      await BasitBackend.submitJobApplication(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        age: _age.text.trim(),
        details: _details.text.trim(),
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تم الإرسال ✅'),
            content: const Text(
                'استلمنا طلبك ووصل لفريق أبو ستة، وهنتواصل معاك على الرقم ده في أقرب وقت. شكرًا لرغبتك في العمل معنا.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('تم'),
              ),
            ],
          ),
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      // Offline or not signed in: fall back to WhatsApp so the
      // application still reaches the store.
      if (widget.phoneDigits.isNotEmpty) {
        openExternalLink(
          'https://wa.me/${widget.phoneDigits}?text=${Uri.encodeComponent(_message)}',
          context,
          'تعذر فتح واتساب',
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تعذر الإرسال. تأكد من النت وحاول تاني.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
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
              child: Image.asset(flagAsset,
                  width: 26, height: 18, fit: BoxFit.cover),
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
          onTap: _sending ? null : _send,
          child: Container(
            width: 230,
            padding: const EdgeInsets.symmetric(vertical: 16),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: TextDirection.rtl,
              children: [
                if (_sending) ...[
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'جاري الإرسال',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ] else ...[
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
              ],
            ),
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
  final PageController _heroCtrl = PageController();
  int _heroPage = 0;

  static const List<({String label, IconData icon})> _filters = [
    (label: 'كل العروض', icon: Icons.set_meal_rounded),
    (label: 'دواجن', icon: Icons.egg_rounded),
    (label: 'مستلزمات', icon: Icons.kebab_dining_rounded),
    (label: 'لحوم بلدي', icon: Icons.soup_kitchen_rounded),
  ];

  bool _matches(Offer o) {
    switch (_filter) {
      case 1:
        return o.name.contains('دجاج') ||
            o.desc.contains('دجاج') ||
            o.name.contains('فراخ') ||
            o.desc.contains('فراخ');
      case 2:
        return o.desc.contains('سجق') ||
            o.desc.contains('كفتة') ||
            o.desc.contains('بانيه') ||
            o.desc.contains('مصنعات') ||
            o.name.contains('مصنعات');
      case 3:
        return o.name.contains('لحوم') ||
            o.desc.contains('بلدي') ||
            o.name.contains('بلدي') ||
            o.desc.contains('مشويات');
      default:
        return true;
    }
  }

  @override
  void dispose() {
    _heroCtrl.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final all = widget.catalog.offers;
    final offers = all.where(_matches).toList();
    final slides = all.take(4).toList();

    return Stack(
      children: [
        const _RoyalBackdrop(),
        RefreshIndicator(
          color: brandRed,
          onRefresh: widget.onRefresh,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 150),
            children: [
              _RoyalHeader(
                theme: widget.theme,
                onThemeChanged: widget.onThemeChanged,
                onNotifications: widget.onOpenNotifications,
                unread: widget.unreadAnnouncements,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (slides.isEmpty)
                      SizedBox(
                        height: 212,
                        child: _RoyalHeroStatic(onTap: widget.onBrowse),
                      )
                    else ...[
                      SizedBox(
                        height: 212,
                        child: PageView.builder(
                          controller: _heroCtrl,
                          itemCount: slides.length,
                          onPageChanged: (i) => setState(() => _heroPage = i),
                          itemBuilder: (_, i) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: _RoyalHeroOffer(
                              offer: slides[i],
                              onTap: () => widget.onAddOffer(slides[i]),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(slides.length, (i) {
                          final active = i == _heroPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 20 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? brandRed
                                  : (dark
                                      ? Colors.white.withValues(alpha: .40)
                                      : const Color(0x33000000)),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: active
                                    ? brandGold.withValues(alpha: .85)
                                    : Colors.transparent,
                                width: 1,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                    const SizedBox(height: 14),
                    _RoyalSearchPill(
                      hint: 'ابحث عن منتج أو صنف...',
                      onTap: widget.onBrowse,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 46,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final selected = _filter == i;
                          return Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () => setState(() => _filter = i),
                              child: Container(
                                alignment: Alignment.center,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  gradient: selected
                                      ? royalRedGradient
                                      : const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFF171010),
                                            Color(0xFF0C0707),
                                          ],
                                        ),
                                  border: Border.all(
                                    color: brandGold.withValues(
                                        alpha: selected ? .9 : .55),
                                    width: 1.3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: selected
                                          ? brandRed.withValues(alpha: .45)
                                          : Colors.black.withValues(alpha: .35),
                                      blurRadius: selected ? 14 : 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _filters[i].icon,
                                      size: 17,
                                      color: selected
                                          ? Colors.white
                                          : brandGold.withValues(alpha: .9),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _filters[i].label,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                        color: selected
                                            ? Colors.white
                                            : const Color(0xFFE6DCD4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    _RoyalSectionTitle(
                      title: 'عروض أبو ستّه الحصرية',
                      actionLabel: 'تصفح المنيو',
                      onAction: widget.onBrowse,
                    ),
                    const SizedBox(height: 12),
                    if (offers.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: goldBorderGradient,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: royalPanel,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.local_offer_outlined,
                                  size: 46, color: brandGold),
                              const SizedBox(height: 12),
                              Text(
                                'لا توجد عروض في هذا القسم',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'تصفح كل العروض أو المنيو، نضيف باقات جديدة باستمرار.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFA79B93),
                                    height: 1.6),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: brandGold,
                                  side: const BorderSide(color: brandGold),
                                ),
                                onPressed: () => setState(() => _filter = 0),
                                icon: const Icon(Icons.local_offer_outlined,
                                    size: 17),
                                label: const Text('كل العروض'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...offers.map(
                        (o) {
                          final pct = _offerPercent(o);
                          return _RoyalFeatureCard(
                            name: o.name,
                            desc: o.desc,
                            image: o.image,
                            price: o.price,
                            oldPrice: o.oldPrice,
                            ribbon: pct > 0 ? 'خصم $pct%' : 'عرض خاص',
                            ribbonIcon: pct > 0
                                ? Icons.percent_rounded
                                : Icons.workspace_premium_rounded,
                            onAdd: () => widget.onAddOffer(o),
                            onOpen: () => widget.onAddOffer(o),
                          );
                        },
                      ),
                    const SizedBox(height: 4),
                    _OfferPromo(onTap: widget.onBrowse),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: brandGold.withValues(alpha: .45)),
                        color: brandGold.withValues(alpha: .10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline,
                              color: brandGold, size: 19),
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

class _PersonalInfoScreen extends StatefulWidget {
  final String name;
  final String phone;
  final String email;
  final String Function() readPhotoPath;
  final Future<void> Function() onChangePhoto;
  final Future<void> Function({
    required String name,
    required String contactPhone,
  }) onSave;

  const _PersonalInfoScreen({
    required this.name,
    required this.phone,
    required this.email,
    required this.readPhotoPath,
    required this.onChangePhoto,
    required this.onSave,
  });

  @override
  State<_PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<_PersonalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.name);
  late final TextEditingController _phone =
      TextEditingController(text: widget.phone);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await widget.onSave(
        name: _name.text.trim(),
        contactPhone: _phone.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حفظ البيانات: $error')),
      );
    }
  }

  InputDecoration _decoration(String label, String hint, IconData icon) {
    final cs = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: cs.primary, size: 22),
      filled: true,
      fillColor: cs.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: cs.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: cs.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: cs.primary, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final photoPath = widget.readPhotoPath();
    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        children: [
          const _BlushBackdrop(),
          ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 40),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: dark
                        ? [const Color(0xFF7F080D), const Color(0xFF350305)]
                        : [const Color(0xFFE4131B), const Color(0xFF790006)],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(42),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).maybePop(),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white70),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'البيانات الشخصية',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.manage_accounts_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ],
                  ),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -24),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
                    decoration: BoxDecoration(
                      color: dark ? cs.surfaceContainerHighest : Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: cs.outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: brandRed.withValues(alpha: .07),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Stack(
                              children: [
                                Container(
                                  width: 132,
                                  height: 132,
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: brandRed.withValues(alpha: .05),
                                    border: Border.all(
                                      color: brandRed.withValues(alpha: .16),
                                      width: 2,
                                    ),
                                  ),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFEDEDED),
                                    ),
                                    child: ClipOval(
                                      child: photoPath.isEmpty
                                          ? const Icon(
                                              Icons.person_rounded,
                                              size: 82,
                                              color: Color(0xFFB5B5B5),
                                            )
                                          : Image.file(
                                              File(photoPath),
                                              fit: BoxFit.cover,
                                              width: 118,
                                              height: 118,
                                            ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 2,
                                  right: 2,
                                  child: InkWell(
                                    onTap: () async {
                                      await widget.onChangePhoto();
                                      if (mounted) setState(() {});
                                    },
                                    customBorder: const CircleBorder(),
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: cs.primary,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 3,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.photo_camera_rounded,
                                        color: cs.onPrimary,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              'تعديل الصورة الشخصية',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextFormField(
                            controller: _name,
                            textDirection: TextDirection.rtl,
                            decoration: _decoration(
                              'الاسم',
                              'اكتب اسمك هنا',
                              Icons.person_rounded,
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'اكتب الاسم'
                                    : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _phone,
                            keyboardType: TextInputType.phone,
                            textDirection: TextDirection.ltr,
                            decoration: _decoration(
                              'رقم الهاتف',
                              'أدخل رقم هاتفك',
                              Icons.smartphone_rounded,
                            ),
                            validator: (value) {
                              final phone = value?.trim() ?? '';
                              if (phone.isNotEmpty &&
                                  !RegExp(r'^\+?[0-9\s()-]{7,20}$')
                                      .hasMatch(phone)) {
                                return 'اكتب رقم هاتف صحيحًا';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            initialValue: widget.email,
                            readOnly: true,
                            textDirection: TextDirection.ltr,
                            decoration: _decoration(
                              'البريد الإلكتروني',
                              'أدخل بريدك الإلكتروني',
                              Icons.mail_rounded,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cs.primary.withValues(alpha: .07),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.info_rounded,
                                  size: 20,
                                  color: cs.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'يمكنك تحديث بياناتك الشخصية في أي وقت لضمان وصول الإشعارات والخدمات بشكل أفضل.',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.5,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: _saving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.save_rounded),
                            label: Text(
                              _saving ? 'جاري الحفظ...' : 'حفظ التغييرات',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                            ),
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
    );
  }
}

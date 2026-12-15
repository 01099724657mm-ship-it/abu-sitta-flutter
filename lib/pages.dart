import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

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
    {
      'label': 'الدواجن',
      'category': 'فراخ كاملة',
      'image': 'assets/design/chip_poultry.png'
    },
    {
      'label': 'أجزاء الدجاج',
      'category': 'قطع الدواجن',
      'image': 'assets/products/chicken_whole.jpeg'
    },
    {'label': 'لحوم', 'category': 'لحوم', 'image': 'assets/products/steak.jpg'},
    {
      'label': 'المصنعات',
      'category': 'مشويات ومصنعات',
      'image': 'assets/products/nuggets.jpg'
    },
  ];

  static const List<Map<String, String>> _tiles = [
    {
      'title': 'أجزاء كاملة',
      'category': 'فراخ كاملة',
      'image': 'assets/products/chicken_whole.jpeg'
    },
    {
      'title': 'المصنعات',
      'category': 'مشويات ومصنعات',
      'image': 'assets/products/nuggets.jpg'
    },
    {'title': 'لحوم', 'category': 'لحوم', 'image': 'assets/products/beef.jpg'},
    {
      'title': 'سجق ومرتديلا',
      'category': 'كفتة وسجق',
      'image': 'assets/products/sausage.jpg'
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
              _PremHero(
                onShop: () => widget.goMenu('الكل'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PremSearch(
                      onTap: () => widget.goMenu('الكل'),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 70,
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
                    const SizedBox(height: 10),
                    _PremBreastBanner(
                      onTap: () => widget.onOpenCategory('قطع الدواجن'),
                    ),
                    const SizedBox(height: 14),
                    _PremSectionRow(
                      title: 'تسوق حسب القسم',
                    ),
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 12),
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
/* Premium home widgets (royal red / black / gold mockup)              */
/* ------------------------------------------------------------------ */

class _PremBackdrop extends StatelessWidget {
  const _PremBackdrop();

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette.of(context);
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: pal.pageBg),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(1.05, -1.05),
                  radius: 1.15,
                  colors: pal.dark
                      ? const [Color(0xCC8E0508), Color(0x00000000)]
                      : const [Color(0x2E8E0508), Color(0x00000000)],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(1.1, 1.15),
                  radius: .9,
                  colors: pal.dark
                      ? const [Color(0x99B8080E), Color(0x00000000)]
                      : const [Color(0x22B8080E), Color(0x00000000)],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-1.15, .1),
                  radius: .85,
                  colors: pal.dark
                      ? const [Color(0x55B8080E), Color(0x00000000)]
                      : const [Color(0x1AB8080E), Color(0x00000000)],
                ),
              ),
            ),
          ],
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
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(2.2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFF3B3B), Color(0xFF8E0508)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x99E01A1F),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(1.6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFFFD97A),
                        width: 1.4,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/design/brand_rooster.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'أبو سته',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          height: 1.05,
                          fontWeight: FontWeight.w900,
                          shadows: [
                            Shadow(
                              color: Color(0xCC000000),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFF2A31), Color(0xFFB0050A)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0x66FFD9A0),
                            width: .8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: brandRed.withValues(alpha: .55),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.location_on_rounded,
                                  color: Colors.white, size: 14),
                              SizedBox(width: 3),
                              Text(
                                'أسيوط - الميدوب',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                _PremIcon(
                  icon: theme == ThemeMode.light
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  onTap: () {
                    final next = theme == ThemeMode.light
                        ? ThemeMode.dark
                        : theme == ThemeMode.dark
                            ? ThemeMode.system
                            : ThemeMode.light;
                    onThemeChanged(next);
                  },
                ),
                const SizedBox(width: 7),
                _PremIcon(
                  icon: Icons.notifications_none_rounded,
                  badge: unread,
                  onTap: onNotifications,
                ),
                const SizedBox(width: 7),
                _PremIcon(
                  icon: Icons.shopping_cart_rounded,
                  badge: cartCount,
                  onTap: onCart,
                ),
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
          colors: [Color(0xFF0A0303), Color(0xFF1A0506)],
        ).createShader(rect),
    );

    // red halo behind the seal
    final glow =
        Rect.fromCircle(center: Offset(w * .88, h * .30), radius: w * .62);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xCCD40C13), Color(0x00D40C13)],
        ).createShader(glow),
    );

    // silk red ribbon sweeping from the lower-left to the upper-right
    final band = Path()
      ..moveTo(0, h * .46)
      ..cubicTo(w * .18, h * .60, w * .42, h * .12, w * .80, h * .02)
      ..lineTo(w, h * .02)
      ..lineTo(w, h * .46)
      ..cubicTo(w * .62, h * .54, w * .40, h * .94, 0, h * .98)
      ..close();
    canvas.drawPath(
      band,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0x00FF2A31),
            Color(0xF2FF2A31),
            Color(0xFFB8080E),
          ],
        ).createShader(rect),
    );

    // glossy edge along the ribbon
    final edge = Path()
      ..moveTo(0, h * .46)
      ..cubicTo(w * .18, h * .60, w * .42, h * .12, w * .80, h * .02)
      ..lineTo(w, h * .02);
    canvas.drawPath(
      edge,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00FFFFFF), Color(0x99FFD3D3)],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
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
      offset: const Offset(-3, 3),
      label: Text(
        '$badge',
        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900),
      ),
      child: Material(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF170A0A)
            : creamCard,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 39,
            height: 39,
            child: Icon(
              icon,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : brandRed,
              size: 22,
            ),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onShop,
        child: SizedBox(
          width: double.infinity,
          height: 152,
          child: Image.asset(
            'assets/design/home_hero_v2.png',
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFFD10A11), Color(0xFF6E0204)],
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                'عروض الدواجن والمصنعات',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PremSearch extends StatelessWidget {
  final VoidCallback onTap;

  const _PremSearch({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette.of(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          height: 48,
          padding: const EdgeInsets.only(right: 20, left: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [pal.panelBg, pal.panelBgDeep],
            ),
            border: Border.all(color: const Color(0xFFE01A1F), width: 1.8),
            boxShadow: [
              BoxShadow(
                color: pal.redGlow,
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'ابحث عن منتج أو صنف...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: pal.dark ? Colors.grey.shade300 : mutedInk,
                  ),
                ),
              ),
              Icon(Icons.search_rounded,
                  color: pal.dark ? Colors.white : brandRed, size: 27),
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
    final image = chip['image']!;
    final label = chip['label']!;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFF2A31), Color(0xFF9E0509)],
                  )
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1C0D0D), Color(0xFF070303)],
                  ),
            border: Border.all(
              color:
                  selected ? const Color(0xFFFF5A5F) : const Color(0xFFE01A1F),
              width: 1.6,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55E01A1F),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (!selected)
                Image.asset(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                )
              else
                Image.asset(
                  image,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              if (!selected) ...[
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x33000000), Color(0xCC000000)],
                      stops: [.3, 1],
                    ),
                  ),
                ),
              ],
              Positioned(
                left: 2,
                right: 2,
                bottom: 5,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: selected ? 13 : 12.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: const [
                        Shadow(color: Color(0xCC000000), blurRadius: 6),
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
}

class _PremBreastBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _PremBreastBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 118,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF180504), Color(0xFF7A1206)],
            ),
            border: Border.all(color: const Color(0xFFE01A1F), width: 1.8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x77E01A1F),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 158,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/products/chicken_breast.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [Color(0xCC7A1206), Color(0x1A7A1206)],
                          stops: [0, .55],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 136,
                top: 0,
                bottom: 0,
                width: 40,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        const Color(0x007A1206),
                        const Color(0xFF7A1206).withValues(alpha: .95),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                top: 8,
                child: Transform.rotate(
                  angle: -.13,
                  child: CustomPaint(
                    painter: _DiscountTagPainter(),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'خصم',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              height: 1.05,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            '20%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              height: 1.05,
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
                left: 84,
                top: 0,
                bottom: 0,
                right: 154,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'صدور فراخ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        height: 1.1,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(color: Color(0x99000000), blurRadius: 8),
                        ],
                      ),
                    ),
                    const Text(
                      'طازجة',
                      style: TextStyle(
                        color: Color(0xFFFFD24D),
                        fontSize: 18,
                        height: 1.1,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(color: Color(0x99000000), blurRadius: 8),
                        ],
                      ),
                    ),
                    const SizedBox(height: 3),
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'جودة عالية .. سعر مناسب',
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onTap,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 5),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFF2A31), Color(0xFF9E0509)],
                            ),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: const Color(0x55FFD9A0),
                              width: .8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: brandRed.withValues(alpha: .6),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shopping_cart_rounded,
                                    color: Colors.white, size: 14),
                                SizedBox(width: 6),
                                Text(
                                  'اطلب الآن',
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

class _DiscountTagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(9));
    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFF2A31), Color(0xFF9E0509)],
      ).createShader(rect);
    canvas.drawRRect(rrect, fill);

    final dash = Paint()
      ..color = Colors.white.withValues(alpha: .9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final border = Path()
      ..addRRect(RRect.fromRectAndRadius(
        const Offset(3, 3) & Size(size.width - 6, size.height - 6),
        const Radius.circular(7),
      ));
    for (final metric in border.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        canvas.drawPath(metric.extractPath(dist, dist + 4), dash);
        dist += 8;
      }
    }

    // punch hole of the hanging tag
    final hole = Offset(size.width - 10, 10);
    canvas.drawCircle(hole, 3.6, Paint()..color = const Color(0xFF3A0305));
    canvas.drawCircle(
      hole,
      3.6,
      Paint()
        ..color = const Color(0xFFFFD9A0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PremSectionRow extends StatelessWidget {
  final String title;

  const _PremSectionRow({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x00E01A1F), Color(0xFFE01A1F)],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          maxLines: 1,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: AppPalette.of(context).text,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE01A1F), Color(0x00E01A1F)],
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
          height: 92,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE01A1F), width: 1.6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55E01A1F),
                blurRadius: 12,
                spreadRadius: 1,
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
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xB8030103),
                      Color(0x33030103),
                      Color(0xCC030103),
                    ],
                    stops: [0, .45, 1],
                  ),
                ),
              ),
              Positioned(
                right: 10,
                top: 7,
                left: 36,
                child: Text(
                  tile['title']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                        color: Color(0xE6000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 8,
                bottom: 8,
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFF2A31), Color(0xFF9E0509)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x77B8080E),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.chevron_left_rounded,
                      color: Colors.white, size: 21),
                ),
              ),
            ],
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
          height: 96,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFD60D13), Color(0xFF7C0407)],
            ),
            border: Border.all(color: const Color(0xFFE01A1F), width: 1.8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x77E01A1F),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 152,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/products/sausage.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [Color(0xCC7C0407), Color(0x227C0407)],
                          stops: [0, .6],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 128,
                top: 0,
                bottom: 0,
                width: 40,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        const Color(0x007C0407),
                        const Color(0xFF7C0407).withValues(alpha: .95),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 10, right: 138),
                child: Row(
                  children: [
                    const Icon(Icons.campaign_rounded,
                        color: Colors.white, size: 42),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: const [
                          Text(
                            'منتجات دجاج',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              height: 1.2,
                              fontWeight: FontWeight.w900,
                              shadows: [
                                Shadow(color: Color(0x99000000), blurRadius: 8),
                              ],
                            ),
                          ),
                          Text(
                            'بمذاق مميز',
                            maxLines: 1,
                            style: TextStyle(
                              color: Color(0xFFFFD24D),
                              fontSize: 16,
                              height: 1.25,
                              fontWeight: FontWeight.w900,
                              shadows: [
                                Shadow(color: Color(0x99000000), blurRadius: 8),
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
                : const [Color(0xFFFFFCF7), Color(0xFFF6EADB)],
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
              : p.category == _category ||
                  p.category.startsWith(_category) ||
                  _category.startsWith(p.category));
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
  final VoidCallback onOpenHome;
  final List<OrderRecord> orders;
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
    required this.onOpenHome,
    required this.orders,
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
  bool _loadedOnce = false;
  _OrdersFilter _filter = _OrdersFilter.all;
  Timer? _statusTimer;
  final Set<String> _cancelling = {};
  final Set<String> _rating = {};

  @override
  void initState() {
    super.initState();
    unawaited(_fetchServerOrders());
    // Live status: when the admin accepts or advances an order, the page
    // picks it up on its own without the customer reopening it.
    _statusTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => unawaited(_fetchServerOrders(silent: true)),
    );
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchServerOrders({bool silent = false}) async {
    try {
      final rows = await BasitBackend.myOrders();
      if (!mounted) return;
      final next = rows
          .where((row) => (row['id'] ?? '').toString().isNotEmpty)
          .map(OrderRecord.fromServerRow)
          .toList(growable: false);
      String? changeNote;
      if (silent && _loadedOnce) {
        final oldStatus = {
          for (final o in _serverOrders) o.id: o.serverStatus,
        };
        for (final o in next) {
          final before = oldStatus[o.id];
          if (before != null && before != o.serverStatus) {
            changeNote = 'تم تحديث حالة طلبك (${o.id}): ${o.statusLabel}';
            break;
          }
        }
      }
      setState(() {
        _serverOrders = next;
        _fetching = false;
        _loadedOnce = true;
      });
      if (changeNote != null && mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(changeNote),
              duration: const Duration(seconds: 3),
            ),
          );
      }
    } catch (_) {
      if (mounted && !_fetching) return;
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

  /// The store lets a customer cancel only before the order is accepted
  /// (status 'received') — matches the set_order_status policy.
  bool _canCancel(OrderRecord o) =>
      o.serverStatus.toLowerCase() == 'received' && !_cancelling.contains(o.id);

  Future<void> _confirmCancelOrder(BuildContext context, OrderRecord o) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إلغاء الطلب؟'),
          content: Text(
              'هيتم إلغاء الطلب ${o.id} وتفريغ الكميات اللي اتحجزت له. الرصيد لو اتحاسب هيرجع حسب طريقة الدفع.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('رجوع'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: brandRed),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('إلغاء الطلب'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _cancelling.add(o.id));
    try {
      await BasitBackend.cancelMyOrder(o.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إلغاء الطلب (${o.id})')),
      );
      await _fetchServerOrders(silent: true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'مش قادرين نلغي الطلب دلوقتي — يمكن المتجر قبله بالفعل. جرب تاني.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _cancelling.remove(o.id));
    }
  }

  /// Sends the customer's driver rating (1..5) and updates the local copy.
  Future<void> _rateDriver(BuildContext context, OrderRecord o, int rating) async {
    setState(() => _rating.add(o.id));
    try {
      await BasitBackend.rateDriver(o.id, rating);
      if (!mounted) return;
      setState(() {
        _serverOrders = [
          for (final s in _serverOrders)
            if (s.id == o.id) s.copyWith(driverRating: rating) else s
        ];
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text('شكراً لتقييمك للمندوب!'),
          duration: Duration(seconds: 2),
        ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text('تعذر إرسال التقييم — تأكد من الإنترنت وجرب تاني'),
          duration: Duration(seconds: 3),
        ));
    } finally {
      if (mounted) setState(() => _rating.remove(o.id));
    }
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

  void _openDriverChat(BuildContext context, OrderRecord o) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => OrderDriverChatPage(orderId: o.id),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final orders = _mergedOrders;
    final List<OrderRecord> filtered;
    switch (_filter) {
      case _OrdersFilter.all:
        filtered = orders;
      case _OrdersFilter.inProgress:
        filtered = orders.where((o) => o.step < 3).toList();
      case _OrdersFilter.delivered:
        filtered = orders.where((o) => o.step >= 3).toList();
    }

    final pal = AppPalette.of(context);
    return Container(
      color: pal.pageBg,
      child: Stack(
        children: [
          if (filtered.isNotEmpty)
            const Positioned.fill(
              child: CustomPaint(painter: _OrdersWavesPainter()),
            ),
          RefreshIndicator(
            onRefresh: _fetchServerOrders,
            color: pal.dark ? Colors.white : brandRed,
            backgroundColor: pal.dark ? const Color(0xFF1D1D1D) : creamCard,
            child: ListView(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top,
                bottom: 150,
              ),
              children: [
                _OrdersHeroHeader(
                  onBack: widget.onOpenHome,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'الطلبات',
                        style: TextStyle(
                          color: pal.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.shopping_basket_rounded,
                        color: pal.text,
                        size: 24,
                      ),
                    ],
                  ),
                ),
                _OrdersSegmentBar(
                  selected: _filter,
                  onChanged: (value) => setState(() => _filter = value),
                ),
                if (_fetching)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      'جاري تحديث حالة الطلبات...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: pal.textMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (filtered.isEmpty)
                  _OrdersEmpty(onBrowse: widget.onBrowse)
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
                    child: Row(
                      children: [
                        Text(
                          '${filtered.length} طلب',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'تفريغ السجل',
                          onPressed: () => _confirmClear(context),
                          icon: Icon(
                            Icons.delete_outline,
                            color: pal.textMuted,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    child: Column(
                      children: [
                        for (final o in filtered)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _orderCard(context, o),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderCard(BuildContext context, OrderRecord o) {
    final delivered = o.step >= 3;
    final pal = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: pal.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: pal.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .35),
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
                  color: pal.text,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: delivered
                      ? successGreen.withValues(alpha: .18)
                      : brandGold.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  o.statusLabel,
                  style: TextStyle(
                    fontSize: 10,
                    color: delivered ? successGreen : brandGold,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${o.total} ج.م',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: pal.dark ? const Color(0xFFFF6B6B) : brandRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${o.date} · ميعاد المندوب: ${o.deliverySlot}',
            style: TextStyle(
                fontSize: 11, color: pal.textMuted),
          ),
          if (o.address.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              'العنوان: ${o.address}',
              style: TextStyle(
                  fontSize: 11, color: pal.textMuted),
            ),
          ],
          const SizedBox(height: 10),
          _OrderProgressBar(step: o.step),
          if (o.step == 2 && o.hasDriverLocation) ...[
            const SizedBox(height: 10),
            _DriverTrackingRow(order: o),
          ],
          const SizedBox(height: 10),
          Text(
            o.items.map((i) => '${i.name} × ${i.qty}').join(' · '),
            style: TextStyle(fontSize: 12, color: pal.textSoft),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (o.step == 3 && o.driverId.isNotEmpty) ...[
            const SizedBox(height: 10),
            _DriverRatingStars(
              order: o,
              busy: _rating.contains(o.id),
              onRate: (r) => _rateDriver(context, o, r),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (o.step < 3 && !_canCancel(o))
                Text(
                  'الحالة تُحدّث من المتجر',
                  style: TextStyle(
                    fontSize: 11,
                    color: pal.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (_canCancel(o))
                TextButton.icon(
                  onPressed: () => _confirmCancelOrder(context, o),
                  style: TextButton.styleFrom(
                    foregroundColor:
                        pal.dark ? const Color(0xFFFF6B6B) : brandRed,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  icon: const Icon(Icons.cancel_outlined, size: 15),
                  label: const Text('إلغاء الطلب',
                      style: TextStyle(fontSize: 11)),
                ),
              const Spacer(),
              if (o.step == 2 || o.step == 3)
                OutlinedButton.icon(
                  onPressed: () => _openDriverChat(context, o),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: pal.text,
                    side: BorderSide(color: brandGold),
                  ),
                  icon: const Icon(Icons.moped_outlined, size: 15),
                  label: const Text('شات المندوب',
                      style: TextStyle(fontSize: 11)),
                ),
              if (o.step == 2 || o.step == 3) const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => widget.onReorder(o),
                style: FilledButton.styleFrom(backgroundColor: brandRed),
                icon: const Icon(Icons.replay, size: 15),
                label: const Text('إعادة الطلب',
                    style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _OrdersFilter { all, inProgress, delivered }

class _OrdersHeroHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _OrdersHeroHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final h = w * 260 / 841;
      return SizedBox(
        width: w,
        height: h,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/design/orders_header_v2.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
            // The arrow is part of the artwork; put a working tap target on it.
            Positioned(
              left: w * .018,
              top: h * .12,
              width: w * .135,
              height: w * .135,
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBack,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _OrdersSegmentBar extends StatelessWidget {
  final _OrdersFilter selected;
  final ValueChanged<_OrdersFilter> onChanged;

  const _OrdersSegmentBar({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: pal.panelBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: pal.cardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: pal.dark ? .4 : .08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            _segment(context, _OrdersFilter.all, Icons.assignment_outlined,
                'طلبات'),
            _segment(context, _OrdersFilter.inProgress, Icons.history_rounded,
                'قيد التنفيذ'),
            _segment(context, _OrdersFilter.delivered,
                Icons.check_circle_outline, 'تم التوصيل'),
          ],
        ),
      ),
    );
  }

  Widget _segment(
      BuildContext context, _OrdersFilter value, IconData icon, String label) {
    final active = selected == value;
    final pal = AppPalette.of(context);
    return Expanded(
      child: Material(
        color: active ? brandRed : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onChanged(value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: active ? Colors.white : pal.textMuted,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color:
                          active ? Colors.white : pal.textMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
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

class _OrdersEmpty extends StatelessWidget {
  final VoidCallback onBrowse;

  const _OrdersEmpty({required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    // The artwork (cart, texts, button, wave) is taken from the design itself;
    // only the button gets a live tap target on top of its exact position.
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final h = w * 1023 / 841;
      return SizedBox(
        width: w,
        height: h,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/design/orders_empty_full.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) => Column(
                children: [
                  const SizedBox(
                    height: 230,
                    child: Icon(Icons.shopping_cart_rounded,
                        size: 110, color: Colors.white24),
                  ),
                  Text('لا توجد طلبات بعد',
                      style: TextStyle(
                          color: AppPalette.of(context).text,
                          fontSize: 22,
                          fontWeight: FontWeight.w900)),
                  FilledButton(
                    onPressed: onBrowse,
                    style: FilledButton.styleFrom(backgroundColor: brandRed),
                    child: const Text('تسوق الآن'),
                  ),
                ],
              ),
            ),
            Positioned(
              left: w * .1427,
              top: h * .7468,
              width: w * .7015,
              height: h * .1173,
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: onBrowse),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _OrdersWavesPainter extends CustomPainter {
  const _OrdersWavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    const redLight = Color(0xFFE4131B);
    const redDark = Color(0xFF6E0206);

    // Bottom sweeping wave.
    final bottom = Path()
      ..moveTo(0, h * .93)
      ..cubicTo(w * .3, h * .87, w * .55, h * .99, w, h * .9)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      bottom,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [redDark, redLight],
        ).createShader(Rect.fromLTWH(0, h * .85, w, h * .15)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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

/// Driver identity + 5-star rating row on delivered order cards. Shows the
/// driver's avatar, name, lifetime rating stars and delivered-orders count;
/// the trailing stars rate this order (still editable after rating).
class _DriverRatingStars extends StatelessWidget {
  final OrderRecord order;
  final bool busy;
  final void Function(int rating) onRate;

  const _DriverRatingStars({
    required this.order,
    required this.busy,
    required this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette.of(context);
    final saved = order.driverRating ?? 0;
    return Row(
      children: [
        ClipOval(
          child: SizedBox(
            width: 38,
            height: 38,
            child: order.driverAvatar.isNotEmpty
                ? Image.network(
                    order.driverAvatar,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _DriverAvatarFallback(),
                  )
                : const _DriverAvatarFallback(),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.driverName.isNotEmpty
                    ? order.driverName
                    : 'مندوب التوصيل',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: pal.text,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                children: [
                  const Icon(Icons.star, size: 13, color: Colors.amber),
                  const SizedBox(width: 2),
                  Text(
                    order.driverAvg == null
                        ? 'بدون تقييمات بعد'
                        : '${order.driverAvg!.toStringAsFixed(1)} · ${order.driverCount} توصيلة',
                    style: TextStyle(
                      fontSize: 11,
                      color: pal.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (busy)
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          for (var i = 1; i <= 5; i++)
            GestureDetector(
              onTap: () => onRate(i),
              child: Icon(
                i <= saved ? Icons.star : Icons.star_border_outlined,
                size: 22,
                color: brandGold,
              ),
            ),
      ],
    );
  }
}

class _DriverAvatarFallback extends StatelessWidget {
  const _DriverAvatarFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: brandGold.withValues(alpha: .25),
      child: const Icon(Icons.moped, size: 20, color: Colors.black54),
    );
  }
}

/// Live "driver on the way" banner inside an order card: shows that the
/// driver's position is being shared and opens Google Maps with the route
/// from the driver's last known position to the customer's address.
class _DriverTrackingRow extends StatelessWidget {
  final OrderRecord order;
  const _DriverTrackingRow({required this.order});

  String get _lastUpdateLabel {
    final at = DateTime.tryParse(order.driverLocAt)?.toLocal();
    if (at == null) return '';
    final minutes = DateTime.now().difference(at).inMinutes;
    if (minutes < 1) return 'الآن';
    if (minutes < 60) return 'قبل $minutes دقيقة';
    return 'قبل ${minutes ~/ 60} ساعة';
  }

  Future<void> _openMap() async {
    final dest = order.address.trim();
    final origin = '${order.driverLat},${order.driverLng}';
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&origin=$origin'
      '${dest.isEmpty ? '' : '&destination=${Uri.encodeComponent(dest)}'}'
      '&travelmode=driving',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette.of(context);
    final fresh = _lastUpdateLabel;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: brandGold.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: brandGold.withValues(alpha: .45)),
      ),
      child: Row(
        children: [
          const Icon(Icons.moped_rounded, size: 20, color: Colors.black87),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المندوب في الطريق إليك',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: pal.text,
                  ),
                ),
                if (fresh.isNotEmpty)
                  Text(
                    'آخر تحديث لموقع المندوب: $fresh',
                    style: TextStyle(fontSize: 10, color: pal.textMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          FilledButton.icon(
            onPressed: _openMap,
            style: FilledButton.styleFrom(
              backgroundColor: brandGold,
              foregroundColor: Colors.black,
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(0, 32),
            ),
            icon: const Icon(Icons.map_outlined, size: 15),
            label: const Text('تتبع المندوب',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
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
  final int favoritesCount;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenOffers;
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
    required this.favoritesCount,
    required this.onOpenOrders,
    required this.onOpenOffers,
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
    final guest = widget.authMethod == 'guest';
    final displayName = widget.customerName.isNotEmpty
        ? widget.customerName
        : (widget.customerPhone.isNotEmpty
            ? widget.customerPhone
            : (widget.customerEmail.isNotEmpty
                ? widget.customerEmail
                : 'عميل أبو سته'));
    final phone = widget.customerPhone;
    final digits = widget.catalog.phone.replaceAll(RegExp(r'[^0-9]'), '');

    Future<void> confirmSignOut() async {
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

    return Stack(
      children: [
        const Positioned.fill(child: _AccountBackdrop()),
        ListView(
          padding: const EdgeInsets.only(bottom: 148),
          children: [
            _AccountHeader(
              unread: widget.unreadAnnouncements,
              onBell: widget.onOpenNotifications,
              onGear: _showAccountSettingsSheet,
              photoPath: widget.customerPhotoPath,
              onEdit: guest ? widget.onOpenAuth : _changeProfilePhoto,
              onTap: guest ? widget.onOpenAuth : _showAccountDetails,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    displayName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppPalette.of(context).text,
                      fontSize: 24,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.phone_rounded,
                            color: AppPalette.of(context).textMuted, size: 17),
                        const SizedBox(width: 6),
                        Text(
                          phone,
                          style: TextStyle(
                            color: AppPalette.of(context).textMuted,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: .6,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Center(
                    child: _AccountEditButton(
                      label: guest ? 'تسجيل الدخول' : 'تعديل البيانات',
                      onTap: guest ? widget.onOpenAuth : _showAccountDetails,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _AccountStatCard(
                          icon: Icons.favorite_rounded,
                          label: 'المفضلة',
                          value: '${widget.favoritesCount}',
                          onTap: widget.onOpenFavorites,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _AccountStatCard(
                          icon: Icons.confirmation_number_rounded,
                          label: 'الكوبونات',
                          value: '${widget.catalog.coupons.length}',
                          onTap: _showCouponsSheet,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _AccountStatCard(
                          icon: Icons.shopping_cart_rounded,
                          label: 'طلباتي',
                          value: '${widget.orders.length}',
                          onTap: widget.onOpenOrders,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _AccountOffersBanner(onTap: widget.onOpenOffers),
                  const SizedBox(height: 14),
                  _AccountMenuRow(
                    icon: Icons.person_rounded,
                    title: 'بياناتي الشخصية',
                    onTap: guest ? widget.onOpenAuth : _showAccountDetails,
                  ),
                  _AccountMenuRow(
                    icon: Icons.favorite_rounded,
                    title: 'قائمة المفضلة',
                    onTap: widget.onOpenFavorites,
                  ),
                  _AccountMenuRow(
                    icon: Icons.notifications_rounded,
                    title: 'الإشعارات',
                    badge: widget.unreadAnnouncements,
                    onTap: widget.onOpenNotifications,
                  ),
                  _AccountMenuRow(
                    icon: Icons.location_on_rounded,
                    title: 'عناويني',
                    onTap: widget.onEditDelivery,
                  ),
                  _AccountMenuRow(
                    icon: Icons.headset_mic_rounded,
                    title: 'مساعدة ودعم',
                    onTap: () => _showContact(digits),
                  ),
                  _AccountMenuRow(
                    icon: Icons.settings_rounded,
                    title: 'الإعدادات',
                    onTap: _showAccountSettingsSheet,
                  ),
                  const SizedBox(height: 12),
                  if (!guest)
                    _AccountSignOutButton(
                      onTap: () => confirmSignOut(),
                    )
                  else
                    _AccountSignOutButton(
                      label: 'تسجيل الدخول',
                      icon: Icons.login_rounded,
                      onTap: widget.onOpenAuth,
                    ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showAccountSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppPalette.of(context).panelBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                'الإعدادات',
                style: TextStyle(
                  color: AppPalette.of(context).text,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            _AccountSheetTile(
              icon: Icons.palette_rounded,
              title: 'المظهر',
              detail: themeLabel(widget.theme),
              onTap: () {
                Navigator.pop(sheetContext);
                _showThemePicker();
              },
            ),
            _AccountSheetTile(
              icon: Icons.sync_rounded,
              title: 'تحديث الأسعار والمنتجات',
              detail: widget.syncing
                  ? 'جاري التحديث...'
                  : (widget.lastSynced.isEmpty ? null : widget.lastSynced),
              onTap: widget.syncing
                  ? null
                  : () {
                      Navigator.pop(sheetContext);
                      widget.onSyncCatalog();
                    },
            ),
            _AccountSheetTile(
              icon: Icons.work_rounded,
              title: 'اعمل معنا',
              onTap: () {
                Navigator.pop(sheetContext);
                _showWorkWithUs(context);
              },
            ),
            _AccountSheetTile(
              icon: Icons.info_rounded,
              title: 'عن التطبيق',
              onTap: () {
                Navigator.pop(sheetContext);
                _showInfo(
                  widget.catalog.appName,
                  '${widget.catalog.tagline}\n\nتطبيق طلبات الفراخ والدواجن والمصنعات.',
                );
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showCouponsSheet() {
    final coupons = widget.catalog.coupons;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppPalette.of(context).panelBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'كوبوناتك',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppPalette.of(context).text,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              if (coupons.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 26),
                  child: Text(
                    'لا توجد كوبونات متاحة حاليًا.\nتابع صفحة العروض باستمرار.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppPalette.of(context).textMuted,
                      fontSize: 12.5,
                      height: 1.7,
                    ),
                  ),
                )
              else
                for (final c in coupons)
                  _CouponCard(
                    code: c.code,
                    label: c.label,
                    copied: _copied == c.code,
                    onCopy: () => _copyCoupon(c.code),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWorkWithUs(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (sheetContext) => _WorkWithUsPage(
          catalog: widget.catalog,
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

class _AccountBackdrop extends StatelessWidget {
  const _AccountBackdrop();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF0A0303), Color(0xFF050202)]
              : const [Color(0xFFFBF4E9), Color(0xFFF6EADB)],
        ),
      ),
      child: CustomPaint(painter: _AccountGlowPainter(dark: dark)),
    );
  }
}

class _AccountGlowPainter extends CustomPainter {
  final bool dark;
  const _AccountGlowPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    final topGlow =
        Rect.fromCircle(center: Offset(w * .90, h * .04), radius: w * .55);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: dark
              ? const [Color(0x66D40C13), Color(0x00D40C13)]
              : const [Color(0x22D40C13), Color(0x00D40C13)],
        ).createShader(topGlow),
    );

    final bottomGlow =
        Rect.fromCircle(center: Offset(-w * .1, h * .92), radius: w * .7);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: dark
              ? const [Color(0x33B8080E), Color(0x00B8080E)]
              : const [Color(0x11B8080E), Color(0x00B8080E)],
        ).createShader(bottomGlow),
    );
  }

  @override
  bool shouldRepaint(covariant _AccountGlowPainter oldDelegate) =>
      oldDelegate.dark != dark;
}

class _AccountHeader extends StatelessWidget {
  final int unread;
  final VoidCallback onBell;
  final VoidCallback onGear;
  final String photoPath;
  final VoidCallback onEdit;
  final VoidCallback onTap;

  const _AccountHeader({
    required this.unread,
    required this.onBell,
    required this.onGear,
    required this.photoPath,
    required this.onEdit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return SizedBox(
      height: top + 206,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 0,
            width: 236,
            height: top + 164,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/products/beef.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: Color(0xFF1A0909)),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF0A0303)
                            : const Color(0xFFFBF4E9),
                        Theme.of(context).brightness == Brightness.dark
                            ? const Color(0x000A0303)
                            : const Color(0x00FBF4E9),
                      ],
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Theme.of(context).brightness == Brightness.dark
                            ? const Color(0x000A0303)
                            : const Color(0x00FBF4E9),
                        Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF0A0303)
                            : const Color(0xFFFBF4E9),
                      ],
                      stops: [.45, 1],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _AccountRibbonPainter()),
            ),
          ),
          Positioned(
            top: top + 8,
            left: 12,
            child: _AccountIconButton(
              icon: Icons.notifications_none_rounded,
              badge: unread,
              onTap: onBell,
            ),
          ),
          Positioned(
            top: top + 8,
            right: 12,
            child: _AccountIconButton(
              icon: Icons.settings_rounded,
              onTap: onGear,
            ),
          ),
          Positioned(
            top: top + 54,
            right: 12,
            width: 158,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/design/brand_rooster.png',
                  width: 54,
                  height: 54,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 2),
                const Text(
                  'أبو سته',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(color: Color(0xCC000000), blurRadius: 10),
                      Shadow(color: Color(0xFFB8080E), blurRadius: 3),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 92,
                  height: 2.4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0x00FF2A31),
                        Color(0xFFFF2A31),
                        Color(0x00FF2A31)
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'جودة .. ثقة .. سعر مناسب',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFEADFD6),
                    fontSize: 10,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(
              child: _AccountAvatar(
                photoPath: photoPath,
                onEdit: onEdit,
                onTap: onTap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountRibbonPainter extends CustomPainter {
  const _AccountRibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    final band = Path()
      ..moveTo(w * .52, -h * .12)
      ..cubicTo(w * .82, h * .16, w * .24, h * .48, -w * .06, h * .58)
      ..lineTo(-w * .06, h * .78)
      ..cubicTo(w * .34, h * .66, w * .92, h * .34, w * 1.02, h * .06)
      ..close();
    canvas.drawPath(
      band,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF8E0508), Color(0xFFFF3A40), Color(0xFFC4070D)],
        ).createShader(rect),
    );

    final edge = Path()
      ..moveTo(w * .52, -h * .12)
      ..cubicTo(w * .82, h * .16, w * .24, h * .48, -w * .06, h * .58);
    canvas.drawPath(
      edge,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00FFFFFF), Color(0x88FFD3D3)],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    final bottomBand = Path()
      ..moveTo(w * .58, h * 1.02)
      ..cubicTo(w * .72, h * .86, w * .90, h * .80, w * 1.04, h * .78)
      ..lineTo(w * 1.04, h * 1.04)
      ..lineTo(w * .58, h * 1.04)
      ..close();
    canvas.drawPath(
      bottomBand,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF9E0509), Color(0xFFFF2A31)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AccountIconButton extends StatelessWidget {
  final IconData icon;
  final int badge;
  final VoidCallback onTap;

  const _AccountIconButton({
    required this.icon,
    this.badge = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xCC140A0A),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE01A1F), width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66E01A1F),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 21),
            ),
            if (badge > 0)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  width: 17,
                  height: 17,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF2A31),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$badge',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AccountAvatar extends StatelessWidget {
  final String photoPath;
  final VoidCallback onEdit;
  final VoidCallback onTap;

  const _AccountAvatar({
    required this.photoPath,
    required this.onEdit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 122,
      height: 122,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.all(3.5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFF5A5F),
                        Color(0xFFB8080E),
                        Color(0xFF5E0204)
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xCCE01A1F),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: Color(0x99000000),
                        blurRadius: 14,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppPalette.of(context).cardBg,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: photoPath.isEmpty
                          ? Image.asset(
                              'assets/design/brand_rooster.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                                size: 60,
                              ),
                            )
                          : Image.file(
                              File(photoPath),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Image.asset(
                                'assets/design/brand_rooster.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 2,
            bottom: 4,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onEdit,
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.edit_rounded,
                    color: Color(0xFF1A0D0D),
                    size: 17,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountEditButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _AccountEditButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFF2A31), Color(0xFF9E0509)],
            ),
            border: Border.all(color: const Color(0x55FFD9A0), width: .8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x99B8080E),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 7),
              const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _AccountStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 88,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: AppPalette.of(context).cardBg,
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0x66E01A1F)
                  : const Color(0x33E01A1F),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0x44E01A1F)
                    : const Color(0x14B8080E),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFFFF2A31), size: 26),
              const SizedBox(height: 5),
              Text(
                label,
                style: TextStyle(
                  color: AppPalette.of(context).textMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: TextStyle(
                  color: AppPalette.of(context).text,
                  fontSize: 17,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountOffersBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _AccountOffersBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 96,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF3A0204), Color(0xFFB8080E)],
            ),
            border: Border.all(color: const Color(0x88E01A1F), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55E01A1F),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 170,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/products/chicken_whole.jpeg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const ColoredBox(color: Color(0xFF2A0909)),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [Color(0xF2B8080E), Color(0x00B8080E)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 14,
                top: 0,
                bottom: 0,
                right: 150,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'عروض خاصة',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(color: Color(0xCC000000), blurRadius: 8),
                            ],
                          ),
                        ),
                        SizedBox(width: 5),
                        Icon(Icons.auto_awesome_rounded,
                            color: Color(0xFFFFB4B6), size: 15),
                      ],
                    ),
                    const SizedBox(height: 1),
                    const Text(
                      'لعملائنا الكرام',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(color: Color(0xCC000000), blurRadius: 8),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C0205),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0x55FFD9A0), width: .7),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'اكتشف العروض',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(width: 3),
                          Icon(Icons.chevron_left_rounded,
                              color: Colors.white, size: 15),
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

class _AccountMenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final int badge;
  final VoidCallback onTap;

  const _AccountMenuRow({
    required this.icon,
    required this.title,
    this.badge = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: AppPalette.of(context).cardBg,
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0x44E01A1F)
                    : const Color(0x2EE01A1F),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFF2A31), Color(0xFF9E0509)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x66E01A1F),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppPalette.of(context).text,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (badge > 0)
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE01A1F),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                const SizedBox(width: 2),
                Icon(Icons.chevron_left_rounded,
                    color: AppPalette.of(context).textMuted, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountSignOutButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _AccountSignOutButton({
    this.label = 'تسجيل الخروج',
    this.icon = Icons.logout_rounded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Container(
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFE01A1F), width: 1.6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33E01A1F),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFFF3A40),
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 8),
              Icon(icon, color: const Color(0xFFFF3A40), size: 19),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountSheetTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? detail;
  final VoidCallback? onTap;

  const _AccountSheetTile({
    required this.icon,
    required this.title,
    this.detail,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF2A31), Color(0xFF9E0509)],
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: AppPalette.of(context).text,
          fontSize: 14.5,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: detail == null
          ? null
          : Text(
              detail!,
              style: TextStyle(
                color: AppPalette.of(context).textMuted,
                fontSize: 11,
              ),
            ),
      trailing: Icon(Icons.chevron_left_rounded,
          color: AppPalette.of(context).textMuted, size: 22),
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
  const _WorkWithUsPage({required this.catalog});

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('تعذر الإرسال. تأكد من النت وحاول تاني.')),
      );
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
  final VoidCallback onBack;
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
    required this.onBack,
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

  static const List<({String label, String image})> _filters = [
    (label: 'كل العروض', image: ''),
    (label: 'الدواجن', image: 'assets/design/home_chicken.jpg'),
    (label: 'اللحوم', image: 'assets/products/steak.jpg'),
    (label: 'المصنعات', image: 'assets/products/nuggets.jpg'),
  ];

  bool _matches(Offer o) {
    switch (_filter) {
      case 1:
        return o.name.contains('دجاج') ||
            o.desc.contains('دجاج') ||
            o.name.contains('فراخ') ||
            o.desc.contains('فراخ');
      case 2:
        return o.name.contains('لحوم') ||
            o.desc.contains('لحوم') ||
            o.name.contains('لحم') ||
            o.desc.contains('لحم');
      case 3:
        return o.desc.contains('سجق') ||
            o.desc.contains('كفتة') ||
            o.desc.contains('بانيه') ||
            o.desc.contains('مصنعات') ||
            o.name.contains('مصنعات');
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final offers = widget.catalog.offers.where(_matches).toList();

    return Stack(
      children: [
        const _RoyalBackdrop(),
        RefreshIndicator(
          color: brandRed,
          onRefresh: widget.onRefresh,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 150),
            children: [
              _OffersHeader(onBack: widget.onBack),
              const _OffersHeadline(),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < _filters.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: _OffersFilterPill(
                              label: _filters[i].label,
                              image: _filters[i].image,
                              selected: _filter == i,
                              onTap: () => setState(() => _filter = i),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (offers.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          color: AppPalette.of(context).panelBg,
                          border: Border.all(color: const Color(0xFFE01A1F)),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.local_offer_outlined,
                                size: 44, color: brandGold),
                            const SizedBox(height: 12),
                            Text(
                              'لا توجد عروض في هذا القسم',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                                color: AppPalette.of(context).text,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'تصفح كل العروض أو المنيو، نضيف باقات جديدة باستمرار.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppPalette.of(context).textMuted,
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
                      )
                    else
                      ...offers.map(
                        (o) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _OffersDealCard(
                            offer: o,
                            percent: _offerPercent(o),
                            onAdd: () => widget.onAddOffer(o),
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

/* ------------------------------------------------------------------ */
/* Offers screen widgets (red / black / gold mockup)                   */
/* ------------------------------------------------------------------ */

class _OffersHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _OffersHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: CustomPaint(painter: _OffersHeaderPainter()),
        ),
        Positioned(
          left: -28,
          top: -4,
          width: 178,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [Color(0x00000000), Color(0xFF000000)],
              stops: [0, .24],
            ).createShader(rect),
            child: Image.asset(
              'assets/design/home_rooster.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [Color(0xCC0A0303), Color(0x000A0303)],
                stops: [.28, .78],
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: SizedBox(
            height: 138,
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Transform.translate(
                    offset: const Offset(6, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _OffersCrown(size: 30),
                        const SizedBox(height: 2),
                        const Text(
                          'أبو سته',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(
                                color: Color(0xCC000000),
                                blurRadius: 12,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        CustomPaint(
                          painter: _OffersRibbonPainter(),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 22, vertical: 6),
                            child: Text(
                              'أسيوط - الميدوب',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 14,
                  top: 8,
                  child: Material(
                    color: const Color(0xFF160909),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onBack,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFFE01A1F), width: 1.6),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66E01A1F),
                              blurRadius: 14,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_forward_ios_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  bottom: 2,
                  child: Transform.rotate(
                    angle: -.2,
                    child: _PercentDice(size: 30),
                  ),
                ),
                Positioned(
                  right: 26,
                  bottom: 26,
                  child: Transform.rotate(
                    angle: .18,
                    child: _PercentDice(size: 24),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PercentDice extends StatelessWidget {
  final double size;

  const _PercentDice({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .22),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF2A31), Color(0xFF8E0508)],
        ),
        border: Border.all(color: const Color(0x66FFD9A0), width: .8),
        boxShadow: const [
          BoxShadow(color: Color(0x77E01A1F), blurRadius: 10),
        ],
      ),
      child: Text(
        '%',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * .58,
          height: 1,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _OffersCrown extends StatelessWidget {
  final double size;

  const _OffersCrown({this.size = 30});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * .72),
      painter: _OffersCrownPainter(),
    );
  }
}

class _OffersCrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final path = Path()
      ..moveTo(w * .06, h * .90)
      ..lineTo(w * .01, h * .26)
      ..lineTo(w * .30, h * .54)
      ..lineTo(w * .50, h * .08)
      ..lineTo(w * .70, h * .54)
      ..lineTo(w * .99, h * .26)
      ..lineTo(w * .94, h * .90)
      ..close();
    canvas.drawShadow(path, const Color(0x99000000), 4, true);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE9A8), Color(0xFFD9A441), Color(0xFF8A5A15)],
        ).createShader(rect),
    );
    final base = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * .04, h * .86, w * .96, h * .98),
      Radius.circular(h * .05),
    );
    canvas.drawRRect(
      base,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFD36E), Color(0xFFB7812B)],
        ).createShader(base.outerRect),
    );
    final gem = Paint()..color = const Color(0xFFE01A1F);
    canvas.drawCircle(Offset(w * .50, h * .72), w * .055, gem);
    canvas.drawCircle(Offset(w * .24, h * .80), w * .035, gem);
    canvas.drawCircle(Offset(w * .76, h * .80), w * .035, gem);
    final shine = Paint()..color = const Color(0x66FFFFFF);
    canvas.drawCircle(Offset(w * .46, h * .66), w * .018, shine);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OffersHeaderPainter extends CustomPainter {
  const _OffersHeaderPainter();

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
          colors: [Color(0xFF0A0303), Color(0xFF1A0506)],
        ).createShader(rect),
    );

    final leftGlow =
        Rect.fromCircle(center: Offset(w * .12, h * .42), radius: w * .62);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x99D40C13), Color(0x00D40C13)],
        ).createShader(leftGlow),
    );

    final topGlow =
        Rect.fromCircle(center: Offset(w * .5, h * .02), radius: w * .45);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x66D40C13), Color(0x00D40C13)],
        ).createShader(topGlow),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OffersRibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * .05, 0)
      ..lineTo(w * .95, 0)
      ..lineTo(w, h * .5)
      ..lineTo(w * .95, h)
      ..lineTo(w * .05, h)
      ..lineTo(0, h * .5)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF2A31), Color(0xFFB0050A)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0x66FFD9A0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OffersQualitySign extends StatelessWidget {
  const _OffersQualitySign();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -.09,
      child: Container(
        width: 106,
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8A5526), Color(0xFF4A2A11)],
          ),
          border: Border.all(color: const Color(0xFFC08A4A), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'جودة عالية',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                height: 1.25,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              'وسعر مناسب',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                height: 1.25,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              '✓',
              style: TextStyle(
                color: Color(0xFFFF2A31),
                fontSize: 14,
                height: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OffersHeadline extends StatelessWidget {
  const _OffersHeadline();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 152,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _OffersBurstPainter()),
          ),
          Positioned(
            right: -4,
            top: 10,
            child: Transform.rotate(
              angle: -.16,
              child: Container(
                width: 74,
                height: 74,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x99FF2A31), Color(0x00FF2A31)],
                  ),
                ),
                child: const Icon(
                  Icons.campaign_rounded,
                  color: Colors.white,
                  size: 58,
                  shadows: [
                    Shadow(color: Color(0xCCB8080E), blurRadius: 14),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0.16, -0.26),
            child: _offersBigTitle(),
          ),
          Align(
            alignment: const Alignment(0.18, 0.62),
            child: Transform.rotate(
              angle: -.025,
              child: CustomPaint(
                painter: _OffersRibbonPainter(),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 26, vertical: 7),
                  child: Text(
                    'الأقوى والأوفر',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 4,
            top: 16,
            child: _OffersQualitySign(),
          ),
        ],
      ),
    );
  }

  Widget _offersBigTitle() {
    const style = TextStyle(
      fontSize: 50,
      height: 1,
      fontWeight: FontWeight.w900,
      letterSpacing: -1,
    );
    return Transform.rotate(
      angle: .015,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF3A40), Color(0xFFC4070D), Color(0xFF6B0203)],
          ),
          border: Border.all(color: const Color(0x66FFD9A0), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0xAAE01A1F),
              blurRadius: 26,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              'العروض',
              style: style.copyWith(
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 7
                  ..color = const Color(0xFF6B0203),
              ),
            ),
            Text(
              'العروض',
              style: style.copyWith(
                color: Colors.white,
                shadows: const [
                  Shadow(
                    color: Color(0x66000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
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

class _OffersBurstPainter extends CustomPainter {
  const _OffersBurstPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final glow = Rect.fromCircle(
        center: Offset(size.width * .52, size.height * .35),
        radius: size.width * .62);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x88B8080E), Color(0x00B8080E)],
        ).createShader(glow),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OffersFilterPill extends StatelessWidget {
  final String label;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  const _OffersFilterPill({
    required this.label,
    required this.image,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette.of(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFF2A31), Color(0xFF9E0509)],
                  )
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [pal.cardBg, pal.panelBgDeep],
                  ),
            border: Border.all(
              color:
                  selected ? const Color(0xFFFF5A5F) : const Color(0xFFE01A1F),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? const Color(0x55E01A1F)
                    : pal.redGlow.withValues(alpha: .2),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (image.isEmpty)
                Icon(Icons.star_rounded,
                    color: selected ? Colors.white : brandRed, size: 22)
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Image.asset(
                    image,
                    width: 28,
                    height: 28,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                        Icons.set_meal_rounded,
                        color: selected ? Colors.white : brandRed,
                        size: 21),
                  ),
                ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: selected ? Colors.white : pal.text,
                    fontSize: 12,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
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

class _OffersDealCard extends StatelessWidget {
  final Offer offer;
  final int percent;
  final VoidCallback onAdd;

  const _OffersDealCard({
    required this.offer,
    required this.percent,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette.of(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAdd,
        child: Container(
          height: 132,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: pal.dark
                ? const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFF0B0404), Color(0xFF200808)],
                  )
                : const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFFFFFCF7), Color(0xFFF6EADB)],
                  ),
            border: Border.all(color: const Color(0xFFE01A1F), width: 1.8),
            boxShadow: [
              BoxShadow(
                color: pal.redGlow.withValues(alpha: pal.dark ? 1 : .5),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 132,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          offer.image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const ColoredBox(color: Color(0xFF241616)),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerRight,
                              end: Alignment.centerLeft,
                              colors: pal.dark
                                  ? const [
                                      Color(0x000B0404),
                                      Color(0xF20B0404)
                                    ]
                                  : const [
                                      Color(0x00FFFCF7),
                                      Color(0xF2FFFCF7)
                                    ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                          right: 6, left: 66, top: 8, bottom: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            offer.name,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: pal.text,
                              fontSize: 15,
                              height: 1.12,
                              fontWeight: FontWeight.w900,
                              shadows: pal.dark
                                  ? const [
                                      Shadow(
                                          color: Color(0xCC000000),
                                          blurRadius: 8)
                                    ]
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 5),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _OfferPriceStrip(offer: offer),
                          ),
                          const SizedBox(height: 6),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: onAdd,
                              borderRadius: BorderRadius.circular(30),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFFFF2A31),
                                      Color(0xFF9E0509)
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                      color: const Color(0x55FFD9A0),
                                      width: .8),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x88B8080E),
                                      blurRadius: 10,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.shopping_cart_rounded,
                                          color: Colors.white, size: 14),
                                      SizedBox(width: 5),
                                      Text(
                                        'اطلب الآن',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      SizedBox(width: 2),
                                      Icon(Icons.chevron_left_rounded,
                                          color: Colors.white, size: 16),
                                    ],
                                  ),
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
              if (percent > 0)
                Positioned(
                  left: 1,
                  top: 6,
                  child: Transform.rotate(
                    angle: -.1,
                    child: CustomPaint(
                      painter: _OffersBrushPainter(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'خصم',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                height: 1.05,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '$percent%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                height: 1.05,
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
      ),
    );
  }
}

class _OfferPriceStrip extends StatelessWidget {
  final Offer offer;

  const _OfferPriceStrip({required this.offer});

  @override
  Widget build(BuildContext context) {
    final hasOld = offer.oldPrice > offer.price;
    return Transform.rotate(
      angle: -.02,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [Color(0xFFE01A1F), Color(0x00E01A1F)],
          ),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${offer.price}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 23,
                height: 1,
                fontWeight: FontWeight.w900,
                shadows: [
                  Shadow(color: Color(0xCC000000), blurRadius: 6),
                ],
              ),
            ),
            const SizedBox(width: 3),
            const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Text(
                'ج.م',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  height: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (hasOld) ...[
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${offer.oldPrice} ج.م',
                  style: TextStyle(
                    color: AppPalette.of(context).textMuted,
                    fontSize: 10.5,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Color(0xFFE01A1F),
                    decorationThickness: 2,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OffersBrushPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * .02, h * .16)
      ..lineTo(w * .90, 0)
      ..lineTo(w, h * .82)
      ..lineTo(w * .12, h)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF2A31), Color(0xFF9E0509)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/* ------------------------------------------------------------------ */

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
      final message = error is PhoneTakenError
          ? error.toString()
          : 'تعذر حفظ البيانات. تحقق من الاتصال ثم أعد المحاولة.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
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

/* ------------------------------------------------------------------ */
/* Customer <-> driver chat (one order)                                */
/* ------------------------------------------------------------------ */

/// Full conversation between the customer and the delivery driver about
/// one order. Supports text and photos; new messages are pulled every
/// 4 seconds, and incoming driver messages also arrive as FCM pushes.
class OrderDriverChatPage extends StatefulWidget {
  const OrderDriverChatPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDriverChatPage> createState() => _OrderDriverChatPageState();
}

class _OrderDriverChatPageState extends State<OrderDriverChatPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _poll;
  List<Map<String, dynamic>> _messages = [];
  bool _loading = true;
  String _error = '';
  bool _sending = false;
  bool _uploading = false;
  String _driverName = '';
  String _driverAvatar = '';
  double? _driverAvg;
  int _driverCount = 0;
  bool _driverInfoLoaded = false;

  @override
  void initState() {
    super.initState();
    _refresh();
    _poll = Timer.periodic(const Duration(seconds: 4), (_) => _refresh());
  }

  @override
  void dispose() {
    _poll?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final rows = await BasitBackend.driverChat(widget.orderId);
      if (!mounted) return;
      setState(() {
        _messages = rows;
        _loading = false;
        _error = '';
      });
      _jumpToEnd();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'تعذر تحميل الشات';
      });
    }
    await _loadDriverInfo();
  }

  /// Loads the assigned driver's identity (avatar, name, rating) once so the
  /// chat header shows who the customer is talking to.
  Future<void> _loadDriverInfo() async {
    if (_driverInfoLoaded) return;
    try {
      final rows = await BasitBackend.myOrders();
      if (!mounted) return;
      for (final row in rows) {
        if (row['id']?.toString() != widget.orderId) continue;
        final o = OrderRecord.fromServerRow(row);
        setState(() {
          _driverName = o.driverName;
          _driverAvatar = o.driverAvatar;
          _driverAvg = o.driverAvg;
          _driverCount = o.driverCount;
          _driverInfoLoaded = true;
        });
        break;
      }
    } catch (_) {
      // Header just stays generic until the next refresh.
    }
  }

  void _jumpToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await BasitBackend.sendDriverChat(widget.orderId, text);
      _input.clear();
      await _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر إرسال الرسالة — حاول تاني')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendPhoto(ImageSource source) async {
    if (_uploading) return;
    setState(() => _uploading = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 60,
        maxWidth: 1600,
      );
      if (picked == null) return;
      final url = await BasitBackend.uploadChatImage(picked.path);
      await BasitBackend.sendDriverChat(widget.orderId, '', imageUrl: url);
      await _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر إرسال الصورة — حاول تاني')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _pickPhoto() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('كاميرا'),
              onTap: () {
                Navigator.pop(sheetContext);
                _sendPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_outlined),
              title: const Text('من المعرض'),
              onTap: () {
                Navigator.pop(sheetContext);
                _sendPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: pal.dark ? espressoBg : creamBg,
        appBar: AppBar(
          backgroundColor: brandRed,
          foregroundColor: Colors.white,
          titleSpacing: 12,
          title: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white24,
                backgroundImage: _driverAvatar.isNotEmpty
                    ? NetworkImage(_driverAvatar)
                    : null,
                child: _driverAvatar.isEmpty
                    ? const Icon(Icons.moped, size: 20, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _driverName.isNotEmpty ? _driverName : 'شات المندوب',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 15),
                    ),
                    Text(
                      _driverAvg != null
                          ? '★ ${_driverAvg!.toStringAsFixed(1)} · $_driverCount توصيلة'
                          : 'كل رسالة بتوصل للمندوب فوراً',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error.isNotEmpty && _messages.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_error,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: pal.text)),
                              const SizedBox(height: 12),
                              FilledButton(
                                  onPressed: _refresh,
                                  child: const Text('إعادة المحاولة')),
                            ],
                          ),
                        )
                      : _messages.isEmpty
                          ? Center(
                              child: Text(
                                  'المندوب هيدخل على الشات أول ما يقبل طلبك — اكتب أي تفاصيل تحب توصل له.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: pal.textMuted)),
                            )
                          : ListView.builder(
                              controller: _scroll,
                              padding: const EdgeInsets.all(12),
                              itemCount: _messages.length,
                              itemBuilder: (context, i) => _bubble(
                                _messages[i],
                                dark: pal.dark,
                              ),
                            ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _uploading ? null : _pickPhoto,
                      icon: _uploading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2))
                          : const Icon(Icons.photo_camera_outlined),
                      tooltip: 'صورة',
                    ),
                    Expanded(
                      child: TextField(
                        controller: _input,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: 'اكتب للمندوب…',
                          isDense: true,
                          filled: true,
                          fillColor: pal.dark ? espressoBg : Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    CircleAvatar(
                      backgroundColor: brandRed,
                      child: IconButton(
                        onPressed: _sending ? null : _send,
                        icon: const Icon(Icons.send,
                            color: Colors.white, size: 19),
                      ),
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

  Widget _bubble(Map<String, dynamic> message, {required bool dark}) {
    final mine = (message['sender'] ?? '').toString() == 'customer';
    final body = (message['body'] ?? '').toString().trim();
    final imageUrl = (message['image_url'] ?? '').toString().trim();
    final time =
        DateTime.tryParse((message['created_at'] ?? '').toString())?.toLocal();
    final timeLabel = time == null
        ? ''
        : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    return Align(
      alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          color: mine
              ? brandRed.withValues(alpha: .10)
              : brandGold.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    imageUrl,
                    width: 220,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                            ? child
                            : const SizedBox(
                                width: 220,
                                height: 140,
                                child: Center(
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))),
                    errorBuilder: (_, __, ___) => const SizedBox(
                      width: 220,
                      height: 60,
                      child: Center(child: Text('صورة مش متاحة')),
                    ),
                  ),
                ),
              ),
            if (body.isNotEmpty)
              Text(body,
                  style: TextStyle(
                      fontSize: 14,
                      height: 1.3,
                      color: dark ? Colors.white : Colors.black87)),
            if (timeLabel.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(timeLabel,
                    style: TextStyle(
                        fontSize: 10,
                        color: dark ? Colors.white54 : Colors.black45)),
              ),
          ],
        ),
      ),
    );
  }
}

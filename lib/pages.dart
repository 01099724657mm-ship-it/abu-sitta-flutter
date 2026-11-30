import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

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
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController _bannerCtrl = PageController(viewportFraction: 1);
  int _bannerIdx = 0;
  String _activeCategory = 'الكل';
  String _quick = 'فراخ طازجة';
  bool _wideLayout = false;

  static const Map<String, List<String>> _quickGroups = {
    'فراخ طازجة': ['فراخ كاملة'],
    'دواجن': ['صدور وأجنحة', 'قطع الدواجن'],
    'مصنعات': ['كفتة وسجق', 'مشويات ومصنعات', 'مفرزنات'],
  };
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_bannerCtrl.hasClients) return;
      final next = (_bannerIdx + 1) % 3;
      _bannerCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final catalog = widget.catalog;
    final digits = catalog.phone.replaceAll(RegExp(r'[^0-9]'), '');

    final deptNames = catalog.categories.where((c) => c != 'الكل').toList();
    final visibleDepts = _activeCategory == 'الكل'
        ? deptNames
        : deptNames.where((d) => d == _activeCategory).toList();

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 140),
        children: [
          // Delivery Address & Courier Time Bar
          InkWell(
            onTap: widget.onEditDelivery,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: .5)),
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: .06),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: .11),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.delivery_dining_outlined, color: cs.primary, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'التوصيل إلى: ${widget.address.isEmpty ? "حدّد عنوانك في أسيوط" : widget.address}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                        ),
                        Text(
                          'وصول المندوب: ${widget.selectedSlot}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: cs.onSurface),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: brandGold.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('تحديد', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: cs.onSurface)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Brand headline (new design)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'على فراخ ودواجن ومصنعاتنا الطازجة',
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.3,
                        fontWeight: FontWeight.w900,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'الميدوب، أسيوط · ذبح وتجهيز يومي',
                      style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: brandGold.withValues(alpha: .55), width: 1.5),
                ),
                child: ClipOval(
                  child: Image.asset('assets/icon/app_icon.png', fit: BoxFit.cover),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Search Pill
          InkWell(
            onTap: () => widget.goMenu('الكل'),
            borderRadius: BorderRadius.circular(15),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: .5)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .04),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: cs.primary, size: 21),
                  const SizedBox(width: 10),
                  Text(
                    'ابحث عن فراخ طازجة، دواجن، مصنعات...',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Quick poultry tabs (فراخ / دواجن / مصنعات)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: .55)),
            ),
            child: Row(
              children: _quickGroups.keys.map((tab) {
                final sel = _quick == tab;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _quick = tab),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color: sel ? cs.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: sel
                            ? [
                                BoxShadow(
                                  color: cs.primary.withValues(alpha: .28),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        tab,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: sel ? cs.onPrimary : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final items = catalog.products
                  .where((p) => (_quickGroups[_quick] ?? const []).contains(p.category))
                  .toList();
              if (items.isEmpty) return const SizedBox.shrink();
              final columns = constraints.maxWidth >= 760
                  ? 4
                  : constraints.maxWidth >= 520
                      ? 3
                      : 2;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _quick,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        '${items.length} صنف',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 11,
                      crossAxisSpacing: 11,
                      mainAxisExtent: 268,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final p = items[i];
                      return ProductCard(
                        product: p,
                        imageHeight: 118,
                        cartQty: widget.cartQtyByName[p.name] ?? 0,
                        isFavorite: widget.favorites.contains(p.name),
                        onFavorite: () => widget.onToggleFavorite(p.name),
                        onAdd: () => widget.onAdd(p),
                        onRemove: () => widget.onRemove(p),
                        onOpen: () => widget.onOpen(p),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                ],
              );
            },
          ),
          // Auto-Sliding Promo Carousel
          SizedBox(
            height: 178,
            child: PageView(
              controller: _bannerCtrl,
              onPageChanged: (i) => setState(() => _bannerIdx = i),
              children: [
                _HeroSlide(
                  title: 'أبو سته للحوم والدواجن',
                  subtitle: 'تأسست ١٩٩٤ · ذبح يومي بإشراف إدارة سيد أبو ستة',
                  tag: 'طازج يومياً',
                  cta: 'تصفح اللحوم',
                  image: 'assets/products/beef.jpg',
                  gradient: dark
                      ? [const Color(0xFF3A1216), espressoCard]
                      : [brandRed, brandRedDeep],
                  onTap: () => widget.goMenu(
                    catalog.categories.firstWhere(
                      (category) => category.contains('لحوم'),
                      orElse: () => 'الكل',
                    ),
                  ),
                ),
                _HeroSlide(
                  title: 'حدّد ميعاد المندوب بنفسك',
                  subtitle: 'توصيل سريع داخل أسيوط · ${catalog.deliveryFee == 0 ? "مجاني" : "${catalog.deliveryFee} ج.م"}',
                  tag: 'توصيل أسيوط',
                  cta: 'اختر الميعاد',
                  image: 'assets/products/chicken_marinated.jpg',
                  gradient: dark
                      ? [const Color(0xFF2D2118), espressoCard]
                      : [const Color(0xFF2B201B), charcoal],
                  onTap: widget.onEditDelivery,
                ),
                _HeroSlide(
                  title: 'اختيارات للشوي والعزائم',
                  subtitle: 'تصفح اللحوم والمصنعات واختر تجهيز طلبك',
                  tag: 'لحوم ومصنعات',
                  cta: 'تصفح الأقسام',
                  image: 'assets/products/kofta.jpg',
                  gradient: dark
                      ? [const Color(0xFF432D14), espressoCard]
                      : [const Color(0xFF8E601E), const Color(0xFF5A3B10)],
                  onTap: () => setState(
                    () => _activeCategory = catalog.categories.firstWhere(
                      (category) =>
                          category.contains('مشويات') ||
                          category.contains('كفتة'),
                      orElse: () => 'الكل',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final active = _bannerIdx == i;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: active ? cs.primary : cs.outlineVariant,
                  borderRadius: BorderRadius.circular(6),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'تسوّق حسب القسم',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: cs.onSurface,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _activeCategory = 'الكل'),
                child: const Text('عرض الكل'),
              ),
              IconButton(
                tooltip: _wideLayout ? 'عرض شبكي' : 'عرض قائمة',
                onPressed: () => setState(() => _wideLayout = !_wideLayout),
                icon: Icon(
                  _wideLayout
                      ? Icons.grid_view_rounded
                      : Icons.view_agenda_outlined,
                  color: cs.primary,
                ),
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 600 ? 3 : 2;
              String imageFor(String category) {
                final matching = catalog.products
                    .where((product) => product.category == category)
                    .toList();
                if (matching.isNotEmpty) return matching.first.image;
                if (category == 'العروض' && catalog.offers.isNotEmpty) {
                  return catalog.offers.first.image;
                }
                if (category.contains('لحوم') || category.contains('كفتة')) {
                  return 'assets/products/beef.jpg';
                }
                if (category.contains('فراخ') ||
                    category.contains('دواجن') ||
                    category.contains('صدور') ||
                    category.contains('أجنحة')) {
                  return 'assets/products/chicken_whole.jpeg';
                }
                if (category.contains('مصنعات') || category.contains('سجق')) {
                  return 'assets/products/sausage.jpg';
                }
                if (category.contains('مفرزنات')) {
                  return 'assets/products/nuggets.jpg';
                }
                return 'assets/products/beef.jpg';
              }

              final cards = <Widget>[];
              cards.add(_CategoryCard(
                title: 'جميع المنتجات',
                subtitle: '${catalog.products.length} منتج',
                image: catalog.products.isNotEmpty
                    ? catalog.products.first.image
                    : 'assets/products/beef.jpg',
                icon: Icons.storefront_rounded,
                selected: _activeCategory == 'الكل',
                onTap: () {
                  setState(() => _activeCategory = 'الكل');
                  widget.onOpenCategory('الكل');
                },
              ));
              for (final category in deptNames) {
                final matching = catalog.products
                    .where((product) => product.category == category)
                    .toList();
                cards.add(_CategoryCard(
                  title: category,
                  subtitle: '${matching.length} منتج',
                  image: imageFor(category),
                  icon: Icons.restaurant_rounded,
                  selected: _activeCategory == category,
                  onTap: () {
                    setState(() => _activeCategory = category);
                    widget.onOpenCategory(category);
                  },
                ));
              }
              if (catalog.offers.isNotEmpty) {
                cards.add(_CategoryCard(
                  title: 'العروض والبوكسات',
                  subtitle: '${catalog.offers.length} باقة',
                  image: catalog.offers.first.image,
                  icon: Icons.local_offer_rounded,
                  selected: _activeCategory == 'العروض',
                  onTap: () {
                    setState(() => _activeCategory = 'العروض');
                    widget.onOpenCategory('العروض');
                  },
                ));
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemCount: cards.length,
                itemBuilder: (_, i) => cards[i],
              );
            },
          ),
          const SizedBox(height: 16),

          if (widget.favorites.isNotEmpty &&
              catalog.products.any((p) => widget.favorites.contains(p.name))) ...[
            SectionHeader(title: 'المفضلة', badge: '${widget.favorites.length}'),
            const SizedBox(height: 10),
            SizedBox(
              height: 276,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: catalog.products
                    .where((p) => widget.favorites.contains(p.name))
                    .length,
                separatorBuilder: (_, __) => const SizedBox(width: 11),
                itemBuilder: (_, index) {
                  final fav = catalog.products
                      .where((p) => widget.favorites.contains(p.name))
                      .toList()[index];
                  return SizedBox(
                    width: 178,
                    child: ProductCard(
                      product: fav,
                      imageHeight: 118,
                      cartQty: widget.cartQtyByName[fav.name] ?? 0,
                      isFavorite: true,
                      onFavorite: () => widget.onToggleFavorite(fav.name),
                      onAdd: () => widget.onAdd(fav),
                      onRemove: () => widget.onRemove(fav),
                      onOpen: () => widget.onOpen(fav),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
          ],

          // Offers Shelf (shown on 'الكل' or 'العروض')
          if ((_activeCategory == 'الكل' || _activeCategory == 'العروض') &&
              catalog.offers.isNotEmpty) ...[
            SectionHeader(
              title: 'عروض وبوكسات التوفير',
              badge: '${catalog.offers.length} باقات',
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 146,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: catalog.offers.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => _OfferShowcaseCard(
                  offer: catalog.offers[i],
                  onAdd: () => widget.onAddOffer(catalog.offers[i]),
                ),
              ),
            ),
            const SizedBox(height: 22),
          ],

          if (_activeCategory == 'الكل' &&
              catalog.products.any((product) => product.popular)) ...[
            SectionHeader(title: 'الأكثر طلباً من أبو سته'),
            const SizedBox(height: 10),
            SizedBox(
              height: 276,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: catalog.products
                    .where((product) => product.popular)
                    .length,
                separatorBuilder: (_, __) => const SizedBox(width: 11),
                itemBuilder: (_, index) {
                  final popular = catalog.products
                      .where((product) => product.popular)
                      .toList()[index];
                  return SizedBox(
                    width: 178,
                    child: ProductCard(
                      product: popular,
                      imageHeight: 118,
                      cartQty: widget.cartQtyByName[popular.name] ?? 0,
                      isFavorite: widget.favorites.contains(popular.name),
                      onFavorite: () => widget.onToggleFavorite(popular.name),
                      onAdd: () => widget.onAdd(popular),
                      onRemove: () => widget.onRemove(popular),
                      onOpen: () => widget.onOpen(popular),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
          ],

          if (_activeCategory != 'العروض' &&
              catalog.products
                  .where((product) =>
                      _activeCategory == 'الكل' ||
                      product.category == _activeCategory)
                  .isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: cs.primary),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'سيتم عرض المنتجات وأسعارها الفعلية بعد إضافتها من لوحة الإدارة.',
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Organized Product Sections per Category
          if (_activeCategory != 'العروض')
            ...visibleDepts.map((dept) {
              // Hide categories already shown in the quick tabs above
              if (_activeCategory == 'الكل' &&
                  (_quickGroups[_quick] ?? const []).contains(dept)) {
                return const SizedBox.shrink();
              }
              final items = catalog.products.where((p) => p.category == dept).toList();
              if (items.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(
                      title: 'قسم $dept',
                      badge: '${items.length} صنف',
                      action: _activeCategory == 'الكل' ? 'عرض الكل' : null,
                      onAction: _activeCategory == 'الكل'
                          ? () => setState(() => _activeCategory = dept)
                          : null,
                    ),
                    const SizedBox(height: 10),
                    if (_wideLayout)
                      ...items.map((p) => WideProductCard(
                            product: p,
                            cartQty: widget.cartQtyByName[p.name] ?? 0,
                            isFavorite: widget.favorites.contains(p.name),
                            onFavorite: () => widget.onToggleFavorite(p.name),
                            onAdd: () => widget.onAdd(p),
                            onRemove: () => widget.onRemove(p),
                            onOpen: () => widget.onOpen(p),
                          ))
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 760
                              ? 4
                              : constraints.maxWidth >= 520
                                  ? 3
                                  : 2;
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              mainAxisSpacing: 11,
                              crossAxisSpacing: 11,
                              mainAxisExtent: 268,
                            ),
                            itemCount: items.length,
                            itemBuilder: (_, i) {
                              final p = items[i];
                              return ProductCard(
                                product: p,
                                imageHeight: 118,
                                cartQty: widget.cartQtyByName[p.name] ?? 0,
                                isFavorite: widget.favorites.contains(p.name),
                                onFavorite: () => widget.onToggleFavorite(p.name),
                                onAdd: () => widget.onAdd(p),
                                onRemove: () => widget.onRemove(p),
                                onOpen: () => widget.onOpen(p),
                              );
                            },
                          );
                        },
                      ),
                  ],
                ),
              );
            }),

          // Store Contact & Location Footer Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: brandGold.withValues(alpha: .45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset('assets/icon/app_icon.png', width: 42, height: 42),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('أبو سته للحوم والدواجن · تأسست ١٩٩٤',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: cs.onSurface)),
                          Text('إدارة / سيد أبو ستة · الميدوب، أسيوط',
                              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _InfoLine(icon: Icons.place_outlined, label: 'العنوان', value: catalog.location),
                const SizedBox(height: 6),
                _InfoLine(icon: Icons.schedule_outlined, label: 'ساعات التوصيل', value: catalog.deliveryTime),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => openExternalLink(catalog.facebookUrl, context, 'تعذر فتح فيسبوك'),
                        icon: const Icon(Icons.facebook, size: 17),
                        label: const Text('فيسبوك', style: TextStyle(fontSize: 11.5)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: digits.isEmpty
                            ? null
                            : () => openExternalLink('https://wa.me/$digits', context, 'تعذر فتح واتساب'),
                        icon: const Icon(Icons.chat_bubble_outline, size: 16),
                        label: const Text('واتساب المحل', style: TextStyle(fontSize: 11.5)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String image;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ProductImage(
              image: image,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(18),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: .05),
                    Colors.black.withValues(alpha: .72),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .22),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
            ),
            if (selected)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'محدد',
                    style: TextStyle(
                      color: cs.onPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .85),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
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

class _CategoryBubble extends StatelessWidget {
  final String title;
  final String image;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryBubble({
    required this.title,
    required this.image,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 88,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? cs.primary : cs.outlineVariant,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: ClipOval(
                  child: SizedBox(
                    width: 62,
                    height: 62,
                    child: image.isEmpty
                        ? ColoredBox(
                            color: cs.surfaceContainerHighest,
                            child: Icon(icon, color: cs.primary, size: 28),
                          )
                        : ProductImage(
                            image: image,
                            width: 62,
                            height: 62,
                            borderRadius: BorderRadius.circular(40),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                  color: selected ? cs.primary : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSlide extends StatelessWidget {
  final String title;
  final String subtitle;
  final String tag;
  final String cta;
  final String image;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _HeroSlide({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.cta,
    required this.image,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: gradient, begin: Alignment.topRight, end: Alignment.bottomLeft),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 145,
              child: Opacity(
                opacity: .38,
                child: Image.asset(image, fit: BoxFit.cover),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [gradient.first, gradient.first.withValues(alpha: .88), Colors.transparent],
                    stops: const [0.0, 0.56, 1.0],
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: brandGold,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(tag,
                        style: const TextStyle(color: charcoal, fontSize: 10, fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(height: 8),
                  Text(title,
                      style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withValues(alpha: .86), fontSize: 11.5)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(cta,
                        style: TextStyle(color: gradient.first, fontSize: 11, fontWeight: FontWeight.w900)),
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

class _OfferShowcaseCard extends StatelessWidget {
  final Offer offer;
  final VoidCallback onAdd;

  const _OfferShowcaseCard({required this.offer, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 280,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: brandGold.withValues(alpha: .55)),
      ),
      child: Row(
        children: [
          ProductImage(image: offer.image, width: 92, height: 118, borderRadius: BorderRadius.circular(14)),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (offer.code.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('كود ${offer.code}',
                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: cs.primary)),
                  ),
                const SizedBox(height: 4),
                Text(offer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: cs.onSurface)),
                const SizedBox(height: 3),
                Text(offer.desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant)),
                const Spacer(),
                Row(
                  children: [
                    Text('${offer.price} ج.م',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5, color: cs.primary)),
                    const Spacer(),
                    InkWell(
                      onTap: onAdd,
                      borderRadius: BorderRadius.circular(9),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(9)),
                        child: Text('إضافة',
                            style: TextStyle(color: cs.onPrimary, fontSize: 10.5, fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoLine({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 17, color: cs.primary),
        const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: cs.onSurface),
          ),
        ),
      ],
    );
  }
}

/* ------------------------------------------------------------------ */
/* Menu / Products Explorer                                            */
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
          (_category == 'المفضلة' ? widget.favorites.contains(p.name) : p.category == _category);
      final qOk = _query.isEmpty || p.name.contains(_query) || p.desc.contains(_query);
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
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => setState(() => _query = '')),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final label = filters[i];
              final selected = _category == label;
              return FilterChip(
                label: Text(label),
                selected: selected,
                onSelected: (_) => setState(() => _category = label),
                showCheckmark: false,
                selectedColor: cs.primary,
                backgroundColor: cs.surface,
                labelStyle: TextStyle(
                  color: selected ? cs.onPrimary : cs.onSurface,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6)),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
          child: Row(
            children: [
              Text('${list.length} منتج', style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
              const Spacer(),
              DropdownButton<int>(
                value: _sort,
                underline: const SizedBox(),
                icon: Icon(Icons.swap_vert, size: 18, color: cs.primary),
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
                icon: Icon(_wideLayout ? Icons.grid_view_rounded : Icons.view_agenda_outlined, color: cs.primary),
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
                      Icon(Icons.search_off_outlined, size: 44, color: cs.outlineVariant),
                      const SizedBox(height: 10),
                      Text('لا توجد نتائج مطابقة', style: TextStyle(color: cs.onSurfaceVariant)),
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
                          onAdd: () => widget.onAdd(p),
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
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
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
                              onAdd: () => widget.onAdd(p),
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
  final Function(OrderRecord, int nextStep) onAdvanceStep;
  final VoidCallback onClear;

  const OrdersPage({
    super.key,
    required this.orders,
    required this.shopName,
    required this.shopPhone,
    required this.onReorder,
    required this.onAdvanceStep,
    required this.onClear,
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
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('تفريغ')),
          ],
        ),
      ),
    );
    if (ok == true) onClear();
  }

  void _sendOrderWhatsapp(BuildContext context, OrderRecord o) {
    final digits = shopPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;
    final b = StringBuffer('السلام عليكم، بخصوص طلبي في $shopName (${o.id}):\n');
    for (final i in o.items) {
      b.writeln('• ${i.name} × ${i.qty} = ${i.qty * i.price} ج.م');
    }
    b.writeln('الإجمالي: ${o.total} ج.م');
    b.writeln('العنوان: ${o.address}');
    b.writeln('ميعاد وصول المندوب: ${o.deliverySlot}');
    openExternalLink('https://wa.me/$digits?text=${Uri.encodeComponent(b.toString())}', context, 'تعذر فتح واتساب');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 140),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
            boxShadow: [
              BoxShadow(
                color: cs.primary.withValues(alpha: .05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.receipt_long_outlined, color: cs.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('طلباتي والتوصيل',
                        style: TextStyle(color: cs.onSurface, fontSize: 18, fontWeight: FontWeight.w900)),
                    Text('${orders.length} طلب محفوظ على جهازك',
                        style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11.5)),
                  ],
                ),
              ),
              if (orders.isNotEmpty)
                IconButton(
                  onPressed: () => _confirmClear(context),
                  icon: Icon(Icons.delete_outline, color: cs.primary),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (orders.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 64),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/design/empty_orders.jpg',
                      width: 210,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('لا توجد طلبات بعد', style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurface)),
                  const SizedBox(height: 6),
                  Text('بعد تأكيد أي طلب هيظهر هنا تتبع المندوب وتفاصيله.',
                      style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                ],
              ),
            ),
          )
        else
          ...orders.map((o) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                color: cs.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: cs.outlineVariant.withValues(alpha: .65)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(o.id, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.onSurface)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: o.step >= 3
                                  ? successGreen.withValues(alpha: .15)
                                  : brandGold.withValues(alpha: .16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              o.statusLabel,
                              style: TextStyle(
                                fontSize: 10,
                                color: o.step >= 3 ? successGreen : cs.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text('${o.total} ج.م',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: cs.primary)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('${o.date} · ميعاد المندوب: ${o.deliverySlot}',
                          style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                      if (o.address.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text('العنوان: ${o.address}', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                      ],
                      const SizedBox(height: 10),
                      _OrderProgressBar(step: o.step),
                      const SizedBox(height: 10),
                      Text(
                        o.items.map((i) => '${i.name} × ${i.qty}').join(' · '),
                        style: TextStyle(fontSize: 12, color: cs.onSurface),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (o.step < 3)
                            TextButton(
                              onPressed: () => onAdvanceStep(o, o.step + 1),
                              child: const Text('تحديث الحالة', style: TextStyle(fontSize: 11.5)),
                            ),
                          const Spacer(),
                          OutlinedButton.icon(
                            onPressed: () => _sendOrderWhatsapp(context, o),
                            icon: const Icon(Icons.chat_bubble_outline, size: 15),
                            label: const Text('واتساب', style: TextStyle(fontSize: 11)),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.icon(
                            onPressed: () => onReorder(o),
                            icon: const Icon(Icons.replay, size: 15),
                            label: const Text('إعادة الطلب', style: TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
      ],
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
                  color: active ? (step >= 3 ? successGreen : cs.primary) : cs.surfaceContainerHighest,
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

class SettingsPage extends StatelessWidget {
  final ShopCatalog catalog;
  final ThemeMode theme;
  final String authMethod;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String address;
  final String selectedSlot;
  final String lastSynced;
  final bool syncing;
  final List<OrderRecord> orders;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onEditDelivery;
  final Future<void> Function() onSyncCatalog;
  final VoidCallback onOpenAuth;

  const SettingsPage({
    super.key,
    required this.catalog,
    required this.theme,
    required this.authMethod,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.address,
    required this.selectedSlot,
    required this.lastSynced,
    required this.syncing,
    required this.orders,
    required this.onThemeChanged,
    required this.onEditDelivery,
    required this.onSyncCatalog,
    required this.onOpenAuth,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final digits = catalog.phone.replaceAll(RegExp(r'[^0-9]'), '');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 140),
      children: [
        Card(
          elevation: 0,
          color: cs.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: .65)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: cs.primary.withValues(alpha: .12),
                  child: Icon(
                    authMethod == 'google' ? Icons.verified_user : Icons.person_outline,
                    color: cs.primary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName.isEmpty ? 'حساب زائر' : customerName,
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.onSurface),
                      ),
                      Text(
                        customerEmail.isNotEmpty
                            ? customerEmail
                            : (customerPhone.isNotEmpty ? customerPhone : 'غير مسجّل برقم أو Google'),
                        style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: onOpenAuth,
                  child: Text(authMethod == 'guest' ? 'تسجيل دخول' : 'تبديل الحساب'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'مظهر التطبيق'),
        const SizedBox(height: 8),
        Row(
          children: ThemeMode.values.map((m) {
            final selected = theme == m;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: InkWell(
                  onTap: () => onThemeChanged(m),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? cs.primary : cs.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: selected ? cs.primary : cs.outlineVariant.withValues(alpha: .7)),
                    ),
                    child: Column(
                      children: [
                        Icon(themeIcon(m), color: selected ? cs.onPrimary : cs.onSurfaceVariant, size: 20),
                        const SizedBox(height: 4),
                        Text(
                          themeLabel(m),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: selected ? cs.onPrimary : cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'بيانات التوصيل والمندوب'),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: cs.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoLine(
                    icon: Icons.place_outlined,
                    label: 'العنوان',
                    value: address.isEmpty ? 'غير محدد' : address),
                const SizedBox(height: 7),
                _InfoLine(icon: Icons.schedule_outlined, label: 'ميعاد المندوب', value: selectedSlot),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onEditDelivery,
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('تعديل العنوان والميعاد'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'كوبونات الخصم والمزامنة'),
        const SizedBox(height: 8),
        if (catalog.coupons.isNotEmpty)
          ...catalog.coupons.map((c) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                color: cs.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6)),
                ),
                child: ListTile(
                  leading: const Icon(Icons.confirmation_number_outlined, color: brandGold),
                  title: Text(c.code, style: TextStyle(fontWeight: FontWeight.w900, color: cs.primary)),
                  subtitle: Text(c.label, style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy_outlined),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: c.code));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم نسخ ${c.code}')));
                      }
                    },
                  ),
                ),
              )),
        Card(
          elevation: 0,
          color: cs.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('تتم مزامنة الكتالوج من لوحة إدارة أبو سته (يتحدث خلال دقيقة).',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                if (lastSynced.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text('آخر تحديث: $lastSynced',
                      style: TextStyle(fontSize: 11, color: cs.primary, fontWeight: FontWeight.w700)),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: syncing ? null : onSyncCatalog,
                    icon: syncing
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.sync, size: 18),
                    label: Text(syncing ? 'جاري التحديث...' : 'تحديث الأسعار والمنتجات الآن'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'التواصل مع المحل'),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: cs.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: digits.isEmpty
                        ? null
                        : () => openExternalLink('https://wa.me/$digits', context, 'تعذر فتح واتساب'),
                    icon: const Icon(Icons.chat_bubble_outline, size: 16),
                    label: const Text('واتساب', style: TextStyle(fontSize: 11)),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: digits.isEmpty
                        ? null
                        : () => openExternalLink('tel:+$digits', context, 'تعذر الاتصال'),
                    icon: const Icon(Icons.call_outlined, size: 16),
                    label: const Text('اتصال', style: TextStyle(fontSize: 11)),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => openExternalLink(catalog.facebookUrl, context, 'تعذر فتح فيسبوك'),
                    icon: const Icon(Icons.facebook, size: 16),
                    label: const Text('فيسبوك', style: TextStyle(fontSize: 11)),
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

/* ------------------------------------------------------------------ */
/* Offers                                                              */
/* ------------------------------------------------------------------ */

class OffersPage extends StatelessWidget {
  final ShopCatalog catalog;
  final Function(Offer) onAddOffer;
  final Future<void> Function() onRefresh;
  final VoidCallback onBrowse;

  const OffersPage({
    super.key,
    required this.catalog,
    required this.onAddOffer,
    required this.onRefresh,
    required this.onBrowse,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final offers = catalog.offers;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: dark
                    ? [espressoCard, espressoSoft]
                    : [brandRed, brandRedDeep],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'عروض وبوكسات التوفير',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'وفّر أكثر مع باقات أبو سته الطازجة المختارة لك',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .8),
                          fontSize: 11.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 58,
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.local_offer_rounded,
                      color: brandGoldSoft, size: 30),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (offers.isEmpty)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
              ),
              child: Column(
                children: [
                  Icon(Icons.local_offer_outlined,
                      size: 46, color: cs.outlineVariant),
                  const SizedBox(height: 12),
                  Text(
                    'لا توجد عروض متاحة حالياً',
                    style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: cs.onSurface),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'تابعنا قريباً، نضيف عروضاً وباقات جديدة باستمرار من لوحة الإدارة.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 12, color: cs.onSurfaceVariant, height: 1.6),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: onBrowse,
                    icon: const Icon(Icons.restaurant_menu, size: 18),
                    label: const Text('تصفح المنيو'),
                  ),
                ],
              ),
            )
          else ...[
            SectionHeader(
              title: 'كل العروض',
              badge: '${offers.length} عرض',
            ),
            const SizedBox(height: 10),
            ...offers.map(
              (offer) => _OfferListCard(
                offer: offer,
                onAdd: () => onAddOffer(offer),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: brandGold.withValues(alpha: dark ? .16 : .12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: cs.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'الأسعار تشمل تجهيز الطلب. يمكنك تحديد ميعاد وصول المندوب عند إتمام الطلب.',
                      style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurface,
                          height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OfferListCard extends StatelessWidget {
  final Offer offer;
  final VoidCallback onAdd;

  const _OfferListCard({required this.offer, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductImage(
            image: offer.image,
            width: 104,
            height: 108,
            borderRadius: BorderRadius.circular(15),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (offer.code.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'كود ${offer.code}',
                      style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: cs.primary),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  offer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14.5,
                      color: cs.onSurface),
                ),
                const SizedBox(height: 3),
                Text(
                  offer.desc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurfaceVariant,
                      height: 1.45),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Text(
                            '${offer.price} ج.م',
                            style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                color: cs.primary),
                          ),
                          if (offer.oldPrice > offer.price)
                            Text(
                              '${offer.oldPrice} ج.م',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: cs.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('أضف'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        minimumSize: const Size(0, 34),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

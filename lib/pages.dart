import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

/* ------------------------------------------------------------------ */
/* Home                                                                */
/* ------------------------------------------------------------------ */

class HomePage extends StatelessWidget {
  final ShopCatalog catalog;
  final String address;
  final String selectedSlot;
  final Map<String, int> cartQtyByName;
  final Set<String> favorites;
  final bool syncing;
  final Future<void> Function() onRefresh;
  final Function(Product) onAdd;
  final Function(Product) onRemove;
  final Function(Product) onOpen;
  final ValueChanged<String> onToggleFavorite;
  final Function(Offer) onAddOffer;
  final Function(String category) goProducts;
  final VoidCallback goOffers;
  final VoidCallback onEditDelivery;

  const HomePage({
    super.key,
    required this.catalog,
    required this.address,
    required this.selectedSlot,
    required this.cartQtyByName,
    required this.favorites,
    required this.syncing,
    required this.onRefresh,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
    required this.onToggleFavorite,
    required this.onAddOffer,
    required this.goProducts,
    required this.goOffers,
    required this.onEditDelivery,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final popular = catalog.products.where((p) => p.popular).toList();
    final featured = popular.isNotEmpty ? popular : catalog.products.take(6).toList();
    final digits = catalog.phone.replaceAll(RegExp(r'[^0-9]'), '');

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
        children: [
          InkWell(
            onTap: onEditDelivery,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: .65)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.delivery_dining_outlined, color: gold, size: 21),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'التوصيل إلى: ${address.isEmpty ? "اختر عنوانك في أسيوط" : address}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                        ),
                        Text(
                          'ميعاد المندوب: $selectedSlot',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: cs.onSurface),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text('تغيير',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: cs.primary)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => goProducts('الكل'),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
              ),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: cs.onSurfaceVariant, size: 20),
                  const SizedBox(width: 10),
                  Text('ابحث عن دواجن، لحوم، مصنعات...',
                      style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: isDark ? [const Color(0xFF183258), navyDeep] : [navy, navyDeep],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Stack(
              children: [
                Positioned(
                  left: -28,
                  top: -28,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: gold.withValues(alpha: .22), width: 24),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/icon/app_icon.png', width: 32, height: 32),
                        const SizedBox(width: 9),
                        Text(catalog.appName,
                            style: const TextStyle(color: goldSoft, fontSize: 16, fontWeight: FontWeight.w900)),
                        const Spacer(),
                        if (syncing)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: goldSoft),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              catalog.deliveryFee == 0
                                  ? 'توصيل مجاني'
                                  : 'توصيل ${catalog.deliveryFee} ج.م',
                              style: const TextStyle(color: goldSoft, fontSize: 10, fontWeight: FontWeight.w800),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      catalog.heroTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      catalog.heroBody,
                      style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 12, height: 1.65),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        FilledButton.icon(
                          onPressed: () => goProducts('الكل'),
                          icon: const Icon(Icons.arrow_back_rounded, size: 17),
                          label: const Text('تصفح المنتجات'),
                          style: FilledButton.styleFrom(
                            backgroundColor: gold,
                            foregroundColor: navyDeep,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: goOffers,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: goldSoft,
                            side: BorderSide(color: goldSoft.withValues(alpha: .55)),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                          child: const Text('العروض'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'الأقسام'),
          const SizedBox(height: 10),
          Row(
            children: [
              _CategoryTile(
                image: 'assets/products/chicken_whole.jpeg',
                label: 'دواجن',
                onTap: () => goProducts('دواجن'),
              ),
              const SizedBox(width: 8),
              _CategoryTile(
                image: 'assets/products/beef.jpg',
                label: 'لحوم',
                onTap: () => goProducts('لحوم'),
              ),
              const SizedBox(width: 8),
              _CategoryTile(
                image: 'assets/products/sausage.jpg',
                label: 'مصنعات',
                onTap: () => goProducts('مصنعات'),
              ),
              const SizedBox(width: 8),
              _CategoryTile(
                image: 'assets/products/kofta.jpg',
                label: 'عروض',
                onTap: goOffers,
              ),
            ],
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'الأكثر طلباً',
            action: 'كل المنتجات',
            onAction: () => goProducts('الكل'),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 256,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: featured.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final p = featured[i];
                return SizedBox(
                  width: 164,
                  child: ProductCard(
                    product: p,
                    imageHeight: 108,
                    cartQty: cartQtyByName[p.name] ?? 0,
                    isFavorite: favorites.contains(p.name),
                    onFavorite: () => onToggleFavorite(p.name),
                    onAdd: () => onAdd(p),
                    onRemove: () => onRemove(p),
                    onOpen: () => onOpen(p),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 22),
          if (catalog.offers.isNotEmpty) ...[
            SectionHeader(title: 'عروض التوفير', action: 'كل العروض', onAction: goOffers),
            const SizedBox(height: 8),
            ...catalog.offers.take(2).map((o) => _OfferTile(offer: o, onAdd: () => onAddOffer(o))),
            const SizedBox(height: 20),
          ],
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gold.withValues(alpha: .45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(Icons.storefront_outlined, color: gold, size: 21),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('محل أبو سته — الميدوب',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.onSurface)),
                          Text('خدمة التوصيل السريع داخل أسيوط',
                              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _InfoLine(icon: Icons.place_outlined, label: 'العنوان', value: catalog.location),
                const SizedBox(height: 7),
                _InfoLine(icon: Icons.schedule_outlined, label: 'مواعيد العمل', value: catalog.deliveryTime),
                const SizedBox(height: 7),
                _InfoLine(
                  icon: Icons.delivery_dining_outlined,
                  label: 'رسوم التوصيل',
                  value: catalog.deliveryFee == 0
                      ? 'مجاني'
                      : '${catalog.deliveryFee} ج.م (مجاني فوق ${catalog.freeDeliveryAbove} ج.م)',
                ),
                const SizedBox(height: 14),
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

class _CategoryTile extends StatelessWidget {
  final String image;
  final String label;
  final VoidCallback onTap;

  const _CategoryTile({required this.image, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
          ),
          child: Column(
            children: [
              ProductImage(image: image, width: 48, height: 48, borderRadius: BorderRadius.circular(12)),
              const SizedBox(height: 6),
              Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: cs.onSurface)),
            ],
          ),
        ),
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

class _OfferTile extends StatelessWidget {
  final Offer offer;
  final VoidCallback onAdd;

  const _OfferTile({required this.offer, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        leading: ProductImage(image: offer.image, width: 54, height: 54, borderRadius: BorderRadius.circular(11)),
        title: Text(offer.name, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: cs.onSurface)),
        subtitle: Text(offer.desc, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant)),
        trailing: FilledButton(
          onPressed: onAdd,
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
          child: Text('${offer.price} ج.م', style: const TextStyle(fontSize: 11.5)),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Products                                                            */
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
              hintText: 'ابحث عن منتج...',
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
                  DropdownMenuItem(value: 0, child: Text('الافتراضي')),
                  DropdownMenuItem(value: 1, child: Text('السعر: الأقل')),
                  DropdownMenuItem(value: 2, child: Text('السعر: الأعلى')),
                  DropdownMenuItem(value: 3, child: Text('الاسم')),
                ],
                onChanged: (v) => setState(() => _sort = v ?? 0),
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
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 274,
                  ),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final p = list[i];
                    return ProductCard(
                      product: p,
                      imageHeight: 122,
                      cartQty: widget.cartQtyByName[p.name] ?? 0,
                      isFavorite: widget.favorites.contains(p.name),
                      onFavorite: () => widget.onToggleFavorite(p.name),
                      onAdd: () => widget.onAdd(p),
                      onRemove: () => widget.onRemove(p),
                      onOpen: () => widget.onOpen(p),
                    );
                  },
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
  final Function(Offer) onAdd;

  const OffersPage({super.key, required this.catalog, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [navy, navyDeep], begin: Alignment.topRight, end: Alignment.bottomLeft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('العروض والباقات', style: TextStyle(color: goldSoft, fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              Text('باقات التوفير وكوبونات الخصم المباشر داخل التطبيق.',
                  style: TextStyle(color: Colors.white.withValues(alpha: .76), fontSize: 11.5)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...catalog.offers.map((o) => Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              color: cs.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ProductImage(image: o.image, width: 68, height: 68, borderRadius: BorderRadius.circular(12)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(o.name, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.onSurface)),
                              const SizedBox(height: 4),
                              Text(o.desc, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11.5)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('${o.price} ج.م', style: TextStyle(fontWeight: FontWeight.w900, color: cs.primary, fontSize: 15)),
                            if (o.oldPrice > o.price)
                              Text(
                                '${o.oldPrice} ج.م',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (o.code.isNotEmpty)
                          OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: o.code));
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم نسخ الكود ${o.code}')));
                              }
                            },
                            icon: const Icon(Icons.copy_outlined, size: 15),
                            label: Text('كود: ${o.code}', style: const TextStyle(fontSize: 11)),
                          ),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: () => onAdd(o),
                          icon: const Icon(Icons.add_shopping_cart, size: 16),
                          label: const Text('أضف للسلة'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )),
        if (catalog.coupons.isNotEmpty) ...[
          const SizedBox(height: 10),
          const SectionHeader(title: 'كوبونات خصم متاحة'),
          const SizedBox(height: 8),
          ...catalog.coupons.map((c) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                color: cs.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6)),
                ),
                child: ListTile(
                  leading: const Icon(Icons.confirmation_number_outlined, color: gold),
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
        ],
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
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [navy, navyDeep], begin: Alignment.topRight, end: Alignment.bottomLeft),
          ),
          child: Row(
            children: [
              const Icon(Icons.receipt_long_outlined, color: goldSoft, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('طلباتك والتوصيل', style: TextStyle(color: goldSoft, fontSize: 19, fontWeight: FontWeight.w900)),
                    Text('${orders.length} طلب محفوظ على جهازك',
                        style: TextStyle(color: Colors.white.withValues(alpha: .74), fontSize: 11.5)),
                  ],
                ),
              ),
              if (orders.isNotEmpty)
                IconButton(
                  onPressed: () => _confirmClear(context),
                  icon: const Icon(Icons.delete_outline, color: goldSoft),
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
                  Icon(Icons.receipt_long_outlined, size: 52, color: cs.outlineVariant),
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
                  side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6)),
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
                                  : gold.withValues(alpha: .16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              o.statusLabel,
                              style: TextStyle(
                                fontSize: 10,
                                color: o.step >= 3 ? successGreen : cs.primary,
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
                  color: active ? (step >= 3 ? successGreen : gold) : cs.surfaceContainerHighest,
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
/* Settings / Account                                                  */
/* ------------------------------------------------------------------ */

class SettingsPage extends StatelessWidget {
  final ShopCatalog catalog;
  final ThemeMode theme;
  final String customerName;
  final String customerPhone;
  final String address;
  final String selectedSlot;
  final String lastSynced;
  final bool syncing;
  final List<OrderRecord> orders;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onEditDelivery;
  final Future<void> Function() onSyncCatalog;

  const SettingsPage({
    super.key,
    required this.catalog,
    required this.theme,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.selectedSlot,
    required this.lastSynced,
    required this.syncing,
    required this.orders,
    required this.onThemeChanged,
    required this.onEditDelivery,
    required this.onSyncCatalog,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final digits = catalog.phone.replaceAll(RegExp(r'[^0-9]'), '');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
      children: [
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
        const SizedBox(height: 20),
        const SectionHeader(title: 'بيانات التوصيل المحفوظة'),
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
                    icon: Icons.person_outline,
                    label: 'الاسم',
                    value: customerName.isEmpty ? 'غير محدد' : customerName),
                const SizedBox(height: 7),
                _InfoLine(
                    icon: Icons.phone_outlined,
                    label: 'الموبايل',
                    value: customerPhone.isEmpty ? 'غير محدد' : customerPhone),
                const SizedBox(height: 7),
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
                    label: const Text('تعديل بيانات التوصيل والميعاد'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'مزامنة المنتجات والأسعار'),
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
                Text('البيانات تتحدث تلقائياً من لوحة إدارة أبو سته (${catalog.products.length} منتج متاح).',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                if (lastSynced.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text('آخر تحديث: $lastSynced', style: TextStyle(fontSize: 11, color: cs.primary, fontWeight: FontWeight.w700)),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: syncing ? null : onSyncCatalog,
                    icon: syncing
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.sync, size: 18),
                    label: Text(syncing ? 'جاري التحديث...' : 'تحديث المنتجات والأسعار الآن'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'نقاطك ومكافآتك'),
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
                Row(
                  children: [
                    const Icon(Icons.stars_outlined, color: gold, size: 20),
                    const SizedBox(width: 8),
                    Text('رصيد نقاطك', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: cs.onSurface)),
                    const Spacer(),
                    Text('${orders.length * 10} نقطة',
                        style: TextStyle(fontWeight: FontWeight.w900, color: cs.primary)),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: ((orders.length * 10) % 50) / 50,
                  backgroundColor: cs.surfaceContainerHighest,
                  color: gold,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 6),
                Text('كل طلب يكسبك 10 نقاط · ${50 - ((orders.length * 10) % 50)} نقطة للهدية الجاية',
                    style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset('assets/icon/app_icon.png', width: 48, height: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(catalog.appName,
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: cs.onSurface)),
                          Text(catalog.location, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}

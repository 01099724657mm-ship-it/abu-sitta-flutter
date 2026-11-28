import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(AbuSittaApp(prefs: prefs));
}

/* ------------------------------------------------------------------ */
/* Theme                                                               */
/* ------------------------------------------------------------------ */

const Color wine = Color(0xFF7A1F2B);
const Color copper = Color(0xFFB87C46);
const Color cream = Color(0xFFF7F3EC);
const Color ink = Color(0xFF241C19);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: wine,
    brightness: brightness,
    primary: dark ? const Color(0xFFF0BEA3) : wine,
    secondary: dark ? const Color(0xFFD9A87B) : copper,
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Cairo',
    scaffoldBackgroundColor: dark ? const Color(0xFF14110F) : cream,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: dark ? const Color(0xFF14110F) : cream,
      titleTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: dark ? const Color(0xFFF4EAE1) : ink,
      ),
      iconTheme: IconThemeData(color: dark ? const Color(0xFFF4EAE1) : ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF201B18) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: dark ? const Color(0xFF3A302B) : const Color(0xFFE7DCD0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: dark ? const Color(0xFF3A302B) : const Color(0xFFE7DCD0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 14),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/* ------------------------------------------------------------------ */
/* Data                                                                */
/* ------------------------------------------------------------------ */

class Product {
  final String name;
  final String desc;
  final String category;
  final int price;
  final IconData icon;
  const Product(this.name, this.desc, this.category, this.price, this.icon);
}

final List<Product> products = [
  const Product('دجاج كامل طازج', 'مذبوح يومياً · مغلف بعناية', 'دواجن', 24, Icons.local_dining),
  const Product('صدور دجاج', 'قطع كبيرة بدون عظم', 'دواجن', 38, Icons.restaurant_menu),
  const Product('أفخاد دجاج', 'لحم غني بالعصارة', 'دواجن', 32, Icons.set_meal),
  const Product('جناح دجاج', 'مناسب للشوي والقلي', 'دواجن', 28, Icons.outdoor_grill),
  const Product('كبد دجاج', 'طازج ونظيف', 'دواجن', 22, Icons.local_dining),
  const Product('دجاج متبل', 'جاهز للشوي · بهارات خاصة', 'دواجن', 31, Icons.outdoor_grill),
  const Product('لحم عجل', 'قطع طازجة حسب الطلب', 'لحوم', 88, Icons.restaurant),
  const Product('لحم ضاني', 'طري ومميز للعزائم', 'لحوم', 112, Icons.set_meal),
  const Product('كفتة بلدية', 'مفرومة يدوياً ومتبلة', 'لحوم', 65, Icons.outdoor_grill),
  const Product('شيش طاووق', 'متبل جاهز للأسياخ', 'لحوم', 72, Icons.outdoor_grill),
  const Product('استيك بقري', 'قطع سميكة طازجة', 'لحوم', 125, Icons.restaurant),
  const Product('لحم مفروم', 'نسبة دهون متوازنة', 'لحوم', 78, Icons.local_dining),
  const Product('سجق بلدي', 'مصنع لدينا يومياً', 'مصنعات', 55, Icons.fastfood),
  const Product('بسطرمة', 'مملحة ومتبلة', 'مصنعات', 72, Icons.lunch_dining),
  const Product('لحم مقدد', 'شرائح رقيقة للإفطار', 'مصنعات', 66, Icons.lunch_dining),
  const Product('ناجتس دجاج', 'مقرمش · جاهز للقلي', 'مصنعات', 42, Icons.fastfood),
  const Product('مرتديلا دجاج', 'شرائح جاهزة', 'مصنعات', 48, Icons.lunch_dining),
  const Product('هوت دوج', 'للوجبات السريعة', 'مصنعات', 36, Icons.fastfood),
];

class Offer {
  final String name;
  final String desc;
  final String code;
  final int price;
  const Offer(this.name, this.desc, this.code, this.price);
}

final List<Offer> offers = [
  const Offer('عزومة العائلة', 'دجاجتان + 1 كجم لحم + مصنعات', 'ABO10', 165),
  const Offer('شوي مشكل', 'شيش طاووق + كفتة + سجق', 'GRILL15', 189),
  const Offer('غلة البيت', 'دجاج كامل + أرز + صلصة', 'HOME20', 59),
];

const List<String> categories = ['الكل', 'دواجن', 'لحوم', 'مصنعات'];

class CartLine {
  final Product product;
  int qty;
  CartLine(this.product, this.qty);
}

class OrderItem {
  final String name;
  final String category;
  final int qty;
  final int price;
  const OrderItem(this.name, this.category, this.qty, this.price);

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'qty': qty,
        'price': price,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        json['name'] as String,
        json['category'] as String,
        json['qty'] as int,
        json['price'] as int,
      );
}

class OrderRecord {
  final String id;
  final String date;
  final List<OrderItem> items;
  final int total;
  final String status;
  const OrderRecord(this.id, this.date, this.items, this.total, this.status);

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'items': items.map((i) => i.toJson()).toList(),
        'total': total,
        'status': status,
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) => OrderRecord(
        json['id'] as String,
        json['date'] as String,
        (json['items'] as List<dynamic>)
            .map((i) => OrderItem.fromJson(i as Map<String, dynamic>))
            .toList(),
        json['total'] as int,
        json['status'] as String,
      );
}

String _nowLabel() {
  final d = DateTime.now();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

/* ------------------------------------------------------------------ */
/* App                                                                 */
/* ------------------------------------------------------------------ */

class AbuSittaApp extends StatefulWidget {
  final SharedPreferences prefs;
  const AbuSittaApp({super.key, required this.prefs});

  @override
  State<AbuSittaApp> createState() => _AbuSittaAppState();
}

class _AbuSittaAppState extends State<AbuSittaApp> {
  late ThemeMode _theme;
  late String _name;
  late String _phone;
  late String _address;
  late Set<String> _favorites;
  List<OrderRecord> _orders = [];

  @override
  void initState() {
    super.initState();
    _theme = ThemeMode.values.firstWhere(
      (m) => m.name == widget.prefs.getString('theme'),
      orElse: () => ThemeMode.system,
    );
    _name = widget.prefs.getString('name') ?? 'ابو سته';
    _phone = widget.prefs.getString('phone') ?? '';
    _address = widget.prefs.getString('address') ?? '';
    _favorites = (widget.prefs.getStringList('favorites') ?? []).toSet();
    final stored = widget.prefs.getString('orders');
    if (stored != null && stored.isNotEmpty) {
      try {
        _orders = (jsonDecode(stored) as List<dynamic>)
            .map((o) => OrderRecord.fromJson(o as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _orders = [];
      }
    }
  }

  void addOrder(List<CartLine> lines, int total) {
    final now = DateTime.now();
    final record = OrderRecord(
      '#${now.millisecondsSinceEpoch.toString().substring(6)}',
      _nowLabel(),
      lines
          .map((l) => OrderItem(l.product.name, l.product.category, l.qty, l.product.price))
          .toList(),
      total,
      'أُرسل عبر واتساب',
    );
    setState(() => _orders.insert(0, record));
    widget.prefs.setString('orders', jsonEncode(_orders.map((o) => o.toJson()).toList()));
  }

  void clearOrders() {
    setState(() => _orders.clear());
    widget.prefs.remove('orders');
  }

  void setTheme(ThemeMode mode) {
    setState(() => _theme = mode);
    widget.prefs.setString('theme', mode.name);
  }

  void toggleFavorite(String name) {
    setState(() {
      if (_favorites.contains(name)) {
        _favorites.remove(name);
      } else {
        _favorites.add(name);
      }
    });
    widget.prefs.setStringList('favorites', _favorites.toList());
  }

  void saveShop({required String name, required String phone, required String address}) {
    setState(() {
      _name = name.isEmpty ? 'ابو سته' : name;
      _phone = phone;
      _address = address;
    });
    widget.prefs
      ..setString('name', _name)
      ..setString('phone', phone)
      ..setString('address', address);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ابو سته',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: _theme,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: ShopHome(
          name: _name,
          phone: _phone,
          address: _address,
          theme: _theme,
          favorites: _favorites,
          orders: _orders,
          onThemeChanged: setTheme,
          onShopChanged: saveShop,
          onToggleFavorite: toggleFavorite,
          onOrdered: addOrder,
          onClearOrders: clearOrders,
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Shell                                                               */
/* ------------------------------------------------------------------ */

class ShopHome extends StatefulWidget {
  final String name, phone, address;
  final ThemeMode theme;
  final Set<String> favorites;
  final List<OrderRecord> orders;
  final ValueChanged<ThemeMode> onThemeChanged;
  final Function({required String name, required String phone, required String address}) onShopChanged;
  final ValueChanged<String> onToggleFavorite;
  final Function(List<CartLine>, int) onOrdered;
  final VoidCallback onClearOrders;

  const ShopHome({
    super.key,
    required this.name,
    required this.phone,
    required this.address,
    required this.theme,
    required this.favorites,
    required this.orders,
    required this.onThemeChanged,
    required this.onShopChanged,
    required this.onToggleFavorite,
    required this.onOrdered,
    required this.onClearOrders,
  });

  @override
  State<ShopHome> createState() => _ShopHomeState();
}

class _ShopHomeState extends State<ShopHome> {
  int _index = 0;
  final List<CartLine> _cart = [];
  final ValueNotifier<int> _cartRevision = ValueNotifier<int>(0);
  final ValueNotifier<String> _categoryFilter = ValueNotifier<String>('الكل');

  void _changed() => _cartRevision.value++;

  void addToCart(Product p, {int qty = 1}) {
    setState(() {
      final i = _cart.indexWhere((l) => l.product.name == p.name);
      if (i >= 0) {
        _cart[i].qty += qty;
      } else {
        _cart.add(CartLine(p, qty));
      }
    });
    _changed();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('أُضيف ${p.name} إلى السلة')),
    );
  }

  void changeQty(Product p, int delta) {
    setState(() {
      final i = _cart.indexWhere((l) => l.product.name == p.name);
      if (i < 0) return;
      _cart[i].qty += delta;
      if (_cart[i].qty <= 0) _cart.removeAt(i);
    });
    _changed();
  }

  void clearCart() {
    setState(() => _cart.clear());
    _changed();
  }

  void openProduct(Product p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => ProductSheet(
        product: p,
        isFavorite: widget.favorites.contains(p.name),
        onFavorite: () => widget.onToggleFavorite(p.name),
        onAdd: addToCart,
      ),
    );
  }

  void addOfferToCart(Offer o) {
    addToCart(Product(o.name, o.desc, 'عروض', o.price, Icons.local_offer_outlined));
  }

  void reorder(OrderRecord order) {
    for (final item in order.items) {
      Product? found;
      for (final p in products) {
        if (p.name == item.name) {
          found = p;
          break;
        }
      }
      if (found == null) {
        for (final o in offers) {
          if (o.name == item.name) {
            found = Product(o.name, o.desc, 'عروض', o.price, Icons.local_offer_outlined);
            break;
          }
        }
      }
      final product = found ?? Product(item.name, 'من طلب سابق', item.category, item.price, Icons.shopping_bag_outlined);
      setState(() {
        final i = _cart.indexWhere((l) => l.product.name == product.name);
        if (i >= 0) {
          _cart[i].qty += item.qty;
        } else {
          _cart.add(CartLine(product, item.qty));
        }
      });
    }
    _changed();
    setState(() => _index = 1);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت إضافة الطلب للسلة')));
  }

  int get _count => _cart.fold(0, (s, l) => s + l.qty);
  int get _total => _cart.fold(0, (s, l) => s + l.qty * l.product.price);

  void _openCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => ValueListenableBuilder<int>(
        valueListenable: _cartRevision,
        builder: (_, __, ___) => CartSheet(
          lines: List<CartLine>.from(_cart),
          total: _total,
          phone: widget.phone,
          address: widget.address,
          shopName: widget.name,
          onQty: changeQty,
          onClear: clearCart,
          onOrdered: widget.onOrdered,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/icon/app_icon.png', width: 30, height: 30),
            const SizedBox(width: 8),
            Text(widget.name),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'المظهر: ${_themeLabel(widget.theme)}',
            icon: Icon(_themeIcon(widget.theme)),
            onPressed: () {
              final next = widget.theme == ThemeMode.light
                  ? ThemeMode.dark
                  : widget.theme == ThemeMode.dark
                      ? ThemeMode.system
                      : ThemeMode.light;
              widget.onThemeChanged(next);
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          HomePage(
            name: widget.name,
            address: widget.address,
            onAdd: addToCart,
            onOpen: openProduct,
            onAddOffer: addOfferToCart,
            goProducts: (category) {
              _categoryFilter.value = category;
              setState(() => _index = 1);
            },
            goOffers: () => setState(() => _index = 2),
            goAddress: () => setState(() => _index = 4),
          ),
          ProductsPage(
            onAdd: addToCart,
            onOpen: openProduct,
            favorites: widget.favorites,
            onToggleFavorite: widget.onToggleFavorite,
            categoryFilter: _categoryFilter,
          ),
          OffersPage(onAdd: addOfferToCart),
          OrdersPage(
            orders: widget.orders,
            onReorder: reorder,
            onClear: widget.onClearOrders,
          ),
          SettingsPage(
            name: widget.name,
            phone: widget.phone,
            address: widget.address,
            theme: widget.theme,
            orders: widget.orders,
            onThemeChanged: widget.onThemeChanged,
            onSave: widget.onShopChanged,
          ),
        ],
      ),
      floatingActionButton: _cart.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _openCart,
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              icon: Badge(label: Text('$_count'), child: const Icon(Icons.shopping_bag_outlined)),
              label: Text('$_total ج.م'),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'المنتجات'),
          NavigationDestination(icon: Icon(Icons.local_offer_outlined), selectedIcon: Icon(Icons.local_offer), label: 'العروض'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'الطلبات'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }
}

IconData _themeIcon(ThemeMode m) => m == ThemeMode.light
    ? Icons.light_mode_outlined
    : m == ThemeMode.dark
        ? Icons.dark_mode_outlined
        : Icons.brightness_auto;

String _themeLabel(ThemeMode m) => m == ThemeMode.light ? 'فاتح' : m == ThemeMode.dark ? 'غامق' : 'حسب النظام';

/* ------------------------------------------------------------------ */
/* Home                                                                */
/* ------------------------------------------------------------------ */

class HomePage extends StatelessWidget {
  final String name;
  final String address;
  final Function(Product, {int qty}) onAdd;
  final Function(Product) onOpen;
  final Function(Offer) onAddOffer;
  final Function(String) goProducts;
  final VoidCallback goOffers;
  final VoidCallback goAddress;

  const HomePage({
    super.key,
    required this.name,
    required this.address,
    required this.onAdd,
    required this.onOpen,
    required this.onAddOffer,
    required this.goProducts,
    required this.goOffers,
    required this.goAddress,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        InkWell(
          onTap: goAddress,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: .4)),
            ),
            child: Row(children: [
              Icon(Icons.delivery_dining_outlined, color: cs.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('التوصيل إلى', style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant)),
                  Text(address.isEmpty ? 'ضيف عنوان التوصيل' : address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: cs.onSurface)),
                ]),
              ),
              Icon(Icons.edit_outlined, size: 18, color: cs.primary),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2A171A) : wine,
            borderRadius: BorderRadius.circular(26),
          ),
          padding: const EdgeInsets.all(26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Image.asset('assets/icon/app_icon.png', width: 34, height: 34),
                const SizedBox(width: 10),
                Text(name, style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 18),
              const Text('لحوم ودواجن\nطازجة كل يوم', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, height: 1.35)),
              const SizedBox(height: 12),
              Text('ذبح يومي، مصنعات بلدية، ووزن صادق. اطلب عبر واتساب واستلم نفس اليوم.',
                  style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 13, height: 1.7)),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => goProducts('الكل'),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('تصفح المنتجات'),
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: wine),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            _Stat(icon: Icons.verified_outlined, title: 'طازج يومياً', value: '100%'),
            const SizedBox(width: 10),
            _Stat(icon: Icons.delivery_dining_outlined, title: 'توصيل', value: 'نفس اليوم'),
            const SizedBox(width: 10),
            _Stat(icon: Icons.inventory_2_outlined, title: 'منتجات', value: '${products.length}+'),
          ],
        ),
        const SizedBox(height: 22),
        Row(children: [
          _CategoryTile(icon: Icons.local_dining_outlined, label: 'دواجن', onTap: () => goProducts('دواجن')),
          const SizedBox(width: 10),
          _CategoryTile(icon: Icons.restaurant_outlined, label: 'لحوم', onTap: () => goProducts('لحوم')),
          const SizedBox(width: 10),
          _CategoryTile(icon: Icons.lunch_dining_outlined, label: 'مصنعات', onTap: () => goProducts('مصنعات')),
          const SizedBox(width: 10),
          _CategoryTile(icon: Icons.local_offer_outlined, label: 'عروض', onTap: goOffers),
        ]),
        const SizedBox(height: 26),
        _SectionTitle(title: 'الأكثر طلباً', action: 'كل المنتجات', onAction: () => goProducts('الكل')),
        const SizedBox(height: 12),
        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 6,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) => SizedBox(
              width: 154,
              child: _MiniProduct(product: products[i], onAdd: (p) => onAdd(p), onOpen: () => onOpen(products[i])),
            ),
          ),
        ),
        const SizedBox(height: 26),
        _SectionTitle(title: 'عروض الأسبوع', action: 'كل العروض', onAction: goOffers),
        const SizedBox(height: 4),
        ...offers.take(2).map((o) => _OfferTile(offer: o, onAdd: () => onAddOffer(o))),
        const SizedBox(height: 22),
        _SectionTitle(title: 'لماذا ابو سته؟'),
        const SizedBox(height: 8),
        _Reason(icon: Icons.verified_outlined, title: 'مذبوحات يومية', body: 'ما فيش مخزون قديم؛ المنتج بيوصلك طازج.'),
        _Reason(icon: Icons.inventory_2_outlined, title: 'وزن صادق', body: 'الوزن قدامك، بلا زيادة ولا نقص.'),
        _Reason(icon: Icons.local_shipping_outlined, title: 'طلب سهل', body: 'السلة بتتبعت لك على واتساب جاهزة.'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cs.secondaryContainer,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(children: [
            Icon(Icons.favorite_outline, color: cs.onSecondaryContainer, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'اضغط على أي منتج لتشوف تفاصيله، واحفظ المفضلة منه عشان تلاقيها بسرعة.',
                style: TextStyle(color: cs.onSecondaryContainer, fontSize: 12, height: 1.6),
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _CategoryTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .4)),
          ),
          child: Column(children: [
            Icon(icon, color: cs.primary, size: 22),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: cs.onSurface)),
          ]),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String title, value;
  const _Stat({required this.icon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: .4)),
        ),
        child: Column(children: [
          Icon(icon, color: cs.primary, size: 22),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: cs.onSurface), textAlign: TextAlign.center),
          Text(title, style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant), textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const _SectionTitle({required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(children: [
      Text(title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: cs.onSurface)),
      const Spacer(),
      if (action != null)
        TextButton(onPressed: onAction, child: Text(action!, style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800))),
    ]);
  }
}

class _MiniProduct extends StatelessWidget {
  final Product product;
  final Function(Product) onAdd;
  final VoidCallback onOpen;
  const _MiniProduct({required this.product, required this.onAdd, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(18),
      child: Card(
        elevation: 0,
        color: cs.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .4))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(13)),
              child: Icon(product.icon, color: cs.onPrimaryContainer, size: 24),
            ),
            const SizedBox(height: 12),
            Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: cs.onSurface)),
            const SizedBox(height: 2),
            Text('${product.price} ج.م', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: cs.primary)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => onAdd(product),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Text('إضافة', style: TextStyle(fontSize: 12)),
              ),
            ),
          ]),
        ),
      ),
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
      color: cs.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .35))),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: cs.secondaryContainer, child: Icon(Icons.local_offer_outlined, color: cs.onSecondaryContainer, size: 18)),
        title: Text(offer.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: cs.onSurface)),
        subtitle: Text(offer.desc, maxLines: 1, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
        trailing: FilledButton(
          onPressed: onAdd,
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
          child: Text('${offer.price} ج.م'),
        ),
      ),
    );
  }
}

class _Reason extends StatelessWidget {
  final IconData icon;
  final String title, body;
  const _Reason({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: cs.onSecondaryContainer, size: 20)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: cs.onSurface)),
          Text(body, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
        ])),
      ]),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Products                                                            */
/* ------------------------------------------------------------------ */

class ProductsPage extends StatefulWidget {
  final Function(Product, {int qty}) onAdd;
  final Function(Product) onOpen;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final ValueNotifier<String> categoryFilter;
  const ProductsPage({
    super.key,
    required this.onAdd,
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
    final filters = <String>[...categories, 'المفضلة'];
    var list = products.where((p) {
      final catOk = _category == 'الكل' ||
          (_category == 'المفضلة' ? widget.favorites.contains(p.name) : p.category == _category);
      final qOk = _query.isEmpty || p.name.contains(_query) || p.desc.contains(_query);
      return catOk && qOk;
    }).toList();
    if (_sort == 1) list.sort((a, b) => a.price.compareTo(b.price));
    if (_sort == 2) list.sort((a, b) => b.price.compareTo(a.price));
    if (_sort == 3) list.sort((a, b) => a.name.compareTo(b.name));

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: TextField(
          onChanged: (v) => setState(() => _query = v.trim()),
          decoration: InputDecoration(
            hintText: 'ابحث عن منتج...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => setState(() => _query = '')),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      SizedBox(
        height: 48,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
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
              labelStyle: TextStyle(color: selected ? cs.onPrimary : cs.onSurface, fontWeight: FontWeight.w700, fontSize: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .5))),
            );
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
        child: Row(children: [
          Text('${list.length} منتج', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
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
        ]),
      ),
      Expanded(
        child: list.isEmpty
            ? Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.search_off_outlined, size: 44, color: cs.outlineVariant),
                  const SizedBox(height: 12),
                  Text('لا توجد نتائج مطابقة', style: TextStyle(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => setState(() {
                      _query = '';
                      _category = 'الكل';
                    }),
                    child: const Text('عرض كل المنتجات'),
                  ),
                ]),
              )
            : GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemCount: list.length,
                itemBuilder: (_, i) => _ProductCard(
                  product: list[i],
                  isFavorite: widget.favorites.contains(list[i].name),
                  onFavorite: () => widget.onToggleFavorite(list[i].name),
                  onAdd: (p) => widget.onAdd(p),
                  onOpen: () => widget.onOpen(list[i]),
                ),
              ),
      ),
    ]);
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final Function(Product) onAdd;
  final VoidCallback onOpen;
  const _ProductCard({
    required this.product,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAdd,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .35))),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 46, height: 46, decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(14)), child: Icon(product.icon, color: cs.onPrimaryContainer)),
              const Spacer(),
              InkWell(
                onTap: onFavorite,
                child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? cs.primary : cs.outlineVariant, size: 20),
              ),
            ]),
            const SizedBox(height: 10),
            Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: cs.onSurface)),
            const SizedBox(height: 4),
            Text(product.desc, maxLines: 2, style: TextStyle(fontSize: 10, height: 1.5, color: cs.onSurfaceVariant)),
            const Spacer(),
            Text('${product.price} ج.م', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: cs.primary)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => onAdd(product),
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add, size: 16), SizedBox(width: 4), Text('إضافة', style: TextStyle(fontSize: 12))]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Product details                                                     */
/* ------------------------------------------------------------------ */

class ProductSheet extends StatefulWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final Function(Product, {int qty}) onAdd;
  const ProductSheet({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAdd,
  });

  @override
  State<ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<ProductSheet> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = widget.product;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(24)),
            child: Icon(p.icon, size: 42, color: cs.onPrimaryContainer),
          ),
        ),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: Text(p.name, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: cs.onSurface))),
          IconButton(
            onPressed: widget.onFavorite,
            icon: Icon(widget.isFavorite ? Icons.favorite : Icons.favorite_border, color: widget.isFavorite ? cs.primary : cs.onSurfaceVariant),
          ),
        ]),
        Text(p.category, style: TextStyle(fontSize: 11, color: cs.secondary, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Text(p.desc, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant, height: 1.7)),
        const SizedBox(height: 16),
        Row(children: [
          Text('${p.price} ج.م', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: cs.primary)),
          const Spacer(),
          Container(
            decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              IconButton(icon: const Icon(Icons.remove, size: 18), onPressed: () => setState(() => _qty = (_qty - 1).clamp(1, 99))),
              Text('$_qty', style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurface)),
              IconButton(icon: const Icon(Icons.add, size: 18), onPressed: () => setState(() => _qty = (_qty + 1).clamp(1, 99))),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () {
            widget.onAdd(p, qty: _qty);
            Navigator.pop(context);
          },
          icon: const Icon(Icons.shopping_bag_outlined),
          label: Text('إضافة للسلة · ${p.price * _qty} ج.م'),
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
        ),
      ]),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Offers                                                              */
/* ------------------------------------------------------------------ */

class OffersPage extends StatelessWidget {
  final Function(Offer) onAdd;
  const OffersPage({super.key, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('عروض الأسبوع', style: TextStyle(color: cs.onPrimaryContainer, fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text('كميات محدودة. انسخ الكود واطلب عبر واتساب.', style: TextStyle(color: cs.onPrimaryContainer.withValues(alpha: .8), fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 16),
        ...offers.map((o) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                elevation: 0,
                color: cs.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .35))),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Icon(Icons.local_offer_outlined, color: cs.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(o.name, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: cs.onSurface))),
                      Text('${o.price} ج.م', style: TextStyle(fontWeight: FontWeight.w900, color: cs.primary, fontSize: 16)),
                    ]),
                    const SizedBox(height: 8),
                    Text(o.desc, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                    const SizedBox(height: 14),
                    Row(children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: o.code));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم نسخ الكود ${o.code}')));
                          }
                        },
                        icon: const Icon(Icons.copy, size: 16),
                        label: Text('كود: ${o.code}'),
                        style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: () => onAdd(o),
                        style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        child: const Text('أضف للسلة'),
                      ),
                    ]),
                  ]),
                ),
              ),
            )),
      ],
    );
  }
}

/* ------------------------------------------------------------------ */
/* Orders                                                              */
/* ------------------------------------------------------------------ */

class OrdersPage extends StatelessWidget {
  final List<OrderRecord> orders;
  final Function(OrderRecord) onReorder;
  final VoidCallback onClear;
  const OrdersPage({super.key, required this.orders, required this.onReorder, required this.onClear});

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تفريغ سجل الطلبات؟'),
          content: const Text('هيتم حذف كل الطلبات المحفوظة على جهازك.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('تفريغ')),
          ],
        ),
      ),
    );
    if (ok == true) onClear();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            Icon(Icons.receipt_long_outlined, color: cs.onPrimaryContainer, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('طلباتك', style: TextStyle(color: cs.onPrimaryContainer, fontSize: 20, fontWeight: FontWeight.w900)),
                Text('${orders.length} طلب محفوظ على جهازك',
                    style: TextStyle(color: cs.onPrimaryContainer.withValues(alpha: .8), fontSize: 12)),
              ]),
            ),
            if (orders.isNotEmpty)
              IconButton(
                onPressed: () => _confirmClear(context),
                icon: Icon(Icons.delete_outline, color: cs.onPrimaryContainer),
                tooltip: 'تفريغ السجل',
              ),
          ]),
        ),
        const SizedBox(height: 16),
        if (orders.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 70),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.receipt_long_outlined, size: 52, color: cs.outlineVariant),
                const SizedBox(height: 14),
                Text('لسه مفيش طلبات', style: TextStyle(fontWeight: FontWeight.w800, color: cs.onSurface)),
                const SizedBox(height: 6),
                Text('أول طلبك هيظهر هنا، وتقدر تعيده بضغطة واحدة.',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
              ]),
            ),
          )
        else
          ...orders.map((o) => Card(
                elevation: 0,
                color: cs.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .35))),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text(o.id, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: cs.onSurface)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(8)),
                        child: Text(o.status, style: TextStyle(fontSize: 9, color: cs.onSecondaryContainer, fontWeight: FontWeight.w800)),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Text(o.date, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                    const SizedBox(height: 10),
                    Text(
                      o.items.map((i) => '${i.name} × ${i.qty}').join(' · '),
                      style: TextStyle(fontSize: 12, color: cs.onSurface),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      Text('${o.total} ج.م', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: cs.primary)),
                      const Spacer(),
                      OutlinedButton.icon(
                        onPressed: () => onReorder(o),
                        icon: const Icon(Icons.replay, size: 16),
                        label: const Text('إعادة الطلب'),
                        style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      ),
                    ]),
                  ]),
                ),
              )),
      ],
    );
  }
}

/* ------------------------------------------------------------------ */
/* Settings                                                            */
/* ------------------------------------------------------------------ */

class SettingsPage extends StatefulWidget {
  final String name, phone, address;
  final ThemeMode theme;
  final List<OrderRecord> orders;
  final ValueChanged<ThemeMode> onThemeChanged;
  final Function({required String name, required String phone, required String address}) onSave;
  const SettingsPage({
    super.key,
    required this.name,
    required this.phone,
    required this.address,
    required this.theme,
    required this.orders,
    required this.onThemeChanged,
    required this.onSave,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.name);
    _phone = TextEditingController(text: widget.phone);
    _address = TextEditingController(text: widget.address);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final text = 'جرّب تطبيق ابو سته للدواجن واللحوم والمصنعات · لحوم طازجة وطلب سريع عبر واتساب.';
    final url = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر فتح المشاركة')));
      }
    }
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم نسخ الكود $code')));
    }
  }

  Future<void> _contact(bool whatsapp) async {
    final digits = _phone.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ضيف رقم المحل أولاً')));
      return;
    }
    final url = Uri.parse(whatsapp ? 'https://wa.me/$digits' : 'tel:$digits');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر فتح التطبيق')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        Text('مظهر التطبيق', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: cs.onSurface)),
        const SizedBox(height: 10),
        ...ThemeMode.values.map((m) => Card(
              elevation: 0,
              color: cs.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: widget.theme == m ? cs.primary : cs.outlineVariant.withValues(alpha: .3))),
              child: ListTile(
                leading: Icon(_themeIcon(m), color: widget.theme == m ? cs.primary : cs.onSurfaceVariant),
                title: Text(_themeLabel(m), style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface)),
                trailing: widget.theme == m ? Icon(Icons.check_circle, color: cs.primary) : null,
                onTap: () => widget.onThemeChanged(m),
              ),
            )),
        const SizedBox(height: 24),
        Text('بيانات المحل', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: cs.onSurface)),
        const SizedBox(height: 10),
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'اسم المحل', prefixIcon: Icon(Icons.storefront_outlined))),
        const SizedBox(height: 12),
        TextField(controller: _phone, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'رقم واتساب (دولي بدون +)', prefixIcon: Icon(Icons.phone_outlined))),
        const SizedBox(height: 12),
        TextField(controller: _address, decoration: const InputDecoration(labelText: 'العنوان', prefixIcon: Icon(Icons.place_outlined))),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            widget.onSave(name: _name.text.trim(), phone: _phone.text.trim(), address: _address.text.trim());
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ البيانات')));
          },
          icon: const Icon(Icons.save_outlined),
          label: const Text('حفظ البيانات'),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _contact(true),
              icon: const Icon(Icons.chat_bubble_outline, size: 18),
              label: const Text('واتساب'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _contact(false),
              icon: const Icon(Icons.call_outlined, size: 18),
              label: const Text('اتصال'),
            ),
          ),
        ]),
        const SizedBox(height: 24),
        Card(
          elevation: 0,
          color: cs.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .3))),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.stars_outlined, color: cs.primary, size: 20),
                const SizedBox(width: 10),
                Text('نقاطك', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.onSurface)),
                const Spacer(),
                Text('${widget.orders.length * 10} نقطة', style: TextStyle(fontWeight: FontWeight.w900, color: cs.primary)),
              ]),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: ((widget.orders.length * 10) % 50) / 50,
                backgroundColor: cs.surfaceContainerHighest,
                color: cs.primary,
                minHeight: 6,
                borderRadius: BorderRadius.circular(6),
              ),
              const SizedBox(height: 8),
              Text('كل طلب يكسبك 10 نقاط · ${50 - ((widget.orders.length * 10) % 50)} نقطة للهدية الجاية',
                  style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: cs.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .3))),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.confirmation_number_outlined, color: cs.primary, size: 20),
                const SizedBox(width: 10),
                Text('كوبونات متاحة', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.onSurface)),
              ]),
              const SizedBox(height: 10),
              ...offers.map((o) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => _copyCode(o.code),
                      child: Row(children: [
                        Expanded(child: Text('${o.name} · ${o.code}', style: TextStyle(fontSize: 12, color: cs.onSurface))),
                        Icon(Icons.copy_outlined, size: 16, color: cs.primary),
                      ]),
                    ),
                  )),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _share,
          icon: const Icon(Icons.share_outlined, size: 18),
          label: const Text('مشاركة التطبيق'),
          style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        ),
        const SizedBox(height: 24),
        Card(
          elevation: 0,
          color: cs.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .3))),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              Image.asset('assets/icon/app_icon.png', width: 52, height: 52),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('ابو سته', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: cs.onSurface)),
                Text('دواجن · لحوم · مصنعات', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                Text('الإصدار 1.0', style: TextStyle(fontSize: 10, color: cs.outlineVariant)),
              ])),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Text('البيانات المحفوظة على جهازك فقط، والتطبيق لا يرسلها لأي جهة.',
            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
      ],
    );
  }
}

/* ------------------------------------------------------------------ */
/* Cart                                                                */
/* ------------------------------------------------------------------ */

class CartSheet extends StatefulWidget {
  final List<CartLine> lines;
  final int total;
  final String phone;
  final String address;
  final String shopName;
  final Function(Product, int) onQty;
  final VoidCallback onClear;
  final Function(List<CartLine>, int) onOrdered;
  const CartSheet({
    super.key,
    required this.lines,
    required this.total,
    required this.phone,
    required this.address,
    required this.shopName,
    required this.onQty,
    required this.onClear,
    required this.onOrdered,
  });

  @override
  State<CartSheet> createState() => _CartSheetState();
}

class _CartSheetState extends State<CartSheet> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _checkout(BuildContext context) async {
    final digits = widget.phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ضيف رقم واتساب للمحل من الإعدادات أولاً')),
      );
      return;
    }
    final buffer = StringBuffer('السلام عليكم، عايز أطلب من محل ${widget.shopName}:\n');
    for (final l in widget.lines) {
      buffer.writeln('• ${l.product.name} × ${l.qty} = ${l.qty * l.product.price} ج.م');
    }
    buffer.write('الإجمالي: ${widget.total} ج.م');
    if (widget.address.trim().isNotEmpty) {
      buffer.write('\nالعنوان: ${widget.address.trim()}');
    }
    if (_note.text.trim().isNotEmpty) {
      buffer.write('\nملاحظة: ${_note.text.trim()}');
    }
    final url = Uri.parse('https://wa.me/$digits?text=${Uri.encodeComponent(buffer.toString())}');
    try {
      final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (ok && context.mounted) {
        widget.onOrdered(List<CartLine>.from(widget.lines), widget.total);
        widget.onClear();
        Navigator.pop(context);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر فتح واتساب')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 42,
          height: 4,
          decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Text('سلة الطلب', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: cs.onSurface)),
          const Spacer(),
          if (widget.lines.isNotEmpty)
            TextButton(onPressed: widget.onClear, child: const Text('تفريغ')),
          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        ]),
        const SizedBox(height: 8),
        if (widget.lines.isEmpty)
          Padding(padding: const EdgeInsets.all(28), child: Text('السلة فارغة', style: TextStyle(color: cs.onSurfaceVariant)))
        else
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: widget.lines.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final l = widget.lines[i];
                return ListTile(
                  leading: CircleAvatar(backgroundColor: cs.primaryContainer, child: Icon(l.product.icon, color: cs.onPrimaryContainer, size: 18)),
                  title: Text(l.product.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: cs.onSurface)),
                  subtitle: Text('${l.product.price} ج.م', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(icon: const Icon(Icons.remove_circle_outline, size: 20), onPressed: () => widget.onQty(l.product, -1)),
                    Text('${l.qty}', style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurface)),
                    IconButton(icon: const Icon(Icons.add_circle_outline, size: 20), onPressed: () => widget.onQty(l.product, 1)),
                  ]),
                );
              },
            ),
          ),
        const SizedBox(height: 8),
        if (widget.lines.isNotEmpty)
          TextField(
            controller: _note,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: 'ملاحظة للطلب (اختياري)',
              prefixIcon: Icon(Icons.edit_note_outlined),
            ),
          ),
        const SizedBox(height: 12),
        Row(children: [
          const Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const Spacer(),
          Text('${widget.total} ج.م', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: cs.primary)),
        ]),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: widget.lines.isEmpty ? null : () => _checkout(context),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('إتمام الطلب عبر واتساب'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          ),
        ),
      ]),
    );
  }
}

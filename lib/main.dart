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
/* Theme — كحلي + ذهبي + كريمي                                         */
/* ------------------------------------------------------------------ */

const Color navy = Color(0xFF142C4C);
const Color navyDeep = Color(0xFF0B192E);
const Color gold = Color(0xFFC9A24B);
const Color goldSoft = Color(0xFFE7CE96);
const Color cream = Color(0xFFF8F6F1);
const Color ink = Color(0xFF1D2B3C);

const String facebookUrl = 'https://www.facebook.com/share/1HUZuyeeVz/';
const String defaultLocation = 'اسيوط الميدوب';
const String defaultDeliveryTime = 'يومياً من ٦ إلى ٩ مساءً';

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: navy,
    brightness: brightness,
    primary: dark ? goldSoft : navy,
    onPrimary: dark ? navyDeep : Colors.white,
    secondary: gold,
    onSecondary: navyDeep,
    surface: dark ? const Color(0xFF13233B) : Colors.white,
    onSurface: dark ? const Color(0xFFF1F4F9) : ink,
  ).copyWith(
    outlineVariant: dark ? const Color(0xFF2C4160) : const Color(0xFFE4DED2),
    surfaceContainerHighest: dark ? const Color(0xFF1C3050) : const Color(0xFFEEE9DE),
  );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Cairo',
    scaffoldBackgroundColor: dark ? navyDeep : cream,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: dark ? navyDeep : cream,
      titleTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 17,
        fontWeight: FontWeight.w900,
        color: scheme.onSurface,
      ),
      iconTheme: IconThemeData(color: scheme.onSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF13233B) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 13),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 13),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF10203A) : Colors.white,
      indicatorColor: dark ? const Color(0xFF274066) : const Color(0xFFE8E1D2),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700),
      ),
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
  final String image;
  final IconData icon;

  const Product(this.name, this.desc, this.category, this.price, this.image, this.icon);
}

const String _img = 'assets/products/';

final List<Product> products = [
  Product('دجاج كامل طازج', 'مذبوح يومياً، منظّف ومغلّف بعناية', 'دواجن', 24, '${_img}chicken_whole.jpeg', Icons.local_dining),
  Product('صدور دجاج', 'قطع كبيرة خالية من العظم، مثالية للشوي', 'دواجن', 38, '${_img}chicken_breast.jpg', Icons.restaurant_menu),
  Product('أفخاد دجاج', 'لحم غني بالعصارة، يصلح للفرن والشوي', 'دواجن', 32, '${_img}chicken_thighs.jpg', Icons.set_meal),
  Product('جناح دجاج', 'مناسب للشوي والقلي، متبّل حسب الطلب', 'دواجن', 28, '${_img}chicken_wings.jpg', Icons.outdoor_grill),
  Product('كبد دجاج', 'طازج ونظيف، وجبة خفيفة وسريعة', 'دواجن', 22, '${_img}chicken_liver.jpg', Icons.local_dining),
  Product('دجاج متبّل', 'بهارات خاصة، جاهز للشوي مباشرة', 'دواجن', 31, '${_img}chicken_marinated.jpg', Icons.outdoor_grill),
  Product('لحم عجل', 'قطع طازجة حسب الطلب، بوزن صادق', 'لحوم', 88, '${_img}beef.jpg', Icons.restaurant),
  Product('لحم ضاني', 'طري ومميز للعزائم والولائم', 'لحوم', 112, '${_img}lamb.jpg', Icons.set_meal),
  Product('كفتة بلدية', 'مفرومة يدوياً ومتبّلة، جاهزة للأسياخ', 'لحوم', 65, '${_img}kofta.jpg', Icons.outdoor_grill),
  Product('شيش طاووق', 'قطع متبّلة جاهزة للأسياخ', 'لحوم', 72, '${_img}shish_tawouk.jpg', Icons.outdoor_grill),
  Product('استيك بقري', 'قطع سميكة طازجة، حسب الطلب', 'لحوم', 125, '${_img}steak.jpg', Icons.restaurant),
  Product('لحم مفروم', 'نسبة دهون متوازنة، يُطحن يومياً', 'لحوم', 78, '${_img}minced_meat.jpg', Icons.local_dining),
  Product('سجق بلدي', 'مصنوع لدينا يومياً، نكهة بلدية', 'مصنعات', 55, '${_img}sausage.jpg', Icons.fastfood),
  Product('بسطرمة', 'مملّحة ومتبّلة، شرائح جاهزة', 'مصنعات', 72, '${_img}basturma.jpg', Icons.lunch_dining),
  Product('لحم مقدّد', 'شرائح رقيقة للإفطار', 'مصنعات', 66, '${_img}bacon.jpg', Icons.lunch_dining),
  Product('ناجتس دجاج', 'مقرمش، جاهز للقلي', 'مصنعات', 42, '${_img}nuggets.jpg', Icons.fastfood),
  Product('مرتديلا دجاج', 'شرائح جاهزة، طعم خفيف', 'مصنعات', 48, '${_img}mortadella.jpg', Icons.lunch_dining),
  Product('هوت دوج', 'للوجبات السريعة، جاهز للتحمير', 'مصنعات', 36, '${_img}hotdog.jpg', Icons.fastfood),
];

class Offer {
  final String name;
  final String desc;
  final String code;
  final int price;
  final String image;

  const Offer(this.name, this.desc, this.code, this.price, this.image);
}

final List<Offer> offers = [
  Offer('عزومة العائلة', 'دجاجتان + 1 كجم لحم + مصنعات', 'ABO10', 165, '${_img}chicken_whole.jpeg'),
  Offer('شوي مشكّل', 'شيش طاووق + كفتة + سجق', 'GRILL15', 189, '${_img}kofta.jpg'),
  Offer('غلة البيت', 'دجاج كامل + أرز + صلصة', 'HOME20', 59, '${_img}chicken_breast.jpg'),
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
  late String _location;
  late String _deliveryTime;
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
    _location = widget.prefs.getString('location') ?? defaultLocation;
    _deliveryTime = widget.prefs.getString('deliveryTime') ?? defaultDeliveryTime;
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

  void saveShop({
    required String name,
    required String phone,
    required String address,
    required String location,
    required String deliveryTime,
  }) {
    setState(() {
      _name = name.isEmpty ? 'ابو سته' : name;
      _phone = phone;
      _address = address;
      _location = location.isEmpty ? defaultLocation : location;
      _deliveryTime = deliveryTime.isEmpty ? defaultDeliveryTime : deliveryTime;
    });
    widget.prefs
      ..setString('name', _name)
      ..setString('phone', phone)
      ..setString('address', address)
      ..setString('location', _location)
      ..setString('deliveryTime', _deliveryTime);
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
          location: _location,
          deliveryTime: _deliveryTime,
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
/* Shared image widget                                                 */
/* ------------------------------------------------------------------ */

class ProductImage extends StatelessWidget {
  final Product product;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;

  const ProductImage({
    super.key,
    required this.product,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        product.image,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(
          width: width,
          height: height,
          color: cs.primaryContainer,
          alignment: Alignment.center,
          child: Icon(product.icon, size: 40, color: cs.onPrimaryContainer),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Shell                                                               */
/* ------------------------------------------------------------------ */

class ShopHome extends StatefulWidget {
  final String name, phone, address, location, deliveryTime;
  final ThemeMode theme;
  final Set<String> favorites;
  final List<OrderRecord> orders;
  final ValueChanged<ThemeMode> onThemeChanged;
  final Function({
    required String name,
    required String phone,
    required String address,
    required String location,
    required String deliveryTime,
  }) onShopChanged;
  final ValueChanged<String> onToggleFavorite;
  final Function(List<CartLine>, int) onOrdered;
  final VoidCallback onClearOrders;

  const ShopHome({
    super.key,
    required this.name,
    required this.phone,
    required this.address,
    required this.location,
    required this.deliveryTime,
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
    addToCart(Product(o.name, o.desc, 'عروض', o.price, o.image, Icons.local_offer_outlined));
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
            found = Product(o.name, o.desc, 'عروض', o.price, o.image, Icons.local_offer_outlined);
            break;
          }
        }
      }
      final product = found ?? Product(item.name, 'من طلب سابق', item.category, item.price, '${_img}chicken_whole.jpeg', Icons.shopping_bag_outlined);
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
          deliveryTime: widget.deliveryTime,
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
            location: widget.location,
            deliveryTime: widget.deliveryTime,
            phone: widget.phone,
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
            location: widget.location,
            deliveryTime: widget.deliveryTime,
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

Future<void> openLink(String url, BuildContext context, String errorText) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText)));
    }
  }
}

/* ------------------------------------------------------------------ */
/* Home                                                                */
/* ------------------------------------------------------------------ */

class HomePage extends StatelessWidget {
  final String name, address, location, deliveryTime, phone;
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
    required this.location,
    required this.deliveryTime,
    required this.phone,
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
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        InkWell(
          onTap: goAddress,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
            ),
            child: Row(children: [
              Icon(Icons.delivery_dining_outlined, color: gold, size: 21),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('التوصيل إلى ${address.isEmpty ? "—" : address}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                  Text(deliveryTime,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: cs.onSurface)),
                ]),
              ),
              Icon(Icons.edit_outlined, size: 18, color: cs.primary),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF183258), navyDeep]
                  : [navy, navyDeep],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
          child: Stack(
            children: [
              Positioned(
                left: -30,
                top: -30,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: gold.withValues(alpha: .22), width: 28),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Image.asset('assets/icon/app_icon.png', width: 32, height: 32),
                    const SizedBox(width: 10),
                    Text(name, style: const TextStyle(color: goldSoft, fontSize: 16, fontWeight: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 16),
                  const Text('لحوم ودواجن\nطازجة كل يوم',
                      style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900, height: 1.35)),
                  const SizedBox(height: 10),
                  Text('ذبح يومي، مصنعات بلدية، ووزن صادق. اطلب عبر واتساب واستلم من المندوب في الميعاد اللي تختاره.',
                      style: TextStyle(color: Colors.white.withValues(alpha: .74), fontSize: 12, height: 1.7)),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => goProducts('الكل'),
                    icon: const Icon(Icons.arrow_back_rounded, size: 17),
                    label: const Text('تصفح المنتجات'),
                    style: FilledButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: navyDeep,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _Stat(icon: Icons.verified_outlined, title: 'طازج يومياً', value: '100%'),
            const SizedBox(width: 9),
            _Stat(icon: Icons.schedule_outlined, title: 'وصول المندوب', value: 'ميعاد محدد'),
            const SizedBox(width: 9),
            _Stat(icon: Icons.inventory_2_outlined, title: 'منتجات', value: '${products.length}'),
          ],
        ),
        const SizedBox(height: 24),
        _SectionTitle(title: 'تسوّق حسب النوع'),
        const SizedBox(height: 12),
        Row(children: [
          _CategoryTile(product: products[0], label: 'دواجن', onTap: () => goProducts('دواجن')),
          const SizedBox(width: 9),
          _CategoryTile(product: products[6], label: 'لحوم', onTap: () => goProducts('لحوم')),
          const SizedBox(width: 9),
          _CategoryTile(product: products[12], label: 'مصنعات', onTap: () => goProducts('مصنعات')),
          const SizedBox(width: 9),
          _CategoryTile(product: products[9], label: 'عروض', onTap: goOffers),
        ]),
        const SizedBox(height: 26),
        _SectionTitle(title: 'الأكثر طلباً', action: 'كل المنتجات', onAction: () => goProducts('الكل')),
        const SizedBox(height: 12),
        SizedBox(
          height: 208,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 6,
            separatorBuilder: (_, __) => const SizedBox(width: 11),
            itemBuilder: (_, i) => SizedBox(
              width: 152,
              child: _MiniProduct(product: products[i], onAdd: onAdd, onOpen: () => onOpen(products[i])),
            ),
          ),
        ),
        const SizedBox(height: 26),
        _DeliveryCard(
          location: location,
          deliveryTime: deliveryTime,
          phone: phone,
        ),
        const SizedBox(height: 26),
        _SectionTitle(title: 'عروض الأسبوع', action: 'كل العروض', onAction: goOffers),
        const SizedBox(height: 4),
        ...offers.take(2).map((o) => _OfferTile(offer: o, onAdd: () => onAddOffer(o))),
        const SizedBox(height: 22),
        _SectionTitle(title: 'لماذا ابو سته؟'),
        const SizedBox(height: 6),
        _Reason(icon: Icons.verified_outlined, title: 'مذبوحات يومية', body: 'ما فيش مخزون قديم؛ المنتج بيوصلك طازج.'),
        _Reason(icon: Icons.inventory_2_outlined, title: 'وزن صادق', body: 'الوزن قدّامك، بلا زيادة ولا نقص.'),
        _Reason(icon: Icons.local_shipping_outlined, title: 'طلب سهل', body: 'السلة بتتبعت لك على واتساب جاهزة.'),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Product product;
  final String label;
  final VoidCallback onTap;
  const _CategoryTile({required this.product, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
          ),
          child: Column(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(product.image, width: 46, height: 46, fit: BoxFit.cover),
            ),
            const SizedBox(height: 7),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: cs.onSurface)),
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
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
        ),
        child: Column(children: [
          Icon(icon, color: gold, size: 20),
          const SizedBox(height: 7),
          Text(value, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: cs.onSurface), textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(title, style: TextStyle(fontSize: 9, color: cs.onSurfaceVariant), textAlign: TextAlign.center),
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
      Container(width: 4, height: 20, decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 9),
      Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: cs.onSurface)),
      const Spacer(),
      if (action != null)
        TextButton(onPressed: onAction, child: Text(action!, style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800, fontSize: 12))),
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
    return Card(
      elevation: 0,
      color: cs.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6))),
      child: InkWell(
        onTap: onOpen,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            ProductImage(product: product, height: 104, width: double.infinity, borderRadius: BorderRadius.zero),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: navyDeep.withValues(alpha: .78), borderRadius: BorderRadius.circular(8)),
                child: Text(product.category, style: const TextStyle(color: goldSoft, fontSize: 9, fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5, color: cs.onSurface)),
              const SizedBox(height: 3),
              Text(product.desc, maxLines: 2, style: TextStyle(fontSize: 9.5, height: 1.45, color: cs.onSurfaceVariant)),
              const SizedBox(height: 7),
              Row(children: [
                Text('${product.price} ج.م', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: cs.primary)),
                const Spacer(),
                Ink(
                  decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(9)),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                    icon: const Icon(Icons.add, size: 17),
                    color: cs.onPrimary,
                    onPressed: () => onAdd(product),
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  final String location, deliveryTime, phone;
  const _DeliveryCard({required this.location, required this.deliveryTime, required this.phone});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withValues(alpha: .45)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(11)),
            child: const Icon(Icons.delivery_dining_outlined, color: gold, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('التوصيل والمندوب', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.onSurface)),
              Text('نوصّل لكل أسيوط', style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        _DeliveryRow(icon: Icons.place_outlined, label: 'موقع المحل', value: location),
        const SizedBox(height: 8),
        _DeliveryRow(icon: Icons.schedule_outlined, label: 'ميعاد وصول المندوب', value: deliveryTime),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => openLink(facebookUrl, context, 'تعذر فتح فيسبوك'),
              icon: const Icon(Icons.facebook, size: 17),
              label: const Text('صفحة فيسبوك', style: TextStyle(fontSize: 11)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: FilledButton.icon(
              onPressed: digits.isEmpty
                  ? null
                  : () => openLink('https://wa.me/$digits', context, 'تعذر فتح واتساب'),
              icon: const Icon(Icons.chat_bubble_outline, size: 16),
              label: const Text('اتصل بنا', style: TextStyle(fontSize: 11)),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _DeliveryRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _DeliveryRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(children: [
      Icon(icon, size: 17, color: cs.primary),
      const SizedBox(width: 8),
      Text('$label: ', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
      Expanded(
        child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: cs.onSurface)),
      ),
    ]);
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6))),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(offer.image, width: 50, height: 50, fit: BoxFit.cover),
        ),
        title: Text(offer.name, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: cs.onSurface)),
        subtitle: Text(offer.desc, maxLines: 1, style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant)),
        trailing: FilledButton(
          onPressed: onAdd,
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
          child: Text('${offer.price} ج.م', style: const TextStyle(fontSize: 11)),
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
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: gold, size: 19)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: cs.onSurface)),
          Text(body, style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant)),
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
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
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
        height: 44,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 18),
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
              labelStyle: TextStyle(color: selected ? cs.onPrimary : cs.onSurface, fontWeight: FontWeight.w800, fontSize: 11),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6))),
            );
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 2),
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
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.70,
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
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6))),
      child: InkWell(
        onTap: onOpen,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            ProductImage(product: product, height: 125, width: double.infinity, borderRadius: BorderRadius.zero),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: navyDeep.withValues(alpha: .78), borderRadius: BorderRadius.circular(8)),
                child: Text(product.category, style: const TextStyle(color: goldSoft, fontSize: 9, fontWeight: FontWeight.w800)),
              ),
            ),
            Positioned(
              top: 6,
              left: 6,
              child: CircleAvatar(
                backgroundColor: cs.surface.withValues(alpha: .9),
                radius: 17,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? const Color(0xFFD05252) : cs.onSurfaceVariant, size: 17),
                  onPressed: onFavorite,
                ),
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: cs.onSurface)),
              const SizedBox(height: 5),
              Text(product.desc, maxLines: 2, minLines: 2,
                  style: TextStyle(fontSize: 10, height: 1.55, color: cs.onSurfaceVariant)),
              const SizedBox(height: 9),
              Row(children: [
                Text('${product.price} ج.م', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.primary)),
                const Spacer(),
                FilledButton(
                  onPressed: () => onAdd(product),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: const Size(0, 32),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.add, size: 14),
                    SizedBox(width: 3),
                    Text('إضافة', style: TextStyle(fontSize: 10)),
                  ]),
                ),
              ]),
            ]),
          ),
        ]),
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
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 26),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(
            child: Container(width: 42, height: 4,
                decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(4))),
          ),
          const SizedBox(height: 14),
          Stack(children: [
            ProductImage(product: p, height: 220, width: double.infinity, borderRadius: BorderRadius.circular(22)),
            Positioned(
              top: 10,
              left: 10,
              child: CircleAvatar(
                backgroundColor: cs.surface.withValues(alpha: .92),
                child: IconButton(
                  icon: Icon(widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: widget.isFavorite ? const Color(0xFFD05252) : cs.onSurfaceVariant),
                  onPressed: widget.onFavorite,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            Container(width: 4, height: 22, decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(4))),
            const SizedBox(width: 9),
            Expanded(child: Text(p.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: cs.onSurface))),
          ]),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(8)),
            child: Text(p.category, style: TextStyle(fontSize: 10, color: cs.primary, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 14),
          Text('الوصف', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: cs.onSurface)),
          const SizedBox(height: 6),
          Text(p.desc, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant, height: 1.8)),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 12),
          Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('السعر', style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant)),
              Text('${p.price * _qty} ج.م', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: cs.primary)),
            ]),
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
      ),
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
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(colors: [navy, navyDeep], begin: Alignment.topRight, end: Alignment.bottomLeft),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('عروض الأسبوع', style: TextStyle(color: goldSoft, fontSize: 21, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text('كميات محدودة. انسخ الكود واطلب عبر واتساب.',
                style: TextStyle(color: Colors.white.withValues(alpha: .72), fontSize: 11)),
          ]),
        ),
        const SizedBox(height: 16),
        ...offers.map((o) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                elevation: 0,
                color: cs.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6))),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(o.image, width: 62, height: 62, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(o.name, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.onSurface)),
                        const SizedBox(height: 4),
                        Text(o.desc, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11)),
                      ])),
                      Text('${o.price} ج.م', style: TextStyle(fontWeight: FontWeight.w900, color: cs.primary, fontSize: 14)),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: o.code));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم نسخ الكود ${o.code}')));
                          }
                        },
                        icon: const Icon(Icons.copy, size: 15),
                        label: Text('كود: ${o.code}', style: const TextStyle(fontSize: 11)),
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
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(colors: [navy, navyDeep], begin: Alignment.topRight, end: Alignment.bottomLeft),
          ),
          child: Row(children: [
            const Icon(Icons.receipt_long_outlined, color: goldSoft, size: 25),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('طلباتك', style: TextStyle(color: goldSoft, fontSize: 19, fontWeight: FontWeight.w900)),
                Text('${orders.length} طلب محفوظ على جهازك',
                    style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 11)),
              ]),
            ),
            if (orders.isNotEmpty)
              IconButton(
                onPressed: () => _confirmClear(context),
                icon: const Icon(Icons.delete_outline, color: goldSoft),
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
                Text('لسه مفيش طلبات', style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurface)),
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6))),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text(o.id, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: cs.onSurface)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(8)),
                        child: Text(o.status, style: TextStyle(fontSize: 9, color: cs.primary, fontWeight: FontWeight.w800)),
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
  final String name, phone, address, location, deliveryTime;
  final ThemeMode theme;
  final List<OrderRecord> orders;
  final ValueChanged<ThemeMode> onThemeChanged;
  final Function({
    required String name,
    required String phone,
    required String address,
    required String location,
    required String deliveryTime,
  }) onSave;
  const SettingsPage({
    super.key,
    required this.name,
    required this.phone,
    required this.address,
    required this.location,
    required this.deliveryTime,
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
  late final TextEditingController _location;
  late final TextEditingController _deliveryTime;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.name);
    _phone = TextEditingController(text: widget.phone);
    _address = TextEditingController(text: widget.address);
    _location = TextEditingController(text: widget.location);
    _deliveryTime = TextEditingController(text: widget.deliveryTime);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _location.dispose();
    _deliveryTime.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final text = 'جرّب تطبيق ابو سته للدواجن واللحوم والمصنعات · لحوم طازجة وطلب سريع عبر واتساب.';
    await openLink('https://wa.me/?text=${Uri.encodeComponent(text)}', context, 'تعذر فتح المشاركة');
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
    await openLink(whatsapp ? 'https://wa.me/$digits' : 'tel:$digits', context, 'تعذر فتح التطبيق');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        _SettingsHeader(title: 'مظهر التطبيق', icon: Icons.palette_outlined),
        const SizedBox(height: 10),
        ...ThemeMode.values.map((m) => Card(
              elevation: 0,
              color: cs.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: widget.theme == m ? cs.primary : cs.outlineVariant.withValues(alpha: .6))),
              child: ListTile(
                leading: Icon(_themeIcon(m), color: widget.theme == m ? cs.primary : cs.onSurfaceVariant),
                title: Text(_themeLabel(m), style: TextStyle(fontWeight: FontWeight.w800, color: cs.onSurface)),
                trailing: widget.theme == m ? Icon(Icons.check_circle, color: cs.primary) : null,
                onTap: () => widget.onThemeChanged(m),
              ),
            )),
        const SizedBox(height: 24),
        _SettingsHeader(title: 'بيانات المحل والتوصيل', icon: Icons.storefront_outlined),
        const SizedBox(height: 10),
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'اسم المحل', prefixIcon: Icon(Icons.storefront_outlined))),
        const SizedBox(height: 12),
        TextField(controller: _phone, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr,
            decoration: const InputDecoration(labelText: 'رقم واتساب (دولي بدون +)', prefixIcon: Icon(Icons.phone_outlined))),
        const SizedBox(height: 12),
        TextField(controller: _address, decoration: const InputDecoration(labelText: 'عنوان التوصيل', prefixIcon: Icon(Icons.place_outlined))),
        const SizedBox(height: 12),
        TextField(controller: _location, decoration: const InputDecoration(labelText: 'موقع المحل', prefixIcon: Icon(Icons.my_location_outlined))),
        const SizedBox(height: 12),
        TextField(controller: _deliveryTime, decoration: const InputDecoration(labelText: 'ميعاد وصول المندوب', prefixIcon: Icon(Icons.schedule_outlined))),
        const SizedBox(height: 8),
        const Text('ميعاد وصول المندوب بيظهر للمشترين، ويتضاف لرسالة الطلب على واتساب.',
            style: TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () {
            widget.onSave(
              name: _name.text.trim(),
              phone: _phone.text.trim(),
              address: _address.text.trim(),
              location: _location.text.trim(),
              deliveryTime: _deliveryTime.text.trim(),
            );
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
              icon: const Icon(Icons.chat_bubble_outline, size: 17),
              label: const Text('واتساب', style: TextStyle(fontSize: 11)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _contact(false),
              icon: const Icon(Icons.call_outlined, size: 17),
              label: const Text('اتصال', style: TextStyle(fontSize: 11)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => openLink(facebookUrl, context, 'تعذر فتح فيسبوك'),
              icon: const Icon(Icons.facebook, size: 17),
              label: const Text('فيسبوك', style: TextStyle(fontSize: 11)),
            ),
          ),
        ]),
        const SizedBox(height: 24),
        _SettingsHeader(title: 'المكافآت', icon: Icons.stars_outlined),
        const SizedBox(height: 10),
        Card(
          elevation: 0,
          color: cs.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6))),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.stars_outlined, color: gold, size: 20),
                const SizedBox(width: 10),
                Text('نقاطك', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.onSurface)),
                const Spacer(),
                Text('${widget.orders.length * 10} نقطة', style: TextStyle(fontWeight: FontWeight.w900, color: cs.primary)),
              ]),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: ((widget.orders.length * 10) % 50) / 50,
                backgroundColor: cs.surfaceContainerHighest,
                color: gold,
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6))),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.confirmation_number_outlined, color: gold, size: 20),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant.withValues(alpha: .6))),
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
        const Text('البيانات المحفوظة على جهازك فقط، والتطبيق لا يرسلها لأي جهة.',
            style: TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SettingsHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(children: [
      Icon(icon, color: gold, size: 19),
      const SizedBox(width: 8),
      Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: cs.onSurface)),
    ]);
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
  final String deliveryTime;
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
    required this.deliveryTime,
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
    buffer.write('\nmيعاد وصول المندوب: ${widget.deliveryTime.trim()}');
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
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(l.product.image, width: 42, height: 42, fit: BoxFit.cover),
                  ),
                  title: Text(l.product.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: cs.onSurface)),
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
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.schedule_outlined, color: gold, size: 16),
          const SizedBox(width: 6),
          Expanded(child: Text('وصول المندوب: ${widget.deliveryTime}',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant))),
        ]),
        const SizedBox(height: 8),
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

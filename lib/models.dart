import 'dart:convert';

const String remoteCatalogUrl =
    'https://raw.githubusercontent.com/01099724657mm-ship-it/abu-sitta-data/main/app-data.json';

class Announcement {
  final String id;
  final String title;
  final String body;
  final String createdAt;
  final String postUrl;
  final String image;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.postUrl,
    required this.image,
  });

  factory Announcement.fromJson(Map<String, dynamic> j) => Announcement(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? 'جديد من أبو سته').toString(),
        body: (j['body'] ?? '').toString(),
        createdAt: (j['createdAt'] ?? '').toString(),
        postUrl: (j['postUrl'] ??
                j['facebookUrl'] ??
                'https://www.facebook.com/share/1EuhjjjeBj/')
            .toString(),
        image: (j['image'] ?? '').toString(),
      );
}

class Product {
  final String id;
  final String name;
  final String desc;
  final String category;
  final String unit;
  final int price;
  final String image;
  final bool popular;
  final bool available;
  final List<String> images;
  final String ingredients;
  final String allergens;
  final String storageInstructions;
  final String productionDate;
  final String expiryDate;

  const Product({
    required this.id,
    required this.name,
    required this.desc,
    required this.category,
    required this.unit,
    required this.price,
    required this.image,
    this.popular = false,
    this.available = true,
    this.images = const [],
    this.ingredients = '',
    this.allergens = '',
    this.storageInstructions = '',
    this.productionDate = '',
    this.expiryDate = '',
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: (j['id'] ?? j['name'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        desc: (j['desc'] ?? '').toString(),
        category: (j['category'] ?? 'أخرى').toString(),
        unit: (j['unit'] ?? 'كيلو').toString(),
        price: (j['price'] as num?)?.toInt() ?? 0,
        image: (j['image'] ?? 'assets/products/chicken_whole.jpeg').toString(),
        popular: j['popular'] == true,
        available: j['available'] != false,
        images: (j['images'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList(),
        ingredients: (j['ingredients'] ?? '').toString(),
        allergens: (j['allergens'] ?? '').toString(),
        storageInstructions: (j['storageInstructions'] ?? '').toString(),
        productionDate: (j['productionDate'] ?? '').toString(),
        expiryDate: (j['expiryDate'] ?? '').toString(),
      );
}

const double maxOrderWeightKg = 30000;
const int maxOrderUnits = 30000;

/// Returns the weight covered by a product's listed base price, or null when
/// the product is sold as a countable package rather than by weight.
double? productBaseWeightKg(String unit) {
  final normalized = unit.trim().toLowerCase();
  if (normalized.contains('نصف كيلو')) return 0.5;
  if (normalized.contains('ربع كيلو')) return 0.25;
  if (normalized.contains('ثلاثة أرباع كيلو')) return 0.75;
  final grams = RegExp(r'^(\d+(?:\.\d+)?)\s*جرام$').firstMatch(normalized);
  if (grams != null) return double.tryParse(grams.group(1)!)! / 1000;
  if (normalized.contains('كيلو') || normalized == 'kg') return 1;
  return null;
}

/// Weight in kg represented by one cart unit with the selected weight option.
double? selectedProductWeightKg(String unit, String option) {
  final baseWeight = productBaseWeightKg(unit);
  if (baseWeight == null) return null;
  final label = option.split('·').first.trim().toLowerCase();
  final grams = RegExp(r'^(\d+(?:\.\d+)?)\s*جرام').firstMatch(label);
  if (grams != null) return double.tryParse(grams.group(1)!)! / 1000;
  final kilos = RegExp(r'^(\d+(?:\.\d+)?)\s*كيلو').firstMatch(label);
  if (kilos != null) return double.tryParse(kilos.group(1)!)!;
  return baseWeight;
}

int productPriceForSelection(Product product, String option) {
  final baseWeight = productBaseWeightKg(product.unit);
  final selectedWeight = selectedProductWeightKg(product.unit, option);
  if (baseWeight == null || selectedWeight == null || baseWeight <= 0) {
    return product.price;
  }
  return (product.price * selectedWeight / baseWeight).round();
}

/// Maps the normalized unit stored by the admin app (kg/pack/piece) back to
/// the Arabic label used across the customer catalog.
String serverUnitLabel(String unit) {
  final normalized = unit.trim().toLowerCase();
  if (normalized == 'kg') return 'كيلو';
  if (normalized == 'pack') return 'باقة';
  if (normalized == 'piece') return 'قطعة';
  return unit;
}

const _normalizedUnits = {'kg', 'pack', 'piece'};

/// Prefers the base catalog's rich unit label (نصف كيلو, باقة, ...) when the
/// server only carries the normalized admin value (kg/pack/piece).
String _mergedUnit(String serverUnit, String? baseUnit) {
  final trimmed = serverUnit.trim();
  if (_normalizedUnits.contains(trimmed.toLowerCase()) &&
      baseUnit != null &&
      baseUnit.trim().isNotEmpty) {
    return baseUnit;
  }
  return serverUnitLabel(trimmed);
}

/// Overlays the live database rows maintained by the admin app onto the
/// GitHub catalog file. Server rows win for prices, names and availability,
/// while display-only details the database does not store (images, rich unit
/// labels, extra galleries) are carried over from the matching base entry.
/// When a server list is empty (blocked or offline) the base list is kept.
Map<String, dynamic> mergeServerCatalog({
  required Map<String, dynamic> base,
  List<dynamic> products = const [],
  List<dynamic> offers = const [],
  List<dynamic> announcements = const [],
  List<dynamic> categories = const [],
  List<dynamic> coupons = const [],
  List<dynamic> deliveryZones = const [],
  List<dynamic> deliveryOptions = const [],
  List<dynamic> deliverySlots = const [],
  String? deliveryTime,
  num? deliveryFee,
  num? freeDeliveryAbove,
}) {
  final merged = Map<String, dynamic>.from(base);

  final baseProductsById = <String, Map<String, dynamic>>{};
  for (final entry in base['products'] as List<dynamic>? ?? const []) {
    if (entry is! Map) continue;
    final row = Map<String, dynamic>.from(entry);
    final id = (row['id'] ?? row['name'] ?? '').toString();
    if (id.isNotEmpty) baseProductsById[id] = row;
  }

  final serverProducts = <Map<String, dynamic>>[];
  for (final entry in products) {
    if (entry is! Map) continue;
    final row = Map<String, dynamic>.from(entry);
    final id = (row['sku'] ?? '').toString();
    final name = (row['name'] ?? '').toString().trim();
    if (name.isEmpty) continue;
    final baseProduct = baseProductsById[id];
    final serverCategory =
        ((row['categories'] as Map?)?['name'] ?? '').toString().trim();
    final image = (row['image'] ?? '').toString();
    merged['products'] = serverProducts;
    serverProducts.add({
      'id': id,
      'name': name,
      'desc': (row['description'] ?? baseProduct?['desc'] ?? '').toString(),
      'category': serverCategory.isNotEmpty
          ? serverCategory
          : (baseProduct?['category'] ?? 'أخرى').toString(),
      'unit': _mergedUnit(
          row['unit']?.toString() ?? '', baseProduct?['unit']?.toString()),
      'price': (row['sale_price'] as num?)?.round() ?? 0,
      'image': image.isNotEmpty
          ? image
          : (baseProduct?['image'] ?? 'assets/products/chicken_whole.jpeg')
              .toString(),
      'popular': row['is_featured'] == true,
      'available': row['is_available'] != false,
      if (baseProduct != null && baseProduct['images'] is List)
        'images': baseProduct['images'],
      if (baseProduct?['ingredients'] != null)
        'ingredients': baseProduct!['ingredients'],
      if (baseProduct?['allergens'] != null)
        'allergens': baseProduct!['allergens'],
      if (baseProduct?['storageInstructions'] != null)
        'storageInstructions': baseProduct!['storageInstructions'],
      if (baseProduct?['productionDate'] != null)
        'productionDate': baseProduct!['productionDate'],
      if (baseProduct?['expiryDate'] != null)
        'expiryDate': baseProduct!['expiryDate'],
    });
  }
  if (serverProducts.isNotEmpty) merged['products'] = serverProducts;

  if (offers.isNotEmpty) {
    final baseOffersByName = <String, Map<String, dynamic>>{};
    for (final entry in base['offers'] as List<dynamic>? ?? const []) {
      if (entry is! Map) continue;
      final row = Map<String, dynamic>.from(entry);
      final name = (row['name'] ?? '').toString().trim();
      if (name.isNotEmpty) baseOffersByName[name] = row;
    }
    final serverOffers = <Map<String, dynamic>>[];
    for (final entry in offers) {
      if (entry is! Map) continue;
      final row = Map<String, dynamic>.from(entry);
      final name = (row['name'] ?? '').toString().trim();
      if (name.isEmpty) continue;
      final baseOffer = baseOffersByName[name];
      final image = (row['image_path'] ?? '').toString();
      serverOffers.add({
        'id': (row['id'] ?? name).toString(),
        'name': name,
        'desc': (row['description'] ?? baseOffer?['desc'] ?? '').toString(),
        'code': (row['code'] ?? '').toString().trim().isNotEmpty
            ? row['code'].toString()
            : (baseOffer?['code'] ?? '').toString(),
        'price': (row['sale_price'] as num?)?.round() ?? 0,
        'oldPrice': (row['old_price'] as num?)?.round() ?? 0,
        'image': image.isNotEmpty
            ? image
            : (baseOffer?['image'] ?? 'assets/products/chicken_whole.jpeg')
                .toString(),
      });
    }
    if (serverOffers.isNotEmpty) merged['offers'] = serverOffers;
  }

  if (announcements.isNotEmpty) {
    final serverNews = <Map<String, dynamic>>[];
    final seenTitles = <String>{};
    for (final entry in announcements) {
      if (entry is! Map) continue;
      final row = Map<String, dynamic>.from(entry);
      final title = (row['title'] ?? '').toString().trim();
      if (title.isEmpty || !seenTitles.add(title)) continue;
      serverNews.add({
        'id': (row['id'] ?? title).toString(),
        'title': title,
        'body': (row['body'] ?? '').toString(),
        'createdAt': (row['published_at'] ?? '').toString(),
        'postUrl': (row['target_url'] ?? '').toString(),
        'image': (row['image_path'] ?? '').toString(),
      });
      if (serverNews.length >= 20) break;
    }
    if (serverNews.isNotEmpty) merged['announcements'] = serverNews;
  }

  final serverCategories = <String>[];
  for (final entry in categories) {
    if (entry is! Map) continue;
    final name = (entry['name'] ?? '').toString().trim();
    if (name.isNotEmpty) serverCategories.add(name);
  }
  if (serverCategories.isNotEmpty) {
    merged['categories'] = ['الكل', ...serverCategories.toSet()];
  }

  if (coupons.isNotEmpty) {
    merged['coupons'] = [
      for (final entry in coupons)
        if (entry is Map)
          {
            'code': (entry['code'] ?? entry['label'] ?? '').toString(),
            'discountPercent': entry['discountPercent'] ??
                entry['discount_percent'] ??
                entry['discount'] ??
                0,
            'label': (entry['label'] ?? entry['code'] ?? '').toString(),
          },
    ];
  }
  if (deliveryZones.isNotEmpty) merged['deliveryZones'] = deliveryZones;
  if (deliveryOptions.isNotEmpty) merged['deliveryOptions'] = deliveryOptions;
  final slotLabels = [
    for (final slot in deliverySlots)
      if (slot.toString().trim().isNotEmpty) slot.toString().trim(),
  ];
  if (slotLabels.isNotEmpty) merged['deliverySlots'] = slotLabels;
  if (deliveryTime != null && deliveryTime.trim().isNotEmpty) {
    merged['deliveryTime'] = deliveryTime.trim();
  }
  if (deliveryFee != null) merged['deliveryFee'] = deliveryFee.round();
  if (freeDeliveryAbove != null) {
    merged['freeDeliveryAbove'] = freeDeliveryAbove.round();
  }

  if (merged['version'] == null) merged['version'] = 99;
  return merged;
}

class Offer {
  final String id;
  final String name;
  final String desc;
  final String code;
  final int price;
  final int oldPrice;
  final String image;

  const Offer({
    required this.id,
    required this.name,
    required this.desc,
    required this.code,
    required this.price,
    required this.oldPrice,
    required this.image,
  });

  factory Offer.fromJson(Map<String, dynamic> j) => Offer(
        id: (j['id'] ?? j['name'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        desc: (j['desc'] ?? '').toString(),
        code: (j['code'] ?? '').toString(),
        price: (j['price'] as num?)?.toInt() ?? 0,
        oldPrice: (j['oldPrice'] as num?)?.toInt() ?? 0,
        image: (j['image'] ?? 'assets/products/chicken_whole.jpeg').toString(),
      );
}

class Coupon {
  final String code;
  final int discountPercent;
  final String label;

  const Coupon({
    required this.code,
    required this.discountPercent,
    required this.label,
  });

  factory Coupon.fromJson(Map<String, dynamic> j) => Coupon(
        code: (j['code'] ?? '').toString().trim().toUpperCase(),
        discountPercent: (j['discountPercent'] as num?)?.toInt() ?? 0,
        label: (j['label'] ?? '').toString(),
      );
}

class DeliveryZone {
  final String id;
  final String name;
  final int fee;
  final int minimumOrder;

  const DeliveryZone({
    required this.id,
    required this.name,
    required this.fee,
    required this.minimumOrder,
  });

  factory DeliveryZone.fromJson(Map<String, dynamic> j) => DeliveryZone(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        fee: (j['fee'] as num?)?.toInt() ?? 0,
        minimumOrder: (j['minimumOrder'] as num?)?.toInt() ?? 0,
      );
}

class DeliveryOption {
  final String id;
  final String zoneId;
  final String label;

  const DeliveryOption({
    required this.id,
    required this.zoneId,
    required this.label,
  });

  factory DeliveryOption.fromJson(Map<String, dynamic> j) => DeliveryOption(
        id: (j['id'] ?? '').toString(),
        zoneId: (j['zoneId'] ?? '').toString(),
        label: (j['label'] ?? '').toString(),
      );
}

class ShopCatalog {
  final int version;
  final String updatedAt;
  final String appName;
  final String tagline;
  final String heroTitle;
  final String heroBody;
  final String about;
  final String phone;
  final String location;
  final String facebookUrl;
  final String deliveryTime;
  final int deliveryFee;
  final int freeDeliveryAbove;
  final List<String> deliverySlots;
  final List<DeliveryZone> deliveryZones;
  final List<DeliveryOption> deliveryOptions;
  final List<String> categories;
  final List<Product> products;
  final List<Offer> offers;
  final List<Coupon> coupons;

  const ShopCatalog({
    required this.version,
    required this.updatedAt,
    required this.appName,
    required this.tagline,
    required this.heroTitle,
    required this.heroBody,
    required this.about,
    required this.phone,
    required this.location,
    required this.facebookUrl,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.freeDeliveryAbove,
    required this.deliverySlots,
    required this.deliveryZones,
    required this.deliveryOptions,
    required this.categories,
    required this.products,
    required this.offers,
    required this.coupons,
  });

  factory ShopCatalog.fromJson(Map<String, dynamic> j) {
    final slots = (j['deliverySlots'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList() ??
        const [
          'أقرب وقت (خلال ساعة)',
          'اليوم ٢:٠٠ م - ٤:٠٠ م',
          'اليوم ٤:٠٠ م - ٦:٠٠ م',
          'اليوم ٦:٠٠ م - ٩:٠٠ م',
          'غداً ١٠:٠٠ ص - ١:٠٠ م',
        ];
    final cats = (j['categories'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList() ??
        const ['الكل', 'دواجن', 'لحوم', 'مصنعات'];
    final zones = (j['deliveryZones'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => DeliveryZone.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.id.isNotEmpty)
        .toList();
    final options = (j['deliveryOptions'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => DeliveryOption.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.id.isNotEmpty)
        .toList();
    final labels = options.map((e) => e.label).toSet().toList();

    return ShopCatalog(
      version: (j['version'] as num?)?.toInt() ?? 1,
      updatedAt: (j['updatedAt'] ?? '').toString(),
      appName: (() {
        final value = (j['appName'] ?? '').toString().trim();
        return value.isEmpty || value.toUpperCase() == 'BASIT'
            ? 'ابو سته'
            : value;
      })(),
      tagline: (j['tagline'] ?? 'دواجن · لحوم · مصنعات').toString(),
      heroTitle: (j['heroTitle'] ?? 'لحوم ودواجن\nطازجة كل يوم').toString(),
      heroBody: (j['heroBody'] ??
              'ذبح يومي ومصنعات بلدية بوزن صادق. اطلب من التطبيق وحدد ميعاد وصول المندوب اللي يناسبك في أسيوط.')
          .toString(),
      about: (j['about'] ?? '').toString(),
      phone: (j['phone'] ?? '201120893349').toString(),
      location:
          (j['location'] ?? 'الميدوب، خلف مستشفى الشاملة، أسيوط').toString(),
      facebookUrl:
          (j['facebookUrl'] ?? 'https://www.facebook.com/share/1EuhjjjeBj/')
              .toString(),
      deliveryTime:
          (j['deliveryTime'] ?? 'يومياً من ٢ ظهراً إلى ١٠ مساءً').toString(),
      deliveryFee: (j['deliveryFee'] as num?)?.toInt() ?? 15,
      freeDeliveryAbove: (j['freeDeliveryAbove'] as num?)?.toInt() ?? 350,
      deliverySlots: labels.isEmpty ? slots : labels,
      deliveryZones: zones,
      deliveryOptions: options,
      categories: cats,
      products: ((j['products'] as List<dynamic>?) ?? [])
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .where((p) => p.available)
          .toList(),
      offers: ((j['offers'] as List<dynamic>?) ?? [])
          .map((e) => Offer.fromJson(e as Map<String, dynamic>))
          .toList(),
      coupons: ((j['coupons'] as List<dynamic>?) ?? [])
          .map((e) => Coupon.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static ShopCatalog fallback() {
    final catalog = jsonDecode(defaultShopJson) as Map<String, dynamic>;
    return ShopCatalog.fromJson({
      ...catalog,
      'products': const <dynamic>[],
      'offers': const <dynamic>[],
      'coupons': const <dynamic>[],
    });
  }
}

class CartLine {
  final Product product;
  int qty;
  final String option;
  final int unitPrice;
  CartLine(this.product, this.qty, {this.option = '', int? unitPrice})
      : unitPrice = unitPrice ?? product.price;

  String get key => option.isEmpty ? product.name : '${product.name} ($option)';
}

class OrderItem {
  final String name;
  final String category;
  final int qty;
  final int price;
  final String unit;
  const OrderItem(this.name, this.category, this.qty, this.price,
      {this.unit = 'كيلو'});

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'qty': qty,
        'price': price,
        'unit': unit,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        (json['name'] ?? '').toString(),
        (json['category'] ?? '').toString(),
        (json['qty'] as num?)?.toInt() ?? 1,
        (json['price'] as num?)?.toInt() ?? 0,
        unit: (json['unit'] ?? 'كيلو').toString(),
      );
}

class OrderRecord {
  final String id;
  final String date;
  final List<OrderItem> items;
  final int subtotal;
  final int deliveryFee;
  final int discount;
  final int total;
  final String customerName;
  final String customerPhone;
  final String address;
  final String deliverySlot;
  final String note;
  final String serverStatus; // raw status from the store server, '' if local.
  final int
      step; // 0: تم الاستلام, 1: جاري التجهيز, 2: المندوب في الطريق, 3: تم التسليم
  // Live driver position, present once the driver is out for delivery.
  final double? driverLat;
  final double? driverLng;
  final String driverLocAt; // ISO timestamp of the last position update, ''.
  // Driver rating for this order, 1..5, set by the customer after delivery.
  final int? driverRating;
  // The assigned delivery driver's user id, '' when none (e.g. store handed
  // the order over without the driver app).
  final String driverId;
  // Driver identity + lifetime stats, filled by my_orders for rated cards.
  final String driverName;
  final String driverAvatar;
  final double? driverAvg;
  final int driverCount;

  const OrderRecord({
    required this.id,
    required this.date,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.deliverySlot,
    required this.note,
    this.serverStatus = '',
    this.step = 0,
    this.driverLat,
    this.driverLng,
    this.driverLocAt = '',
    this.driverRating,
    this.driverId = '',
    this.driverName = '',
    this.driverAvatar = '',
    this.driverAvg,
    this.driverCount = 0,
  });

  bool get hasDriverLocation =>
      driverLat != null && driverLng != null;

  OrderRecord copyWith({int? step, String? id, int? driverRating}) => OrderRecord(
        id: id ?? this.id,
        date: date,
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        discount: discount,
        total: total,
        customerName: customerName,
        customerPhone: customerPhone,
        address: address,
        deliverySlot: deliverySlot,
        note: note,
        serverStatus: serverStatus,
        step: step ?? this.step,
        driverLat: driverLat,
        driverLng: driverLng,
        driverLocAt: driverLocAt,
        driverRating: driverRating,
        driverId: driverId,
        driverName: driverName,
        driverAvatar: driverAvatar,
        driverAvg: driverAvg,
        driverCount: driverCount,
      );

  /// Human status for a raw server status code.
  static String serverStatusLabel(String status) {
    final s = status.toLowerCase();
    if (s.contains('cancel') || s.contains('reject')) return 'ملغي';
    if (s.contains('out') || s.contains('way') || s.contains('driver')) {
      return stageLabels[2];
    }
    if (s.contains('deliver')) return stageLabels[3];
    if (s.contains('prepar') ||
        s.contains('confirm') ||
        s.contains('process') ||
        s.contains('accept') ||
        s.contains('ready') ||
        s.contains('packing')) {
      return stageLabels[1];
    }
    return stageLabels[0];
  }

  static int serverStatusStep(String status) {
    final s = status.toLowerCase();
    if (s.contains('cancel') || s.contains('reject')) return 0;
    if (s.contains('out') || s.contains('way') || s.contains('driver')) {
      return 2;
    }
    if (s.contains('deliver')) return 3;
    if (s.contains('prepar') ||
        s.contains('confirm') ||
        s.contains('process') ||
        s.contains('accept') ||
        s.contains('ready') ||
        s.contains('packing')) {
      return 1;
    }
    return 0;
  }

  /// Builds a record from a `my_orders()` server row.
  factory OrderRecord.fromServerRow(Map<String, dynamic> row) {
    final status = (row['status'] ?? '').toString();
    final items =
        ((row['items'] as List<dynamic>?) ?? []).whereType<Map>().map((raw) {
      final item = Map<String, dynamic>.from(raw);
      return OrderItem(
        (item['name'] ?? item['product'] ?? 'منتج').toString(),
        '',
        ((item['qty'] ?? item['count'] ?? 1) as num).toInt(),
        ((item['price'] ?? item['line_total'] ?? item['unit_price'] ?? 0)
                as num)
            .toInt(),
        unit: (item['unit'] ?? 'كيلو').toString(),
      );
    }).toList();
    final createdAt = DateTime.tryParse(
      (row['createdAt'] ?? row['created_at'] ?? '').toString(),
    )?.toLocal();
    String date = '';
    if (createdAt != null) {
      date = '${createdAt.day}/${createdAt.month}/${createdAt.year} '
          '${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}';
    }
    final addressLine = (row['address'] ?? '').toString().trim();
    final city = (row['city'] ?? '').toString().trim();
    return OrderRecord(
      id: (row['id'] ?? '').toString(),
      date: date,
      items: items,
      subtotal: (row['subtotal'] as num?)?.toInt() ?? 0,
      deliveryFee: (row['deliveryFee'] as num?)?.toInt() ?? 0,
      discount: (row['discount'] as num?)?.toInt() ?? 0,
      total: (row['total'] as num?)?.toInt() ?? 0,
      customerName: '',
      customerPhone: '',
      address: [addressLine, city]
          .where((part) => part.isNotEmpty)
          .join('، '),
      deliverySlot: (row['deliverySlot'] ?? '').toString(),
      note: (row['note'] ?? '').toString(),
      serverStatus: status,
      step: OrderRecord.serverStatusStep(status),
      driverLat: (row['driverLat'] as num?)?.toDouble(),
      driverLng: (row['driverLng'] as num?)?.toDouble(),
      driverLocAt: (row['driverLocAt'] ?? '').toString(),
      driverRating: (row['driverRating'] as num?)?.toInt(),
      driverId: (row['driverId'] ?? '').toString(),
      driverName: (row['driverName'] ?? '').toString(),
      driverAvatar: (row['driverAvatar'] ?? '').toString(),
      driverAvg: (row['driverAvg'] as num?)?.toDouble(),
      driverCount: (row['driverCount'] as num?)?.toInt() ?? 0,
    );
  }

  static const List<String> stageLabels = [
    'تم استلام الطلب',
    'جاري التجهيز',
    'المندوب في الطريق',
    'تم التسليم',
  ];

  String get statusLabel => serverStatus.isEmpty
      ? stageLabels[step.clamp(0, stageLabels.length - 1)]
      : serverStatusLabel(serverStatus);

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'items': items.map((i) => i.toJson()).toList(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'discount': discount,
        'total': total,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'address': address,
        'deliverySlot': deliverySlot,
        'note': note,
        'step': step,
        if (driverLat != null) 'driverLat': driverLat,
        if (driverLng != null) 'driverLng': driverLng,
        'driverLocAt': driverLocAt,
        if (driverRating != null) 'driverRating': driverRating,
        'driverId': driverId,
        'driverName': driverName,
        'driverAvatar': driverAvatar,
        if (driverAvg != null) 'driverAvg': driverAvg,
        'driverCount': driverCount,
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) => OrderRecord(
        id: (json['id'] ?? '').toString(),
        date: (json['date'] ?? '').toString(),
        items: ((json['items'] as List<dynamic>?) ?? [])
            .map((i) => OrderItem.fromJson(i as Map<String, dynamic>))
            .toList(),
        subtotal: (json['subtotal'] as num?)?.toInt() ??
            (json['total'] as num?)?.toInt() ??
            0,
        deliveryFee: (json['deliveryFee'] as num?)?.toInt() ?? 0,
        discount: (json['discount'] as num?)?.toInt() ?? 0,
        total: (json['total'] as num?)?.toInt() ?? 0,
        customerName: (json['customerName'] ?? '').toString(),
        customerPhone: (json['customerPhone'] ?? '').toString(),
        address: (json['address'] ?? '').toString(),
        deliverySlot: (json['deliverySlot'] ?? 'أقرب وقت').toString(),
        note: (json['note'] ?? '').toString(),
        step: (json['step'] as num?)?.toInt() ?? 0,
        driverLat: (json['driverLat'] as num?)?.toDouble(),
        driverLng: (json['driverLng'] as num?)?.toDouble(),
        driverLocAt: (json['driverLocAt'] ?? '').toString(),
        driverRating: (json['driverRating'] as num?)?.toInt(),
        driverId: (json['driverId'] ?? '').toString(),
        driverName: (json['driverName'] ?? '').toString(),
        driverAvatar: (json['driverAvatar'] ?? '').toString(),
        driverAvg: (json['driverAvg'] as num?)?.toDouble(),
        driverCount: (json['driverCount'] as num?)?.toInt() ?? 0,
      );
}

String nowLabel() {
  final d = DateTime.now();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

const String defaultShopJson = '''
{
  "version": 2,
  "updatedAt": "2026-11-28T12:26:00Z",
  "appName": "ابو سته",
  "tagline": "دواجن · لحوم · مصنعات",
  "heroTitle": "لحوم ودواجن\\nطازجة كل يوم",
  "heroBody": "ذبح يومي ومصنعات بلدية بوزن صادق. اطلب من التطبيق وحدد ميعاد وصول المندوب اللي يناسبك في أسيوط.",
  "about": "محل أبو سته في الميدوب - أسيوط: نختار اللحوم بعناية، نذبح الدواجن يومياً، ونجهّز المصنعات في نفس اليوم لتصلك طازجة.",
  "phone": "201120893349",
  "location": "الميدوب، خلف مستشفى الشاملة، أسيوط",
  "facebookUrl": "https://www.facebook.com/share/1HUZuyeeVz/",
  "deliveryTime": "يومياً من ٢ ظهراً إلى ١٠ مساءً",
  "deliveryFee": 15,
  "freeDeliveryAbove": 350,
  "deliverySlots": [
    "أقرب وقت (خلال ساعة)",
    "اليوم ٢:٠٠ م - ٤:٠٠ م",
    "اليوم ٤:٠٠ م - ٦:٠٠ م",
    "اليوم ٦:٠٠ م - ٩:٠٠ م",
    "غداً ١٠:٠٠ ص - ١:٠٠ م"
  ],
  "categories": ["الكل", "لحوم بلدي", "لحوم مستوردة", "فراخ كاملة", "صدور وأجنحة", "قطع الدواجن", "كفتة وسجق", "مشويات ومصنعات", "مفرزنات", "باقات العائلة"],
  "products": [
    {"id":"p1","name":"دجاجة كاملة طازجة","desc":"دجاجة كاملة مذبوحة ومنظفة ومغلّفة بعناية","category":"فراخ كاملة","unit":"كيلو","price":98,"image":"assets/products/chicken_whole.jpeg","popular":true,"available":true},
    {"id":"p2","name":"صدور دجاج بانيه","desc":"فيليه صدور صافي خالي من العظم وجاهز للتحضير","category":"صدور وأجنحة","unit":"كيلو","price":195,"image":"assets/products/chicken_breast.jpg","popular":true,"available":true},
    {"id":"p3","name":"أفخاذ دجاج طازجة","desc":"لحم غني بالعصارة مناسب للفرن والشوي والصواني","category":"قطع الدواجن","unit":"كيلو","price":115,"image":"assets/products/chicken_thighs.jpg","popular":true,"available":true},
    {"id":"p4","name":"أجنحة دجاج","desc":"مناسبة للشوي والقلي المقرمش","category":"صدور وأجنحة","unit":"كيلو","price":85,"image":"assets/products/chicken_wings.jpg","popular":false,"available":true},
    {"id":"p5","name":"كبد وقوانص طازجة","desc":"طازجة ومنظّفة يومياً","category":"قطع الدواجن","unit":"كيلو","price":105,"image":"assets/products/chicken_liver.jpg","popular":false,"available":true},
    {"id":"p6","name":"دجاج متبّل للشوي","desc":"تتبيلة خاصة جاهزة على الشواية أو الفرن","category":"مشويات ومصنعات","unit":"كيلو","price":145,"image":"assets/products/chicken_marinated.jpg","popular":true,"available":true},
    {"id":"p7","name":"لحم عجل بلدي","desc":"قطع بلدي طازجة ومشفّاة حسب الطلب","category":"لحوم بلدي","unit":"كيلو","price":390,"image":"assets/products/beef.jpg","popular":true,"available":true},
    {"id":"p8","name":"لحم ضاني بلدي","desc":"طري ومميز للعزائم والفتة والمشويات","category":"لحوم بلدي","unit":"كيلو","price":430,"image":"assets/products/lamb.jpg","popular":false,"available":true},
    {"id":"p9","name":"كفتة بلدية متبّلة","desc":"مفرومة ومصبّعة بخلطة الحاتي جاهزة للشوي","category":"كفتة وسجق","unit":"كيلو","price":310,"image":"assets/products/kofta.jpg","popular":true,"available":true},
    {"id":"p10","name":"شيش طاووق متبّل","desc":"قطع دجاج متبّلة طرية جاهزة للأسياخ","category":"مشويات ومصنعات","unit":"كيلو","price":195,"image":"assets/products/shish_tawouk.jpg","popular":false,"available":true},
    {"id":"p11","name":"ستيك بقري طازج","desc":"شرائح طازجة سريعة التسوية","category":"لحوم مستوردة","unit":"كيلو","price":420,"image":"assets/products/steak.jpg","popular":false,"available":true},
    {"id":"p12","name":"لحم مفروم بلدي","desc":"مفروم طازج يومياً بنسبة دهون متوازنة","category":"لحوم بلدي","unit":"كيلو","price":360,"image":"assets/products/minced_meat.jpg","popular":false,"available":true},
    {"id":"p13","name":"سجق شرقي بلدي","desc":"مصنوع في المحل يومياً بلحم وبهارات أصلية","category":"كفتة وسجق","unit":"كيلو","price":295,"image":"assets/products/sausage.jpg","popular":true,"available":true},
    {"id":"p14","name":"بسطرمة بلدية","desc":"مملّحة ومعتّقة بعناية وشرائح رفيعة","category":"مفرزنات","unit":"نصف كيلو","price":240,"image":"assets/products/basturma.jpg","popular":false,"available":true},
    {"id":"p15","name":"لحم مدخّن شرائح","desc":"شرائح رقيقة جاهزة للفطار والسندوتشات","category":"مفرزنات","unit":"نصف كيلو","price":185,"image":"assets/products/bacon.jpg","popular":false,"available":true},
    {"id":"p16","name":"ناجتس دجاج مقرمش","desc":"خلطة دجاج بغطاء ذهبي جاهزة للقلي","category":"مشويات ومصنعات","unit":"كيلو","price":165,"image":"assets/products/nuggets.jpg","popular":false,"available":true},
    {"id":"p17","name":"مرتديلا دجاج","desc":"شرائح ناعمة بطعم خفيف ومميز","category":"مفرزنات","unit":"نصف كيلو","price":110,"image":"assets/products/mortadella.jpg","popular":false,"available":true},
    {"id":"p18","name":"هوت دوج بقري","desc":"جاهز للتحمير والسندوتشات السريعة","category":"مفرزنات","unit":"كيلو","price":175,"image":"assets/products/hotdog.jpg","popular":false,"available":true},
    {"id":"p19","name":"ريش ضاني طازجة","desc":"ريش ضاني بلدي مقطعة للمشاوي والفرن","category":"لحوم بلدي","unit":"كيلو","price":480,"image":"assets/products/lamb.jpg","popular":true,"available":true},
    {"id":"p20","name":"مكعبات لحمة للطبيخ","desc":"قطع متوازنة نظيفة للطواجن والمرق","category":"لحوم بلدي","unit":"كيلو","price":375,"image":"assets/products/beef.jpg","popular":false,"available":true},
    {"id":"p21","name":"كبدة عجل طازجة","desc":"كبدة نظيفة ومقطعة حسب الطلب","category":"لحوم بلدي","unit":"كيلو","price":320,"image":"assets/products/beef.jpg","popular":false,"available":true},
    {"id":"p22","name":"برجر لحمة منزلي","desc":"برجر بلدي متبل جاهز للشوي","category":"كفتة وسجق","unit":"كيلو","price":300,"image":"assets/products/kofta.jpg","popular":true,"available":true},
    {"id":"p23","name":"كوردون بلو دجاج","desc":"صدور دجاج محشوة جاهزة للقلي والفرن","category":"مشويات ومصنعات","unit":"كيلو","price":290,"image":"assets/products/chicken_breast.jpg","popular":false,"available":true},
    {"id":"p24","name":"بانيه دجاج متبل","desc":"شرائح دجاج متبلة ومغطاة جاهزة للتحمير","category":"مشويات ومصنعات","unit":"كيلو","price":220,"image":"assets/products/chicken_breast.jpg","popular":true,"available":true},
    {"id":"p25","name":"بوكس العيلة الكبير","desc":"دجاجتان + 2 كيلو لحمة بلدي + 2 كيلو مصنعات","category":"باقات العائلة","unit":"باقة","price":1450,"image":"assets/products/chicken_whole.jpeg","popular":true,"available":true},
    {"id":"p26","name":"بوكس الدواجن الأسبوعي","desc":"دجاجة كاملة + صدور + أفخاذ + أجنحة","category":"باقات العائلة","unit":"باقة","price":620,"image":"assets/products/chicken_whole.jpeg","popular":false,"available":true}
  ],
  "offers": [
    {"id":"o1","name":"بوكس عزومة العائلة","desc":"٢ دجاجة كاملة + ١ كجم لحم عجل + ١ كجم سجق بلدي","code":"ABO10","price":790,"oldPrice":880,"image":"assets/products/chicken_whole.jpeg"},
    {"id":"o2","name":"بوكس المشويات","desc":"١ كجم كفتة بلدية + ١ كجم شيش طاووق + نصف كجم سجق","code":"GRILL15","price":595,"oldPrice":655,"image":"assets/products/kofta.jpg"},
    {"id":"o3","name":"بوكس توفير البيت","desc":"١ كجم بانيه + ١ كجم مفروم بلدي + نصف كجم ناجتس","code":"HOME20","price":580,"oldPrice":635,"image":"assets/products/chicken_breast.jpg"}
  ],
  "coupons": [
    {"code":"ABO10","discountPercent":10,"label":"خصم 10% على إجمالي الطلب"},
    {"code":"GRILL15","discountPercent":15,"label":"خصم 15% على طلبات المشويات"},
    {"code":"HOME20","discountPercent":12,"label":"خصم 12% لطلبات البيت"}
  ]
}
''';

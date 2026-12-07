import 'package:flutter_test/flutter_test.dart';
import 'package:abu_sitta/models.dart';

Map<String, dynamic> baseCatalog() => {
      'version': 7,
      'appName': 'ابو سته',
      'categories': ['الكل', 'دواجن'],
      'coupons': [
        {'code': 'ABO10', 'discountPercent': 10, 'label': 'خصم 10%'},
      ],
      'products': [
        {
          'id': 'p1',
          'name': 'دجاجة كاملة طازجة',
          'desc': 'الوصف القديم',
          'category': 'دواجن',
          'unit': 'كيلو',
          'price': 98,
          'image': 'assets/products/chicken_whole.jpeg',
          'popular': true,
          'available': true,
          'images': ['a.jpg', 'b.jpg'],
        },
      ],
      'offers': [
        {
          'id': 'o1',
          'name': 'بوكس عزومة العائلة',
          'desc': 'وصف قديم',
          'code': 'ABO10',
          'price': 790,
          'oldPrice': 880,
          'image': 'assets/products/chicken_whole.jpeg',
        },
      ],
      'announcements': [
        {'id': 'n1', 'title': 'خبر قديم', 'body': '', 'createdAt': '', 'postUrl': '', 'image': ''},
      ],
    };

void main() {
  test('server rows win for price and availability but keep base imagery',
      () {
    final merged = mergeServerCatalog(
      base: baseCatalog(),
      products: [
        {
          'sku': 'p1',
          'name': 'دجاجة كاملة طازجة',
          'description': 'وصف جديد من الأدمن',
          'unit': 'kg',
          'sale_price': 105,
          'is_available': false,
          'is_featured': false,
          'categories': {'name': 'فراخ كاملة'},
        },
      ],
    );
    final product = merged['products'].single as Map<String, dynamic>;
    expect(product['price'], 105);
    expect(product['available'], isFalse);
    expect(product['popular'], isFalse);
    expect(product['desc'], 'وصف جديد من الأدمن');
    expect(product['image'], 'assets/products/chicken_whole.jpeg');
    expect(product['unit'], 'كيلو');
    expect(product['images'], ['a.jpg', 'b.jpg']);
    // Coupons have no server table, so the base list survives.
    expect((merged['coupons'] as List).length, 1);
  });

  test('empty server lists leave the base catalog untouched', () {
    final base = baseCatalog();
    final merged = mergeServerCatalog(base: base);
    expect((merged['products'] as List).length, 1);
    expect((merged['products'].first as Map)['id'], 'p1');
    expect((merged['offers'] as List).length, 1);
    expect((merged['announcements'] as List).length, 1);
    expect(merged['categories'], base['categories']);
  });

  test('server-only products fall back to normalized unit labels', () {
    final merged = mergeServerCatalog(
      base: baseCatalog(),
      products: [
        {
          'sku': 'new-1',
          'name': 'منتج مضاف من الأدمن',
          'description': '',
          'unit': 'pack',
          'sale_price': 55.4,
          'is_available': true,
          'is_featured': true,
        },
      ],
    );
    final product = merged['products'].single as Map<String, dynamic>;
    expect(product['id'], 'new-1');
    expect(product['unit'], 'باقة');
    expect(product['price'], 55);
    expect(product['category'], 'أخرى');
  });

  test('admin products deleted from the database disappear from the store',
      () {
    final merged = mergeServerCatalog(
      base: baseCatalog(),
      products: [
        {
          'sku': 'p1',
          'name': 'دجاجة كاملة طازجة',
          'unit': 'kg',
          'sale_price': 105,
          'is_available': true,
        },
      ],
    );
    expect((merged['products'] as List).length, 1);
    final other = mergeServerCatalog(
      base: baseCatalog(),
      products: [
        {
          'sku': 'zz',
          'name': 'منتج بديل',
          'unit': 'kg',
          'sale_price': 90,
          'is_available': true,
        },
      ],
    );
    expect(
      (other['products'] as List).every((p) => (p as Map)['id'] != 'p1'),
      isTrue,
    );
  });

  test('server offers override by name and keep base fallbacks', () {
    final merged = mergeServerCatalog(
      base: baseCatalog(),
      offers: [
        {
          'id': 'srv-o1',
          'name': 'بوكس عزومة العائلة',
          'description': 'وصف العرض الجديد',
          'code': '',
          'sale_price': 750,
          'old_price': 900,
          'image_path': '',
        },
      ],
    );
    final offer = merged['offers'].single as Map<String, dynamic>;
    expect(offer['price'], 750);
    expect(offer['oldPrice'], 900);
    expect(offer['code'], 'ABO10');
    expect(offer['image'], 'assets/products/chicken_whole.jpeg');
  });

  test('server announcements are deduplicated by title, newest first', () {
    final merged = mergeServerCatalog(
      base: baseCatalog(),
      announcements: [
        {
          'id': 'a2',
          'title': 'عرض جديد',
          'body': 'نص',
          'published_at': '2026-12-02T10:00:00Z',
          'target_url': 'https://x.com',
        },
        {
          'id': 'a3',
          'title': 'عرض جديد',
          'body': 'تكرار من نشر قديم',
          'published_at': '2026-12-01T10:00:00Z',
        },
      ],
    );
    final news = merged['announcements'] as List;
    expect(news.length, 1);
    expect((news.first as Map)['id'], 'a2');
  });

  test('server categories replace the base list with الكل first', () {
    final merged = mergeServerCatalog(
      base: baseCatalog(),
      categories: [
        {'name': 'دواجن'},
        {'name': 'لحوم'},
        {'name': 'دواجن'},
      ],
    );
    expect(merged['categories'], ['الكل', 'دواجن', 'لحوم']);
  });

  test('merged catalog parses into ShopCatalog', () {
    final merged = mergeServerCatalog(
      base: baseCatalog(),
      products: [
        {
          'sku': 'p1',
          'name': 'دجاجة كاملة طازجة',
          'description': 'وصف جديد',
          'unit': 'kg',
          'sale_price': 105,
          'is_available': true,
          'is_featured': true,
          'categories': {'name': 'فراخ كاملة'},
        },
      ],
    );
    final catalog = ShopCatalog.fromJson(merged);
    expect(catalog.version, 7);
    expect(catalog.appName, 'ابو سته');
    expect(catalog.products.single.price, 105);
    expect(catalog.products.single.category, 'فراخ كاملة');
    expect(catalog.coupons.single.code, 'ABO10');
  });

  test('server-only catalog still parses with defaults', () {
    final merged = mergeServerCatalog(
      base: const {},
      products: [
        {
          'sku': 'p9',
          'name': 'منتج',
          'unit': 'piece',
          'sale_price': 10,
          'is_available': true,
        },
      ],
    );
    final catalog = ShopCatalog.fromJson(merged);
    expect(catalog.version, 99);
    expect(catalog.products.single.unit, 'قطعة');
    expect(catalog.appName, 'ابو سته');
  });

  test('server coupons and delivery config reach the checkout', () {
    final merged = mergeServerCatalog(
      base: const {},
      coupons: [
        {'code': 'HOME20', 'discountPercent': 20, 'label': 'خصم البيت'},
      ],
      deliveryZones: [
        {
          'id': 'z1',
          'name': 'الميدوب وأسيوط',
          'fee': 35,
          'minimumOrder': 150,
        },
      ],
      deliveryOptions: [
        {'id': 's1', 'zoneId': 'z1', 'label': 'اليوم ٢:٠٠ م - ٤:٠٠ م'},
      ],
      deliveryFee: 35,
      freeDeliveryAbove: 400,
    );
    final catalog = ShopCatalog.fromJson(merged);
    expect(catalog.coupons.single.code, 'HOME20');
    expect(catalog.coupons.single.discountPercent, 20);
    expect(catalog.deliveryZones.single.fee, 35);
    expect(catalog.deliveryOptions.single.zoneId, 'z1');
    expect(catalog.deliveryFee, 35);
    expect(catalog.freeDeliveryAbove, 400);
  });

  test('server order rows map to tracking records', () {
    final record = OrderRecord.fromServerRow({
      'id': 'ord-1',
      'status': 'out_for_delivery',
      'total': 260,
      'subtotal': 225,
      'discount': 20,
      'deliveryFee': 35,
      'createdAt': '2026-12-06T12:00:00Z',
      'items': [
        {'name': 'دجاجة كاملة', 'qty': 2, 'price': 105},
      ],
    });
    expect(record.step, 2);
    expect(record.statusLabel, 'المندوب في الطريق');
    expect(record.total, 260);
    expect(record.items.single.name, 'دجاجة كاملة');
  });
}

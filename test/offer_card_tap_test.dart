import 'package:abu_sitta/models.dart';
import 'package:abu_sitta/pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tapping the offer card body opens the product details',
      (tester) async {
    final offersCalled = <Offer>[];
    final catalog = ShopCatalog.fromJson(const {
      'products': [],
      'offers': [
        {
          'id': 'o1',
          'name': 'بوكس عزومة العائلة',
          'desc': '٢ دجاجة كاملة + ١ كجم لحم عجل',
          'code': '',
          'price': 790,
          'oldPrice': 880,
          'image': 'assets/products/chicken_whole.jpeg',
        }
      ],
    });

    await tester.pumpWidget(MaterialApp(
      home: OffersPage(
        catalog: catalog,
        onAddOffer: (o) => offersCalled.add(o),
        onRefresh: () async {},
        onBrowse: () {},
        onBack: () {},
        theme: ThemeMode.light,
        onThemeChanged: (_) {},
        onOpenCart: () {},
        onOpenNotifications: () {},
        cartCount: 0,
        unreadAnnouncements: 0,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('بوكس عزومة العائلة'), findsOneWidget);

    await tester.tap(find.text('بوكس عزومة العائلة'));
    await tester.pumpAndSettle();

    expect(offersCalled, hasLength(1),
        reason:
            'tapping the card body (not the button) must open the offer details');
  });

  testWidgets('tapping the quantity button still opens the product details',
      (tester) async {
    final offersCalled = <Offer>[];
    final catalog = ShopCatalog.fromJson(const {
      'products': [],
      'offers': [
        {
          'id': 'o1',
          'name': 'بوكس المشويات',
          'desc': '١ كجم كفتة بلدية',
          'code': '',
          'price': 595,
          'oldPrice': 655,
          'image': 'assets/products/chicken_whole.jpeg',
        }
      ],
    });

    await tester.pumpWidget(MaterialApp(
      home: OffersPage(
        catalog: catalog,
        onAddOffer: (o) => offersCalled.add(o),
        onRefresh: () async {},
        onBrowse: () {},
        onBack: () {},
        theme: ThemeMode.light,
        onThemeChanged: (_) {},
        onOpenCart: () {},
        onOpenNotifications: () {},
        cartCount: 0,
        unreadAnnouncements: 0,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('اطلب الآن').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('اطلب الآن').first);
    await tester.pumpAndSettle();

    expect(offersCalled, hasLength(1));
  });
}

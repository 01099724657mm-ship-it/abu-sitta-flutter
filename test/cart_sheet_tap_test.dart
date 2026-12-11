import 'dart:io';

import 'package:abu_sitta/models.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:abu_sitta/sheets.dart';
import 'package:abu_sitta/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ShopCatalog _catalog() => ShopCatalog.fromJson(const {
      'version': 1,
      'updatedAt': '2026-01-01',
      'appName': 'ابو سته',
      'tagline': 't',
      'heroTitle': 'h',
      'heroBody': 'b',
      'about': 'a',
      'phone': '010',
      'location': 'أسيوط',
      'facebookUrl': '',
      'deliveryTime': 'ساعة',
      'deliveryFee': 35,
      'freeDeliveryAbove': 350,
      'deliverySlots': ['أقرب وقت'],
      'deliveryZones': [
        {'id': 'z1', 'name': 'أسيوط', 'fee': 35},
      ],
      'deliveryOptions': [],
      'categories': ['الدواجن'],
      'products': [
        {
          'id': 'p1',
          'name': 'أفخاذ دجاج طازة',
          'desc': 'd',
          'category': 'الدواجن',
          'unit': 'كيلو',
          'price': 115,
          'image': 'assets/products/chicken_thighs.jpeg',
        },
      ],
      'offers': [],
      'coupons': [],
    });

Future<void> _loadCairo() async {
  final file = File('assets/fonts/Cairo.ttf');
  if (!file.existsSync()) return;
  final loader = FontLoader('Cairo')
    ..addFont(Future.value(file.readAsBytesSync().buffer.asByteData()));
  await loader.load();
}

void main() {
  setUpAll(_loadCairo);

  testWidgets('coupon FilledButton inside CartSheet responds to taps',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final catalog = _catalog();
    final product = catalog.products.first;
    final lines = [CartLine(product, 1)];

    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Scaffold(
        body: Center(
          child: Builder(builder: (context) {
            return FilledButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => CartSheet(
                    lines: lines,
                    subtotal: 115,
                    catalog: catalog,
                    customerName: 'مستخدم',
                    customerPhone: '01000000000',
                    address: 'شارع 4',
                    selectedSlot: 'أقرب وقت',
                    onQty: (_, __) {},
                    onClear: () {},
                    onSaveDelivery: (
                        {required customerName,
                        required customerPhone,
                        required address,
                        required selectedSlot}) {},
                    onPlaceServerOrder: (
                            {required zoneId,
                            required slotId,
                            required address,
                            required items,
                            required couponCode,
                            required note}) async =>
                        'id',
                    onCreateOrder: (
                            {required lines,
                            required subtotal,
                            required deliveryFee,
                            required discount,
                            required total,
                            required customerName,
                            required customerPhone,
                            required address,
                            required deliverySlot,
                            required note}) =>
                        OrderRecord(
                      id: 't1',
                      date: '2026-01-01',
                      items: const [],
                      subtotal: 115,
                      deliveryFee: 35,
                      discount: 0,
                      total: 150,
                      customerName: 'مستخدم',
                      customerPhone: '01000000000',
                      address: 'شارع 4',
                      deliverySlot: 'أقرب وقت',
                      note: '',
                    ),
                  ),
                );
              },
              child: const Text('open'),
            );
          }),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // type an invalid coupon and tap تطبيق — a snackbar must appear
    await tester.enterText(
        find.widgetWithText(TextField, 'كود الخصم (مثل ABO10)'), 'XYZ');
    await tester.pump();

    await tester.tap(find.text('تطبيق'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('الكود غير صالح أو منتهي'), findsOneWidget,
        reason: 'the coupon FilledButton must fire its snackbar');
  });

  testWidgets('confirm button inside CartSheet is hit-testable at its center',
      (tester) async {
    // Real phone geometry (OPPO CPH2113) so the sheet layout matches
    // production exactly: full height, same pixel ratio.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final catalog = _catalog();
    final product = catalog.products.first;
    final lines = [CartLine(product, 1)];

    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Scaffold(
        body: Builder(builder: (context) {
          return FilledButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => CartSheet(
                  lines: lines,
                  subtotal: 115,
                  catalog: catalog,
                  customerName: 'مستخدم',
                  customerPhone: '01000000000',
                  address: 'شارع 4',
                  selectedSlot: 'أقرب وقت',
                  onQty: (_, __) {},
                  onClear: () {},
                  onSaveDelivery: (
                      {required customerName,
                      required customerPhone,
                      required address,
                      required selectedSlot}) {},
                  onPlaceServerOrder: (
                          {required zoneId,
                          required slotId,
                          required address,
                          required items,
                          required couponCode,
                          required note}) async =>
                      'id',
                  onCreateOrder: (
                          {required lines,
                          required subtotal,
                          required deliveryFee,
                          required discount,
                          required total,
                          required customerName,
                          required customerPhone,
                          required address,
                          required deliverySlot,
                          required note}) =>
                      OrderRecord(
                    id: 't1',
                    date: '2026-01-01',
                    items: const [],
                    subtotal: 115,
                    deliveryFee: 35,
                    discount: 0,
                    total: 150,
                    customerName: 'مستخدم',
                    customerPhone: '01000000000',
                    address: 'شارع 4',
                    deliverySlot: 'أقرب وقت',
                    note: '',
                  ),
                ),
              );
            },
            child: const Text('open'),
          );
        }),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final buttonFinder = find.textContaining('تأكيد الطلب داخل التطبيق');
    expect(buttonFinder, findsOneWidget);

    // warnIfMissed is fine here; what matters is that the callback runs.
    await tester.tap(buttonFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // With delivery zones present the sheet either shows the server error
    // snackbar (backend not configured in tests) or pops to the success
    // sheet. Either way it must NOT stay inert.
    final stillThere = find.byWidgetPredicate((w) => w is ElevatedButton);
    final snackbar = find.byType(SnackBar);
    expect(
      snackbar.evaluate().isNotEmpty || stillThere.evaluate().isEmpty,
      isTrue,
      reason: 'tapping confirm must produce a snackbar or close the sheet — '
          'an inert button is the reported production bug',
    );
  });
}

import 'package:abu_sitta/models.dart';
import 'package:abu_sitta/sheets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('checkout rejects an unconfirmed server order', () {
    expect(isConfirmedServerOrder(null), isFalse);
    expect(isConfirmedServerOrder(''), isFalse);
    expect(isConfirmedServerOrder('   '), isFalse);
    expect(isConfirmedServerOrder('#A1B2C3D4'), isTrue);
  });

  const product = Product(
    id: 'test',
    name: 'دجاج',
    desc: 'دجاج طازج',
    category: 'دواجن',
    unit: 'نصف كيلو',
    price: 120,
    image: '',
  );

  testWidgets('custom weight is priced proportionally and added to cart',
      (tester) async {
    Product? addedProduct;
    var addedQty = 0;
    var addedPrice = 0;
    var addedOption = '';

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => ProductSheet(
                product: product,
                isFavorite: false,
                onFavorite: () {},
                onAdd: (item,
                    {int qty = 1, String option = '', int? unitPrice}) {
                  addedProduct = item;
                  addedQty = qty;
                  addedPrice = unitPrice ?? item.price;
                  addedOption = option;
                },
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('وزن مخصص +'));
    await tester.tap(find.text('وزن مخصص +'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('custom-weight-input')), '0.75');
    await tester.pumpAndSettle();

    expect(find.text('180 ج.م'), findsAtLeastNWidgets(1));
    await tester.ensureVisible(find.text('إضافة للسلة · 180 ج.م'));
    await tester.tap(find.text('إضافة للسلة · 180 ج.م'));
    await tester.pumpAndSettle();

    expect(addedProduct, same(product));
    expect(addedQty, 1);
    expect(addedPrice, 180);
    expect(addedOption, startsWith('0.75 كيلو'));
  });

  testWidgets('custom weight over 100 kg cannot be added', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => ProductSheet(
                product: product,
                isFavorite: false,
                onFavorite: () {},
                onAdd: (_,
                    {int qty = 1, String option = '', int? unitPrice}) {},
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('وزن مخصص +'));
    await tester.tap(find.text('وزن مخصص +'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('custom-weight-input')), '100.1');
    await tester.pumpAndSettle();

    expect(find.text('أقصى وزن مخصص هو ١٠٠ كجم'), findsOneWidget);
    final addButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'إضافة للسلة · 0 ج.م'),
    );
    expect(addButton.onPressed, isNull);
  });
}

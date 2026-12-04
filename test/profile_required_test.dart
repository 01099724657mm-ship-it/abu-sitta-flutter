import 'package:abu_sitta/profile_required.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpScreen(WidgetTester tester,
      {Future<void> Function({
        required String name,
        required String phone,
        required String address,
        required double latitude,
        required double longitude,
        String? photoPath,
      })? onConfirm}) async {
    await tester.pumpWidget(MaterialApp(
      home: ProfileRequiredScreen(
        initialName: '',
        initialPhone: '',
        initialAddress: '',
        onConfirm: onConfirm ??
            (
                {required name,
                required phone,
                required address,
                required latitude,
                required longitude,
                String? photoPath}) async {},
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('rejects an invalid phone and empty address', (tester) async {
    var confirmed = false;
    await pumpScreen(tester, onConfirm: (
        {required name,
        required phone,
        required address,
        required latitude,
        required longitude,
        String? photoPath}) async {
      confirmed = true;
    });

    await tester.enterText(find.byType(TextField).at(1), '12345');
    await tester.enterText(find.byType(TextField).at(2), 'قصيرة');
    await tester
        .ensureVisible(find.byKey(const ValueKey('profile-required-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-required-next')));
    await tester.pumpAndSettle();

    expect(find.textContaining('رقم موبايل مصري صحيح'), findsOneWidget);
    expect(confirmed, isFalse);
  });

  testWidgets('shows a confirmation summary and fires onConfirm',
      (tester) async {
    Map<String, String>? saved;
    await pumpScreen(tester, onConfirm: (
        {required name,
        required phone,
        required address,
        required latitude,
        required longitude,
        String? photoPath}) async {
      saved = {'name': name, 'phone': phone, 'address': address};
    });

    await tester.enterText(find.byType(TextField).at(0), 'محمود');
    await tester.enterText(find.byType(TextField).at(1), '01012345678');
    await tester.enterText(find.byType(TextField).at(2),
        'المنصورة، شارع الجمهورية، عمارة 5، الدور 3');
    await tester
        .ensureVisible(find.byKey(const ValueKey('profile-required-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-required-next')));
    await tester.pumpAndSettle();

    expect(find.text('تأكيد البيانات'), findsWidgets);
    expect(find.text('01012345678'), findsOneWidget);
    expect(find.text('محمود'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-required-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(saved?['phone'], '01012345678');
    expect(saved?['address'], 'المنصورة، شارع الجمهورية، عمارة 5، الدور 3');
    expect(saved?['name'], 'محمود');
  });

  testWidgets('accepts +20 country code format', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField).at(1), '+201099724657');
    await tester.enterText(
        find.byType(TextField).at(2), 'أسيوط، شارع الهلالي، عمارة 12');
    await tester
        .ensureVisible(find.byKey(const ValueKey('profile-required-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-required-next')));
    await tester.pumpAndSettle();

    expect(find.text('تأكيد البيانات'), findsWidgets);
  });
}

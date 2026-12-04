import 'package:abu_sitta/models.dart';
import 'package:abu_sitta/pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ShopCatalog _catalog() => ShopCatalog.fromJson(const {
      'phone': '01000000000',
      'products': [
        {
          'id': 'p1',
          'name': 'دجاجة كاملة طازجة',
          'price': 120,
          'unit': 'كجم',
          'available': true,
        },
      ],
    });

Widget _settingsPage() => MaterialApp(
      home: Scaffold(
        body: SettingsPage(
          catalog: _catalog(),
          theme: ThemeMode.system,
          authMethod: 'google',
          customerName: 'أحمد',
          customerPhone: '01000000000',
          customerEmail: '',
          customerPhotoPath: '',
          address: '',
          selectedSlot: 'أقرب وقت',
          lastSynced: '',
          syncing: false,
          orders: const [],
          onThemeChanged: (_) {},
          onEditDelivery: () {},
          onSavePersonalInfo: ({required name, required contactPhone}) async {},
          onSaveProfilePhoto: (_) async {},
          onSyncCatalog: () async {},
          onOpenAuth: () {},
          onOpenNotifications: () {},
          unreadAnnouncements: 0,
          profileVerified: true,
          onOpenFavorites: () {},
        ),
      ),
    );

Future<void> _openAssistant(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.text('تواصل معنا'), 300);
  await tester.pumpAndSettle();
  await tester.tap(find.text('تواصل معنا'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('contact sheet opens the in-app shop assistant', (tester) async {
    await tester.pumpWidget(_settingsPage());

    await _openAssistant(tester);

    expect(find.text('مساعد أبو سته'), findsOneWidget);
    expect(find.text('موظف على واتساب'), findsOneWidget);
    expect(find.text('اتصال'), findsOneWidget);
  });

  testWidgets('assistant answers product prices from the catalog',
      (tester) async {
    await tester.pumpWidget(_settingsPage());

    await _openAssistant(tester);

    await tester.tap(find.text('أسعار المنتجات'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('دجاجة كاملة طازجة'),
      findsOneWidget,
      reason: 'the assistant must answer with real catalog data',
    );
    expect(find.textContaining('120'), findsOneWidget);
  });

  testWidgets('assistant answers a typed product question', (tester) async {
    await tester.pumpWidget(_settingsPage());

    await _openAssistant(tester);

    await tester.enterText(find.byType(TextField), 'الدجاجة بكام');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.textContaining('دجاجة كاملة طازجة'), findsOneWidget);
  });
}

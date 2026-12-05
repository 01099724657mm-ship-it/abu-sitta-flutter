import 'package:abu_sitta/models.dart';
import 'package:abu_sitta/pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ShopCatalog _catalog() => ShopCatalog.fromJson(const {
      'phone': '01000000000',
      'location': 'أسيوط - المنصوبة',
      'deliveryTime': '60 دقيقة',
      'deliveryFee': 10,
      'freeDeliveryAbove': 500,
      'coupons': [
        {'code': 'ABO10', 'label': 'خصم ترحيبي', 'discountPercent': 10},
      ],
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

    expect(find.text('خدمة عملاء أبو سته'), findsOneWidget);
    expect(find.text('متصل الآن • بيرد فورًا'), findsOneWidget);
    expect(find.text('تواصل معنا'), findsWidgets);
    expect(find.text('لم تجد إجابتك؟'), findsOneWidget);
    expect(find.byType(Image), findsWidgets,
        reason: 'the assistant logo must appear (header and messages)');
  });

  testWidgets('assistant screen shows the white FAQ layout at phone size',
      (tester) async {
    tester.view.physicalSize = const Size(824, 1830);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_settingsPage());
    await _openAssistant(tester);

    expect(find.text('ما الذي تحب تسأل عنه؟'), findsOneWidget);
    expect(find.text('أسعار المنتجات'), findsOneWidget);
    expect(find.text('أوقات التوصيل'), findsNothing);
    expect(find.text('مواعيد التوصيل'), findsOneWidget);
    expect(find.text('اكتب رسالتك هنا'), findsOneWidget);
    expect(find.text('لم تجد إجابتك؟'), findsOneWidget);
    expect(find.text('تواصل معنا'), findsWidgets);
    expect(tester.takeException(), isNull,
        reason: 'the assistant layout must not overflow on a phone screen');

    await tester.tap(find.text('أسعار المنتجات'));
    await tester.pumpAndSettle();
    expect(find.text('ما الذي تحب تسأل عنه؟'), findsNothing,
        reason: 'the FAQ card goes away once the chat starts');
  });

  testWidgets('assistant greets with salam and replies to it', (tester) async {
    await tester.pumpWidget(_settingsPage());

    await _openAssistant(tester);

    expect(find.textContaining('السلام عليكم ورحمة الله وبركاته'),
        findsOneWidget,
        reason: 'the assistant must open with the salam greeting');

    await tester.enterText(find.byType(TextField), 'السلام عليكم');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.textContaining('وعليكم السلام ورحمة الله وبركاته'),
        findsOneWidget);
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

  testWidgets('assistant answers coupon questions from the catalog',
      (tester) async {
    await tester.pumpWidget(_settingsPage());

    await _openAssistant(tester);

    await tester.enterText(find.byType(TextField), 'فيه كوبون خصم؟');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.textContaining('ABO10'), findsWidgets);
  });

  testWidgets('assistant answers delivery fees from the catalog',
      (tester) async {
    await tester.pumpWidget(_settingsPage());

    await _openAssistant(tester);

    await tester.enterText(find.byType(TextField), 'رسوم التوصيل كام');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.textContaining('10 جنيه'), findsOneWidget);
    expect(find.textContaining('500'), findsOneWidget);
  });

  testWidgets('assistant walks the user through an order problem',
      (tester) async {
    await tester.pumpWidget(_settingsPage());

    await _openAssistant(tester);

    await tester.enterText(
        find.byType(TextField), 'عندي مشكله الطلب اتاخر ومش وصل');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.textContaining('الطلبات'), findsOneWidget);
    expect(find.textContaining('رقم الطلب'), findsOneWidget);
  });

  testWidgets('assistant helps with login problems', (tester) async {
    await tester.pumpWidget(_settingsPage());

    await _openAssistant(tester);

    await tester.enterText(
        find.byType(TextField), 'مشكله في تسجيل الدخول بجوجل');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.textContaining('Google'), findsOneWidget);
    expect(find.textContaining('اقفل التطبيق'), findsOneWidget);
  });

  testWidgets('assistant keeps answering outside catalog topics',
      (tester) async {
    await tester.pumpWidget(_settingsPage());

    await _openAssistant(tester);

    await tester.enterText(find.byType(TextField), 'انت مين');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.textContaining('المساعد الرسمي'), findsOneWidget);
  });
}

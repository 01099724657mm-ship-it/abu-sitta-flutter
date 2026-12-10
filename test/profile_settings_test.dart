import 'package:abu_sitta/models.dart';
import 'package:abu_sitta/pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ShopCatalog _catalog() => ShopCatalog.fromJson(const {});

Widget _settingsPage({
  String customerName = 'أحمد',
  String customerPhone = '01000000000',
  String customerPhotoPath = '',
  required Future<void> Function({
    required String name,
    required String contactPhone,
  }) onSavePersonalInfo,
  required Future<void> Function(String? path) onSaveProfilePhoto,
}) =>
    MaterialApp(
      home: Scaffold(
        body: SettingsPage(
          catalog: _catalog(),
          theme: ThemeMode.system,
          authMethod: 'google',
          customerName: customerName,
          customerPhone: customerPhone,
          customerEmail: '',
          customerPhotoPath: customerPhotoPath,
          address: '',
          selectedSlot: 'أقرب وقت',
          lastSynced: '',
          syncing: false,
          orders: const [],
          onThemeChanged: (_) {},
          onEditDelivery: () {},
          onSavePersonalInfo: onSavePersonalInfo,
          onSaveProfilePhoto: onSaveProfilePhoto,
          onSyncCatalog: () async {},
          onOpenAuth: () {},
          onOpenNotifications: () {},
          unreadAnnouncements: 0,
          profileVerified: true,
          onOpenFavorites: () {},
          favoritesCount: 0,
          onOpenOrders: () {},
          onOpenOffers: () {},
        ),
      ),
    );

void main() {
  testWidgets('saves delivery contact phone without changing login identity',
      (tester) async {
    String? savedName;
    String? savedContactPhone;

    await tester.pumpWidget(_settingsPage(
      onSavePersonalInfo: ({required name, required contactPhone}) async {
        savedName = name;
        savedContactPhone = contactPhone;
      },
      onSaveProfilePhoto: (_) async {},
    ));

    await tester.tap(find.text('تعديل البيانات'));
    await tester.pumpAndSettle();
    expect(find.textContaining('البيانات الشخصية'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'محمد',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      '+201111111111',
    );
    await tester.ensureVisible(find.text('حفظ التغييرات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ التغييرات'));
    await tester.pumpAndSettle();

    expect(savedName, 'محمد');
    expect(savedContactPhone, '+201111111111');
  });

  testWidgets('removes the selected profile photo through its save callback',
      (tester) async {
    String? savedPhotoPath = 'unchanged';

    await tester.pumpWidget(_settingsPage(
      customerPhotoPath: 'assets/icon/app_icon.png',
      onSavePersonalInfo: ({required name, required contactPhone}) async {},
      onSaveProfilePhoto: (path) async {
        savedPhotoPath = path;
      },
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تعديل البيانات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.photo_camera_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إزالة الصورة'));
    await tester.pumpAndSettle();

    expect(savedPhotoPath, isNull);
    expect(find.text('تمت إزالة الصورة الشخصية'), findsOneWidget);
  });
}

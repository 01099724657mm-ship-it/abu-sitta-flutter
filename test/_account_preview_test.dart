import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:abu_sitta/models.dart';
import 'package:abu_sitta/pages.dart';
import 'package:abu_sitta/theme.dart';
import 'package:abu_sitta/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadFonts() async {
  final cairo = FontLoader('Cairo')
    ..addFont(
      File('assets/fonts/Cairo.ttf').readAsBytes().then(
            (bytes) => ByteData.view(Uint8List.fromList(bytes).buffer),
          ),
    );
  await cairo.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      File('/root/flutter-sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
          .readAsBytes()
          .then((bytes) => ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
  await icons.load();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('render account preview', (tester) async {
    tester.view.physicalSize = const Size(720, 1528);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final catalog = ShopCatalog.fromJson(
        jsonDecode(defaultShopJson) as Map<String, dynamic>);
    final key = GlobalKey();

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.dark),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 764),
            padding: EdgeInsets.only(top: 24),
          ),
          child: RepaintBoundary(
            key: key,
            child: Scaffold(
              body: SettingsPage(
                catalog: catalog,
                theme: ThemeMode.dark,
                authMethod: 'phone',
                customerName: 'مصطفى عبد الرحمن',
                customerPhone: '01099724657',
                customerEmail: '',
                customerPhotoPath: '',
                address: 'أسيوط - الميدوب',
                selectedSlot: 'أقرب وقت',
                lastSynced: '2026-12-10 18:00',
                syncing: false,
                orders: const [],
                onThemeChanged: (_) {},
                onEditDelivery: () {},
                onSavePersonalInfo: ({required String name, required String contactPhone}) async {},
                onSaveProfilePhoto: (_) async {},
                onSyncCatalog: () async {},
                onOpenAuth: () {},
                onOpenNotifications: () {},
                unreadAnnouncements: 2,
                onOpenFavorites: () {},
                favoritesCount: 4,
                onOpenOrders: () {},
                onOpenOffers: () {},
                profileVerified: true,
              ),
              bottomNavigationBar: BasitBottomNav(
                index: 3,
                onSelect: (_) {},
                destinations: const [
                  BasitNavDestination(
                      Icons.home_outlined, Icons.home_rounded, 'الرئيسية'),
                  BasitNavDestination(Icons.discount_outlined,
                      Icons.discount_rounded, 'العروض'),
                  BasitNavDestination(Icons.assignment_outlined,
                      Icons.assignment_rounded, 'الطلبات'),
                  BasitNavDestination(
                      Icons.person_outline_rounded, Icons.person_rounded, 'حسابي'),
                ],
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(SettingsPage));
      for (final asset in const [
        'assets/design/brand_rooster.png',
        'assets/design/home_rooster.png',
        'assets/products/beef.jpg',
        'assets/products/chicken_whole.jpeg',
      ]) {
        await precacheImage(AssetImage(asset), ctx);
      }
    });
    await tester.pumpAndSettle();

    Future<void> shot(String path) async {
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    await shot('/tmp/opencode/account_360.png');
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await shot('/tmp/opencode/account_360_bottom.png');
  });
}

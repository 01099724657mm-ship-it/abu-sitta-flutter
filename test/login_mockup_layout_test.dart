import 'dart:io';

import 'package:abu_sitta/auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadCairo() async {
  final loader = FontLoader('Cairo')
    ..addFont(
      File('assets/fonts/Cairo.ttf').readAsBytes().then(
            (bytes) => ByteData.view(Uint8List.fromList(bytes).buffer),
          ),
    );
  await loader.load();
}

void main() {
  setUpAll(_loadCairo);

  testWidgets('login screen renders the mockup layout at phone size',
      (tester) async {
    tester.view.physicalSize = const Size(824, 1830);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(useMaterial3: true, fontFamily: 'Cairo'),
      home: AuthScreen(
        onGoogle: () async => true,
        onManualAuth: ({
          required email,
          required password,
          required name,
          required signUp,
        }) async =>
            AuthResult(
          method: 'email',
          name: name,
          phone: '',
          email: email,
        ),
        onAuthenticated: (_) {},
      ),
    ));
    await tester.pumpAndSettle();

    // Widget tests skip asset image loading unless it is precached.
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(AuthScreen));
      for (final asset in const [
        'assets/design/login_hero.jpg',
        'assets/design/login_footer_v2.jpg',
      ]) {
        await precacheImage(AssetImage(asset), ctx);
      }
    });
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('أهلاً في أبو ستّة'), findsOneWidget);
    expect(find.text('المتابعة بحساب Google'), findsOneWidget);
    expect(find.text('أو سجّل ببريدك الإلكتروني'), findsOneWidget);
    expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });
}

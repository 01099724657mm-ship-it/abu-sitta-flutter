import 'package:abu_sitta/auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('login offers Google only and starts the Google OAuth flow',
      (tester) async {
    var googleRequested = false;

    await tester.pumpWidget(MaterialApp(
      home: AuthScreen(
        onGoogle: () async {
          googleRequested = true;
          return true;
        },
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('المتابعة بحساب Google'), findsOneWidget);
    expect(find.text('رقم الموبايل'), findsNothing);
    expect(find.text('البريد الإلكتروني'), findsNothing);
    expect(find.text('رمز التحقق'), findsNothing);
    expect(find.byType(TextField), findsNothing);

    await tester.ensureVisible(find.byKey(const ValueKey('google-sign-in')));
    await tester.tap(find.byKey(const ValueKey('google-sign-in')));
    await tester.pumpAndSettle();
    expect(googleRequested, isTrue);
  });

  testWidgets('Google sign-in failure is shown without exposing raw errors',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: AuthScreen(
        onGoogle: () async => throw StateError('sensitive backend details'),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('google-sign-in')));
    await tester.tap(find.byKey(const ValueKey('google-sign-in')));
    await tester.pumpAndSettle();

    expect(find.textContaining('تعذر تسجيل الدخول عبر Google'), findsOneWidget);
    expect(find.textContaining('sensitive backend details'), findsNothing);
  });
}

import 'package:abu_sitta/auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('login offers Google and manual email options', (tester) async {
    var googleRequested = false;
    var manualRequested = false;
    AuthResult? authenticated;

    await tester.pumpWidget(MaterialApp(
      home: AuthScreen(
        onGoogle: () async {
          googleRequested = true;
          return true;
        },
        onManualAuth: ({
          required email,
          required password,
          required name,
          required signUp,
        }) async {
          manualRequested = true;
          return AuthResult(
            method: 'email',
            name: name,
            phone: '',
            email: email,
          );
        },
        onAuthenticated: (result) => authenticated = result,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('المتابعة بحساب Google'), findsOneWidget);
    expect(find.text('رقم الموبايل'), findsNothing);
    expect(find.text('رمز التحقق'), findsNothing);
    expect(find.byType(TextField), findsNothing);

    await tester.ensureVisible(find.byKey(const ValueKey('google-sign-in')));
    await tester.tap(find.byKey(const ValueKey('google-sign-in')));
    await tester.pumpAndSettle();
    expect(googleRequested, isTrue);

    await tester.ensureVisible(find.text('الدخول اليدوي بالبريد وكلمة المرور'));
    await tester.tap(find.text('الدخول اليدوي بالبريد وكلمة المرور'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    expect(manualRequested, isFalse);
    expect(authenticated, isNull);
  });

  testWidgets('manual signup validates and returns the authenticated user',
      (tester) async {
    String? receivedEmail;
    String? receivedName;
    bool? receivedSignUp;
    AuthResult? authenticated;

    await tester.pumpWidget(MaterialApp(
      home: AuthScreen(
        onGoogle: () async => true,
        onManualAuth: ({
          required email,
          required password,
          required name,
          required signUp,
        }) async {
          receivedEmail = email;
          receivedName = name;
          receivedSignUp = signUp;
          return AuthResult(
            method: 'email',
            name: name,
            phone: '',
            email: email,
          );
        },
        onAuthenticated: (result) => authenticated = result,
      ),
    ));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('الدخول اليدوي بالبريد وكلمة المرور'));
    await tester.tap(find.text('الدخول اليدوي بالبريد وكلمة المرور'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('إنشاء حساب جديد'));
    await tester.tap(find.text('إنشاء حساب جديد'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'محمود');
    await tester.enterText(find.byType(TextField).at(1), 'mahmoud@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'password123');
    await tester
        .ensureVisible(find.byKey(const ValueKey('manual-auth-submit')));
    await tester.tap(find.byKey(const ValueKey('manual-auth-submit')));
    await tester.pumpAndSettle();

    expect(receivedEmail, 'mahmoud@example.com');
    expect(receivedName, 'محمود');
    expect(receivedSignUp, isTrue);
    expect(authenticated?.method, 'email');
  });

  testWidgets('Google failures do not expose raw backend errors',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: AuthScreen(
        onGoogle: () async => throw StateError('sensitive backend details'),
        onManualAuth: ({
          required email,
          required password,
          required name,
          required signUp,
        }) async =>
            throw StateError('unused'),
        onAuthenticated: (_) {},
      ),
    ));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('google-sign-in')));
    await tester.tap(find.byKey(const ValueKey('google-sign-in')));
    await tester.pumpAndSettle();

    expect(find.textContaining('تعذر تسجيل الدخول'), findsOneWidget);
    expect(find.textContaining('sensitive backend details'), findsNothing);
  });

  testWidgets('asynchronous Google callback errors are shown on login screen',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: AuthScreen(
        authError: 'تعذر استعادة جلسة Google.',
        onGoogle: () async => true,
        onManualAuth: ({
          required email,
          required password,
          required name,
          required signUp,
        }) async =>
            throw StateError('unused'),
        onAuthenticated: (_) {},
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('تعذر استعادة جلسة Google.'), findsOneWidget);
  });
}

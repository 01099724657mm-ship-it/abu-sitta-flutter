# أبو سته — تطبيق Flutter / Dart

تطبيق كامل بلغة Dart بإطار Flutter، بهوية ناضجة (نبيتي داكن + نحاسي) ومظهر ثلاثي: فاتح / غامق / حسب النظام.

## البناء محلياً
```bash
git clone https://github.com/01099724657mm-ship-it/abu-sitta-flutter.git
cd abu-sitta-flutter
flutter pub get
flutter build apk --release
```
الـ APK يطلع في `build/app/outputs/flutter-apk/app-release.apk`.

## البناء في GitHub Actions
انسخ محتوى `build-apk.workflow.yml` إلى ملف `.github/workflows/build-apk.yml` في المستودع وادفعه؛ البناء هيطلع artifact اسمه `app-release`.

## ملاحظات
- رقم المحل والعنوان يُضبطان من شاشة الإعدادات داخل التطبيق ويُحفظان محلياً.
- زر المظهر في الشريط العلوي يبدّل بين فاتح/غامق/حسب النظام.
- خط Cairo مضمّن في `assets/fonts/`؛ الأيقونات من Material Symbols وليست إيموجي.

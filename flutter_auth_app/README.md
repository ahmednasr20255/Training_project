# تطبيق Flutter للمصادقة مع Firebase

تطبيق Flutter بسيط للمصادقة باستخدام Firebase Authentication.

## المميزات

- ✅ صفحة تسجيل الدخول (Login) مع Email و Password
- ✅ صفحة التسجيل (Register) مع Name و Email و Password
- ✅ صفحة Dashboard تعرض "Hello" واسم المستخدم
- ✅ التحقق من البيانات باستخدام Firebase Authentication
- ✅ واجهة مستخدم عربية جميلة وسهلة الاستخدام

## المتطلبات

- Flutter SDK (الإصدار 3.10.4 أو أحدث)
- Node.js و npm (لتثبيت Firebase CLI)
- حساب Firebase (البريد الإلكتروني: ahmednasr202223@gmail.com)

## خطوات التشغيل

### 1. تثبيت الحزم
```bash
cd flutter_auth_app
flutter pub get
```

### 2. إعداد Firebase CLI

#### الطريقة الأولى: استخدام السكريبت (موصى به)
```powershell
.\setup_firebase.ps1
```

#### الطريقة الثانية: التثبيت اليدوي
```bash
npm install -g firebase-tools
firebase login
```

### 3. تهيئة Firebase في المشروع

بعد تثبيت Firebase CLI:
```bash
flutter pub global activate flutterfire_cli
flutterfire configure
```

أو باستخدام Firebase CLI:
```bash
firebase init
```

### 4. تفعيل Authentication في Firebase Console

1. اذهب إلى [Firebase Console](https://console.firebase.google.com/)
2. اختر مشروعك أو أنشئ مشروع جديد
3. اذهب إلى **Authentication** > **Sign-in method**
4. فعّل **Email/Password** authentication

### 5. تحديث main.dart

بعد تشغيل `flutterfire configure`، سيتم إنشاء ملف `firebase_options.dart`. 
قم بتحديث `main.dart` لإلغاء التعليق عن السطر:
```dart
import 'firebase_options.dart';
```
واستبدل:
```dart
await Firebase.initializeApp();
```
بـ:
```dart
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

### 6. تشغيل التطبيق
```bash
flutter run
```

## هيكل المشروع

```
flutter_auth_app/
├── lib/
│   ├── main.dart              # الملف الرئيسي للتطبيق
│   ├── login_page.dart        # صفحة تسجيل الدخول
│   ├── register_page.dart     # صفحة التسجيل
│   └── dashboard_page.dart    # صفحة Dashboard
├── pubspec.yaml               # ملف التبعيات
├── setup_firebase.ps1         # سكريبت إعداد Firebase
└── FIREBASE_SETUP.md          # دليل إعداد Firebase
```

## الصفحات

### صفحة Login
- حقل Email
- حقل Password
- زر "Login" للتحقق من Firebase
- رابط للانتقال إلى صفحة التسجيل

### صفحة Register
- حقل Name (الاسم)
- حقل Email
- حقل Password
- زر "Register" للتسجيل في Firebase
- رابط للانتقال إلى صفحة تسجيل الدخول

### صفحة Dashboard
- عرض "Hello" واسم المستخدم
- عرض معلومات المستخدم (Email و Name)
- زر تسجيل الخروج

## ملاحظات مهمة

- تأكد من تفعيل Email/Password authentication في Firebase Console
- البريد الإلكتروني المستخدم: **ahmednasr202223@gmail.com**
- كلمة المرور يجب أن تكون 6 أحرف على الأقل
- بعد التسجيل، يتم حفظ الاسم في Firebase User Profile

## الدعم

إذا واجهت أي مشاكل، تأكد من:
1. تثبيت جميع الحزم: `flutter pub get`
2. تفعيل Email/Password في Firebase Console
3. إعداد ملفات Firebase بشكل صحيح
4. التحقق من اتصال الإنترنت

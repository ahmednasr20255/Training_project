# إعداد Firebase للمشروع

## خطوات إعداد Firebase CLI:

### 1. تثبيت Node.js و npm
- قم بتحميل Node.js من: https://nodejs.org/
- قم بتثبيته على جهازك

### 2. تثبيت Firebase CLI
افتح Terminal أو PowerShell وقم بتشغيل:
```bash
npm install -g firebase-tools
```

### 3. تسجيل الدخول إلى Firebase
```bash
firebase login
```
استخدم البريد الإلكتروني: ahmednasr202223@gmail.com

### 4. تهيئة Firebase في المشروع
```bash
cd flutter_auth_app
flutterfire configure
```

أو باستخدام Firebase CLI:
```bash
firebase init
```

### 5. تفعيل Authentication في Firebase Console
1. اذهب إلى https://console.firebase.google.com/
2. اختر مشروعك أو أنشئ مشروع جديد
3. اذهب إلى Authentication > Sign-in method
4. فعّل Email/Password authentication

### 6. إضافة ملفات التكوين
بعد تشغيل `flutterfire configure`، سيتم إنشاء ملفات:
- `lib/firebase_options.dart` (سيتم إنشاؤه تلقائياً)
- ملفات التكوين الأخرى في مجلدات android/ios/web

### 7. تحديث main.dart
تأكد من أن `main.dart` يستخدم `firebase_options.dart`:
```dart
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
```

## ملاحظات مهمة:
- تأكد من تفعيل Email/Password authentication في Firebase Console
- تأكد من إضافة ملفات التكوين الصحيحة للمشروع
- البريد الإلكتروني المستخدم: ahmednasr202223@gmail.com

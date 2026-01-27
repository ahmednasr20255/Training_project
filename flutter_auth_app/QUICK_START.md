# دليل البدء السريع

## خطوات سريعة لتشغيل المشروع

### 1. تثبيت الحزم
```bash
flutter pub get
```

### 2. تثبيت Firebase CLI
```bash
npm install -g firebase-tools
```

### 3. تسجيل الدخول إلى Firebase
```bash
firebase login
```
استخدم: **ahmednasr202223@gmail.com**

### 4. تهيئة Firebase
```bash
flutter pub global activate flutterfire_cli
flutterfire configure
```

### 5. تفعيل Authentication
- اذهب إلى: https://console.firebase.google.com/
- Authentication > Sign-in method
- فعّل Email/Password

### 6. تحديث main.dart
افتح `lib/main.dart` وأزل التعليق عن:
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

### 7. تشغيل التطبيق
```bash
flutter run
```

## الميزات

✅ صفحة Login مع Email و Password  
✅ صفحة Register مع Name و Email و Password  
✅ صفحة Dashboard تعرض "Hello" + اسم المستخدم  
✅ التحقق من Firebase في أزرار Login و Register  
✅ حفظ اسم المستخدم في Firebase Profile  

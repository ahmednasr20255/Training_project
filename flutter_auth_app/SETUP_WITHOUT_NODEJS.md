# إعداد Firebase بدون Node.js

بما أن Node.js غير مثبت على جهازك، يمكنك استخدام FlutterFire CLI مباشرة بدون الحاجة إلى Node.js.

## الطريقة الموصى بها: استخدام FlutterFire CLI

### الخطوة 1: إضافة المسار إلى PATH (مؤقتاً)
افتح PowerShell واكتب:
```powershell
$env:Path += ";C:\Users\$env:USERNAME\AppData\Local\Pub\Cache\bin"
```

### الخطوة 2: الانتقال إلى مجلد المشروع
```powershell
cd D:\Training_project\flutter_auth_app
```

### الخطوة 3: تشغيل FlutterFire Configure
```powershell
flutterfire configure
```

سيطلب منك:
1. تسجيل الدخول إلى Google (استخدم: ahmednasr202223@gmail.com)
2. اختيار مشروع Firebase أو إنشاء مشروع جديد
3. اختيار المنصات (Android, iOS, Web)

## الطريقة البديلة: إعداد Firebase يدوياً

إذا لم تعمل FlutterFire CLI، يمكنك إعداد Firebase يدوياً:

### 1. إنشاء مشروع Firebase
1. اذهب إلى: https://console.firebase.google.com/
2. سجل الدخول باستخدام: **ahmednasr202223@gmail.com**
3. أنشئ مشروع جديد أو اختر مشروع موجود

### 2. تفعيل Authentication
1. في Firebase Console، اذهب إلى **Authentication**
2. اضغط على **Get Started**
3. اذهب إلى **Sign-in method**
4. فعّل **Email/Password**

### 3. الحصول على معلومات المشروع
1. اذهب إلى **Project Settings** (⚙️)
2. انتقل لأسفل إلى **Your apps**
3. اختر **Android** أو **iOS** أو **Web** حسب ما تحتاج

### 4. إضافة ملفات التكوين يدوياً
ستحتاج إلى:
- ملف `google-services.json` لـ Android (في `android/app/`)
- ملف `GoogleService-Info.plist` لـ iOS (في `ios/Runner/`)
- إعدادات Firebase لـ Web

### 5. إنشاء firebase_options.dart يدوياً
يمكنك استخدام الموقع: https://firebase.flutter.dev/docs/cli/
أو إنشاء الملف يدوياً بناءً على معلومات المشروع.

## الحل الأسهل: تثبيت Node.js

إذا أردت استخدام Firebase CLI التقليدي:
1. حمّل Node.js من: https://nodejs.org/
2. قم بتثبيته
3. أعد تشغيل PowerShell
4. شغّل: `npm install -g firebase-tools`
5. شغّل: `firebase login`
6. شغّل: `firebase init`

## ملاحظة مهمة

بعد إعداد Firebase، تأكد من:
1. تحديث `main.dart` لإلغاء التعليق عن `import 'firebase_options.dart';`
2. استبدال `await Firebase.initializeApp();` بـ `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);`
3. تفعيل Email/Password في Firebase Console

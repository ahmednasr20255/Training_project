# دليل الإعداد السريع (بدون Node.js)

## ✅ تم تثبيت FlutterFire CLI بنجاح!

الآن تحتاج فقط إلى إضافة المسار إلى PATH وتشغيل الأمر.

## الخطوات:

### 1. أضف المسار إلى PATH (في نفس جلسة PowerShell):

```powershell
$env:Path += ";C:\Users\$env:USERNAME\AppData\Local\Pub\Cache\bin"
```

### 2. انتقل إلى مجلد المشروع:

```powershell
cd D:\Training_project\flutter_auth_app
```

### 3. شغّل FlutterFire Configure:

```powershell
flutterfire configure
```

**أو استخدم المسار الكامل:**

```powershell
& "C:\Users\$env:USERNAME\AppData\Local\Pub\Cache\bin\flutterfire.bat" configure
```

### 4. اتبع التعليمات:

1. سجل الدخول إلى Google (استخدم: **ahmednasr202223@gmail.com**)
2. اختر مشروع Firebase أو أنشئ مشروع جديد
3. اختر المنصات التي تريدها (Android, iOS, Web)

### 5. بعد الانتهاء:

1. **فعّل Email/Password في Firebase Console:**
   - اذهب إلى: https://console.firebase.google.com/
   - Authentication > Sign-in method
   - فعّل Email/Password

2. **حدّث main.dart:**
   - افتح `lib/main.dart`
   - أزل التعليق عن: `import 'firebase_options.dart';`
   - استبدل `await Firebase.initializeApp();` بـ:
     ```dart
     await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
     ```

3. **شغّل التطبيق:**
   ```powershell
   flutter run
   ```

## ملاحظة:

إذا لم يعمل `flutterfire configure`، يمكنك:
- استخدام السكريبت: `.\setup_flutterfire.ps1`
- أو تثبيت Node.js من: https://nodejs.org/ (راجع `INSTALL_NODEJS.md`)

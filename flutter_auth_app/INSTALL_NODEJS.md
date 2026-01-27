# تثبيت Node.js لتشغيل Firebase CLI

إذا أردت استخدام Firebase CLI التقليدي، تحتاج إلى تثبيت Node.js أولاً.

## خطوات التثبيت:

### 1. تحميل Node.js
- اذهب إلى: https://nodejs.org/
- حمّل النسخة LTS (النسخة الموصى بها)
- اختر Windows Installer (.msi)

### 2. تثبيت Node.js
1. شغّل ملف التثبيت الذي تم تحميله
2. اتبع التعليمات (اضغط Next في كل خطوة)
3. تأكد من تحديد خيار "Add to PATH" أثناء التثبيت
4. أكمل التثبيت

### 3. التحقق من التثبيت
افتح PowerShell جديد واكتب:
```powershell
node --version
npm --version
```

إذا ظهرت الأرقام، فالتثبيت نجح!

### 4. تثبيت Firebase CLI
```powershell
npm install -g firebase-tools
```

### 5. تسجيل الدخول إلى Firebase
```powershell
firebase login
```
استخدم البريد: **ahmednasr202223@gmail.com**

### 6. تهيئة المشروع
```powershell
cd D:\Training_project\flutter_auth_app
firebase init
```

أو استخدم FlutterFire CLI (أسهل لـ Flutter):
```powershell
flutterfire configure
```

## ملاحظة

بعد تثبيت Node.js، **أعد تشغيل PowerShell** حتى يتم تحديث PATH.

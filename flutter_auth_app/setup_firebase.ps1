# سكريبت إعداد Firebase للمشروع
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "إعداد Firebase CLI للمشروع" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# التحقق من تثبيت Node.js
Write-Host "التحقق من تثبيت Node.js..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version
    Write-Host "✓ Node.js مثبت: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Node.js غير مثبت!" -ForegroundColor Red
    Write-Host "الرجاء تثبيت Node.js من: https://nodejs.org/" -ForegroundColor Yellow
    Write-Host "ثم قم بتشغيل هذا السكريبت مرة أخرى" -ForegroundColor Yellow
    exit 1
}

# التحقق من تثبيت npm
Write-Host "التحقق من تثبيت npm..." -ForegroundColor Yellow
try {
    $npmVersion = npm --version
    Write-Host "✓ npm مثبت: $npmVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ npm غير مثبت!" -ForegroundColor Red
    exit 1
}

# تثبيت Firebase CLI
Write-Host ""
Write-Host "تثبيت Firebase CLI..." -ForegroundColor Yellow
npm install -g firebase-tools

# التحقق من تثبيت Firebase CLI
Write-Host ""
Write-Host "التحقق من تثبيت Firebase CLI..." -ForegroundColor Yellow
try {
    $firebaseVersion = firebase --version
    Write-Host "✓ Firebase CLI مثبت: $firebaseVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ فشل تثبيت Firebase CLI!" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "الخطوات التالية:" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "1. قم بتسجيل الدخول إلى Firebase:" -ForegroundColor Yellow
Write-Host "   firebase login" -ForegroundColor White
Write-Host ""
Write-Host "2. قم بتشغيل FlutterFire CLI لإعداد المشروع:" -ForegroundColor Yellow
Write-Host "   flutter pub global activate flutterfire_cli" -ForegroundColor White
Write-Host "   flutterfire configure" -ForegroundColor White
Write-Host ""
Write-Host "3. أو استخدم Firebase CLI مباشرة:" -ForegroundColor Yellow
Write-Host "   firebase init" -ForegroundColor White
Write-Host ""
Write-Host "4. تأكد من تفعيل Email/Password في Firebase Console" -ForegroundColor Yellow
Write-Host "   https://console.firebase.google.com/" -ForegroundColor White
Write-Host ""
Write-Host "البريد الإلكتروني: ahmednasr202223@gmail.com" -ForegroundColor Cyan
Write-Host ""

# سكريبت إعداد FlutterFire CLI بدون Node.js
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "إعداد FlutterFire CLI للمشروع" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# التحقق من تثبيت Flutter
Write-Host "التحقق من تثبيت Flutter..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version
    Write-Host "✓ Flutter مثبت" -ForegroundColor Green
} catch {
    Write-Host "✗ Flutter غير مثبت!" -ForegroundColor Red
    Write-Host "الرجاء تثبيت Flutter أولاً" -ForegroundColor Yellow
    exit 1
}

# إضافة المسار إلى PATH مؤقتاً
$pubCachePath = "$env:LOCALAPPDATA\Pub\Cache\bin"
if (Test-Path $pubCachePath) {
    $env:Path += ";$pubCachePath"
    Write-Host "✓ تم إضافة مسار Pub Cache إلى PATH" -ForegroundColor Green
} else {
    Write-Host "⚠ مسار Pub Cache غير موجود" -ForegroundColor Yellow
}

# تثبيت FlutterFire CLI
Write-Host ""
Write-Host "تثبيت FlutterFire CLI..." -ForegroundColor Yellow
flutter pub global activate flutterfire_cli

# التحقق من التثبيت
Write-Host ""
Write-Host "التحقق من تثبيت FlutterFire CLI..." -ForegroundColor Yellow
try {
    $flutterfirePath = "$env:LOCALAPPDATA\Pub\Cache\bin\flutterfire.bat"
    if (Test-Path $flutterfirePath) {
        Write-Host "✓ FlutterFire CLI مثبت بنجاح" -ForegroundColor Green
    } else {
        Write-Host "⚠ FlutterFire CLI قد لا يكون في PATH" -ForegroundColor Yellow
    }
} catch {
    Write-Host "⚠ قد تحتاج إلى إضافة المسار يدوياً" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "الخطوات التالية:" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. أضف المسار التالي إلى PATH بشكل دائم:" -ForegroundColor Yellow
Write-Host "   $env:LOCALAPPDATA\Pub\Cache\bin" -ForegroundColor White
Write-Host ""
Write-Host "   أو استخدم هذا الأمر في كل جلسة PowerShell:" -ForegroundColor Yellow
Write-Host "   `$env:Path += `";$env:LOCALAPPDATA\Pub\Cache\bin`"" -ForegroundColor White
Write-Host ""
Write-Host "2. انتقل إلى مجلد المشروع:" -ForegroundColor Yellow
Write-Host "   cd D:\Training_project\flutter_auth_app" -ForegroundColor White
Write-Host ""
Write-Host "3. شغّل FlutterFire Configure:" -ForegroundColor Yellow
Write-Host "   flutterfire configure" -ForegroundColor White
Write-Host ""
Write-Host "   أو استخدم المسار الكامل:" -ForegroundColor Yellow
Write-Host "   `"$env:LOCALAPPDATA\Pub\Cache\bin\flutterfire.bat`" configure" -ForegroundColor White
Write-Host ""
Write-Host "4. سجل الدخول باستخدام: ahmednasr202223@gmail.com" -ForegroundColor Cyan
Write-Host ""
Write-Host "5. بعد الانتهاء، فعّل Email/Password في Firebase Console" -ForegroundColor Yellow
Write-Host "   https://console.firebase.google.com/" -ForegroundColor White
Write-Host ""

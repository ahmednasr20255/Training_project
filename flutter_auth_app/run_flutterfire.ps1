# سكريبت تشغيل FlutterFire Configure
Write-Host "إعداد FlutterFire..." -ForegroundColor Cyan

# إضافة المسار إلى PATH
$pubCachePath = "$env:LOCALAPPDATA\Pub\Cache\bin"
if (-not ($env:Path -like "*$pubCachePath*")) {
    $env:Path += ";$pubCachePath"
    Write-Host "تم إضافة المسار إلى PATH" -ForegroundColor Green
}

# الانتقال إلى مجلد المشروع
$projectPath = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $projectPath
Write-Host "المجلد الحالي: $(Get-Location)" -ForegroundColor Yellow

# تشغيل flutterfire configure
Write-Host ""
Write-Host "تشغيل flutterfire configure..." -ForegroundColor Cyan
Write-Host "سجل الدخول باستخدام: ahmednasr202223@gmail.com" -ForegroundColor Yellow
Write-Host ""

# محاولة استخدام flutterfire مباشرة
try {
    flutterfire configure
} catch {
    # إذا فشل، استخدم المسار الكامل
    Write-Host "محاولة استخدام المسار الكامل..." -ForegroundColor Yellow
    $flutterfirePath = "$env:LOCALAPPDATA\Pub\Cache\bin\flutterfire.bat"
    if (Test-Path $flutterfirePath) {
        & $flutterfirePath configure
    } else {
        Write-Host "خطأ: FlutterFire CLI غير موجود" -ForegroundColor Red
        Write-Host "شغّل أولاً: flutter pub global activate flutterfire_cli" -ForegroundColor Yellow
    }
}

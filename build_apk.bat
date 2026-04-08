@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ╔══════════════════════════════════════════╗
echo ║       Киелі Жазу - Build Script          ║
echo ╚══════════════════════════════════════════╝
echo.

REM Check if Flutter is installed
where flutter >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo ❌ Flutter not found!
    echo.
    echo Please install Flutter first:
    echo   https://docs.flutter.dev/get-started/install
    echo.
    pause
    exit /b 1
)

echo ✓ Flutter found
echo.

REM Get dependencies
echo 📦 Installing dependencies...
call flutter pub get
if %ERRORLEVEL% neq 0 goto :error

REM Clean previous build
echo 🧹 Cleaning previous builds...
call flutter clean
call flutter pub get
if %ERRORLEVEL% neq 0 goto :error

REM Build release APK
echo.
echo 🔨 Building release APK...
call flutter build apk --release
if %ERRORLEVEL% neq 0 goto :error

REM Check if build succeeded
if exist "build\app\outputs\flutter-apk\app-release.apk" (
    echo.
    echo ╔══════════════════════════════════════════╗
    echo ║         ✅ BUILD SUCCESSFUL!             ║
    echo ╚══════════════════════════════════════════╝
    echo.
    echo APK location:
    echo   build\app\outputs\flutter-apk\app-release.apk
    echo.
    
    REM Copy to easy location
    copy "build\app\outputs\flutter-apk\app-release.apk" "kieli_zhazu.apk" >nul
    echo 📱 Copied to: kieli_zhazu.apk
    echo.
    echo Transfer this file to your Android phone and install!
) else (
    goto :error
)

echo.
pause
exit /b 0

:error
echo.
echo ❌ Build failed. Check the error messages above.
pause
exit /b 1

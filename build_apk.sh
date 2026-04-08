#!/bin/bash

# ===========================================
# Kieli Zhazu - Build Script
# ===========================================
# This script builds the APK for Android
#
# Prerequisites:
#   - Flutter SDK installed
#   - Android SDK installed
#   - Java JDK 11+ installed
#
# Usage: ./build_apk.sh
# ===========================================

set -e

echo "╔══════════════════════════════════════════╗"
echo "║       Киелі Жазу - Build Script          ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found!"
    echo ""
    echo "Please install Flutter first:"
    echo "  https://docs.flutter.dev/get-started/install"
    echo ""
    exit 1
fi

echo "✓ Flutter found: $(flutter --version | head -1)"
echo ""

# Get dependencies
echo "📦 Installing dependencies..."
flutter pub get

# Clean previous build
echo "🧹 Cleaning previous builds..."
flutter clean
flutter pub get

# Generate icons (if flutter_launcher_icons is available)
if grep -q "flutter_launcher_icons" pubspec.yaml; then
    echo "🎨 Generating app icons..."
    flutter pub run flutter_launcher_icons
fi

# Build release APK
echo ""
echo "🔨 Building release APK..."
flutter build apk --release

# Check if build succeeded
if [ -f "build/app/outputs/flutter-apk/app-release.apk" ]; then
    echo ""
    echo "╔══════════════════════════════════════════╗"
    echo "║         ✅ BUILD SUCCESSFUL!             ║"
    echo "╚══════════════════════════════════════════╝"
    echo ""
    echo "APK location:"
    echo "  build/app/outputs/flutter-apk/app-release.apk"
    echo ""
    
    # Get APK size
    APK_SIZE=$(ls -lh build/app/outputs/flutter-apk/app-release.apk | awk '{print $5}')
    echo "APK size: $APK_SIZE"
    echo ""
    
    # Copy to easy location
    cp build/app/outputs/flutter-apk/app-release.apk ./kieli_zhazu.apk
    echo "📱 Copied to: ./kieli_zhazu.apk"
    echo ""
    echo "Transfer this file to your Android phone and install!"
else
    echo ""
    echo "❌ Build failed. Check the error messages above."
    exit 1
fi

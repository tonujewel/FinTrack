#!/bin/bash

# FinTrack Icon and Splash Screen Setup Script
# This script automates the setup of app icons and splash screens

echo "🎨 FinTrack Icon & Splash Screen Setup"
echo "======================================"
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first."
    exit 1
fi

echo "✓ Flutter is installed"
echo ""

# Step 1: Create assets directory
echo "📁 Creating assets directory..."
mkdir -p assets/images
echo "✓ Assets directory created"
echo ""

# Step 2: Check if images exist
if [ ! -f "assets/images/app_icon.png" ]; then
    echo "⚠️  Warning: app_icon.png not found in assets/images/"
    echo "   Please copy the generated app_icon.png to assets/images/"
    echo ""
fi

if [ ! -f "assets/images/splash_logo.png" ]; then
    echo "⚠️  Warning: splash_logo.png not found in assets/images/"
    echo "   Please extract the logo from splash_screen.png and save as splash_logo.png"
    echo ""
fi

# Step 3: Add dependencies
echo "📦 Adding dependencies to pubspec.yaml..."

# Check if dependencies already exist
if ! grep -q "flutter_launcher_icons" pubspec.yaml; then
    echo "  Adding flutter_launcher_icons..."
    flutter pub add --dev flutter_launcher_icons
fi

if ! grep -q "flutter_native_splash" pubspec.yaml; then
    echo "  Adding flutter_native_splash..."
    flutter pub add --dev flutter_native_splash
fi

echo "✓ Dependencies added"
echo ""

# Step 4: Get packages
echo "📥 Getting packages..."
flutter pub get
echo "✓ Packages downloaded"
echo ""

# Step 5: Generate icons (if app_icon.png exists)
if [ -f "assets/images/app_icon.png" ]; then
    echo "🎨 Generating app icons..."
    flutter pub run flutter_launcher_icons
    echo "✓ App icons generated"
    echo ""
else
    echo "⏭️  Skipping icon generation (app_icon.png not found)"
    echo ""
fi

# Step 6: Generate splash screens (if splash_logo.png exists)
if [ -f "assets/images/splash_logo.png" ]; then
    echo "🖼️  Generating splash screens..."
    flutter pub run flutter_native_splash:create
    echo "✓ Splash screens generated"
    echo ""
else
    echo "⏭️  Skipping splash screen generation (splash_logo.png not found)"
    echo ""
fi

# Step 7: Clean and rebuild
echo "🧹 Cleaning build..."
flutter clean
echo "✓ Build cleaned"
echo ""

echo "📥 Getting packages again..."
flutter pub get
echo "✓ Packages ready"
echo ""

# Summary
echo "======================================"
echo "✅ Setup Complete!"
echo "======================================"
echo ""
echo "Next steps:"
echo "1. Copy generated images to assets/images/"
echo "   - app_icon.png (1024x1024)"
echo "   - splash_logo.png (extracted from splash_screen.png)"
echo ""
echo "2. Run this script again to generate assets:"
echo "   ./setup_icons.sh"
echo ""
echo "3. Test the app:"
echo "   flutter run"
echo ""
echo "4. Verify icons and splash screen on device"
echo ""
echo "For detailed instructions, see ICON_SPLASH_SETUP.md"
echo ""

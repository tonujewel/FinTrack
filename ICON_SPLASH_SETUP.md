# App Icon and Splash Screen Setup Guide 🎨

This guide will help you set up the app icon and splash screen for FinTrack.

## Generated Assets

Two assets have been generated for your app:

1. **App Icon** (`app_icon.png`)
   - 1024x1024 pixels
   - Blue to teal gradient background
   - White wallet icon with dollar sign and house
   - Professional and modern design

2. **Splash Screen** (`splash_screen.png`)
   - 1080x1920 pixels (mobile format)
   - Clean white background
   - Centered logo with app name
   - Tagline: "Manage Your Finances"
   - Gradient wave accent at bottom

## Setup Instructions

### Method 1: Using flutter_launcher_icons (Recommended)

This is the easiest method to generate all required icon sizes automatically.

#### Step 1: Add Dependencies

Add to `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1
```

#### Step 2: Configure Icons

Add to `pubspec.yaml`:

```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/images/app_icon.png"
  adaptive_icon_background: "#1976D2"
  adaptive_icon_foreground: "assets/images/app_icon_foreground.png"
  
  # Optional: Remove default Flutter icon
  remove_alpha_ios: true
```

#### Step 3: Create Assets Directory

```bash
mkdir -p assets/images
```

#### Step 4: Copy Icon

Copy the generated `app_icon.png` to `assets/images/app_icon.png`

#### Step 5: Generate Icons

```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

This will automatically generate all required icon sizes for Android and iOS.

---

### Method 2: Using flutter_native_splash (for Splash Screen)

#### Step 1: Add Dependencies

Add to `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_native_splash: ^2.3.10
```

#### Step 2: Configure Splash Screen

Add to `pubspec.yaml`:

```yaml
flutter_native_splash:
  color: "#FFFFFF"
  image: assets/images/splash_logo.png
  android: true
  ios: true
  
  # Optional: Add branding
  branding: assets/images/branding.png
  branding_mode: bottom
  
  # Android 12+
  android_12:
    image: assets/images/splash_logo.png
    color: "#FFFFFF"
```

#### Step 3: Create Splash Logo

Extract just the logo from the splash screen (without text) and save as `splash_logo.png`

#### Step 4: Generate Splash Screens

```bash
flutter pub get
flutter pub run flutter_native_splash:create
```

---

### Method 3: Manual Setup (Advanced)

If you prefer manual setup, follow these platform-specific instructions:

#### Android

1. **App Icon**:
   - Generate multiple sizes using an online tool or image editor
   - Required sizes: 48x48, 72x72, 96x96, 144x144, 192x192
   - Place in `android/app/src/main/res/` directories:
     - `mipmap-mdpi/ic_launcher.png` (48x48)
     - `mipmap-hdpi/ic_launcher.png` (72x72)
     - `mipmap-xhdpi/ic_launcher.png` (96x96)
     - `mipmap-xxhdpi/ic_launcher.png` (144x144)
     - `mipmap-xxxhdpi/ic_launcher.png` (192x192)

2. **Splash Screen**:
   - Create `android/app/src/main/res/drawable/splash.png`
   - Update `android/app/src/main/res/values/styles.xml`:

```xml
<style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
    <item name="android:windowBackground">@drawable/splash</item>
</style>
```

#### iOS

1. **App Icon**:
   - Open `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
   - Replace all icon files with generated sizes
   - Required sizes: 20x20, 29x29, 40x40, 60x60, 76x76, 83.5x83.5, 1024x1024

2. **Splash Screen**:
   - Open `ios/Runner/Assets.xcassets/LaunchImage.imageset/`
   - Replace launch images
   - Update `ios/Runner/Info.plist`

---

## Quick Setup (Recommended Approach)

Here's the fastest way to set everything up:

### 1. Install Packages

```bash
# Add to pubspec.yaml dev_dependencies:
flutter pub add --dev flutter_launcher_icons
flutter pub add --dev flutter_native_splash
```

### 2. Update pubspec.yaml

Add this configuration:

```yaml
# App Icon Configuration
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/images/app_icon.png"
  adaptive_icon_background: "#1976D2"
  adaptive_icon_foreground: "assets/images/app_icon.png"
  remove_alpha_ios: true

# Splash Screen Configuration
flutter_native_splash:
  color: "#FFFFFF"
  image: assets/images/splash_logo.png
  android: true
  ios: true
  android_12:
    image: assets/images/splash_logo.png
    color: "#FFFFFF"
```

### 3. Create Assets Directory

```bash
mkdir -p assets/images
```

### 4. Copy Generated Images

Copy the generated images to:
- `assets/images/app_icon.png` (the app icon)
- `assets/images/splash_logo.png` (extract logo from splash screen)

### 5. Generate All Assets

```bash
flutter pub get
flutter pub run flutter_launcher_icons
flutter pub run flutter_native_splash:create
```

### 6. Clean and Rebuild

```bash
flutter clean
flutter pub get
flutter run
```

---

## Verification

### Check App Icon

1. **Android**:
   - Build and install app
   - Check home screen icon
   - Check app drawer icon
   - Check settings icon

2. **iOS**:
   - Build and install app
   - Check home screen icon
   - Check spotlight search icon
   - Check settings icon

### Check Splash Screen

1. **Android**:
   - Close app completely
   - Relaunch app
   - Splash screen should appear briefly

2. **iOS**:
   - Close app completely
   - Relaunch app
   - Launch screen should appear

---

## Troubleshooting

### Icon Not Updating

**Android**:
```bash
# Clear app data
adb uninstall com.example.fin_track
flutter clean
flutter run
```

**iOS**:
```bash
# Clean build
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter run
```

### Splash Screen Not Showing

1. Verify files are in correct location
2. Check `pubspec.yaml` configuration
3. Run generation command again
4. Clean and rebuild

### Wrong Icon Size

- Regenerate with correct source image (1024x1024)
- Ensure source image is square
- Use PNG format with transparency

---

## Asset Specifications

### App Icon Requirements

- **Format**: PNG with transparency
- **Size**: 1024x1024 pixels (source)
- **Shape**: Square (will be rounded by OS)
- **Color Space**: sRGB
- **Transparency**: Supported (but use solid background)

### Splash Screen Requirements

- **Format**: PNG
- **Aspect Ratio**: 9:16 (mobile portrait)
- **Size**: 1080x1920 pixels (or higher)
- **Safe Area**: Keep important content in center
- **File Size**: < 1MB for performance

---

## Best Practices

1. **App Icon**:
   - Use simple, recognizable design
   - Ensure visibility at small sizes
   - Test on different backgrounds
   - Avoid text (hard to read when small)
   - Use consistent brand colors

2. **Splash Screen**:
   - Keep it simple and fast-loading
   - Match app's primary screen design
   - Don't use as loading screen (bad UX)
   - Keep branding minimal
   - Ensure quick transition to app

3. **Testing**:
   - Test on multiple devices
   - Test on different OS versions
   - Check in light and dark modes
   - Verify all icon sizes

---

## Additional Resources

- [Flutter Icon Guide](https://docs.flutter.dev/deployment/android#adding-a-launcher-icon)
- [flutter_launcher_icons Package](https://pub.dev/packages/flutter_launcher_icons)
- [flutter_native_splash Package](https://pub.dev/packages/flutter_native_splash)
- [Material Design Icons](https://material.io/design/iconography)
- [iOS Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/app-icons)
- [Android Adaptive Icons](https://developer.android.com/guide/practices/ui_guidelines/icon_design_adaptive)

---

## Next Steps

After setting up icons and splash screens:

1. Test on real devices
2. Take screenshots for app stores
3. Prepare app store listings
4. Create promotional graphics
5. Submit to app stores

---

**Your app now has a professional look! 🎨✨**

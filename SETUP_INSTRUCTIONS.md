# Setup Instructions 🛠️

This guide will help you set up the FinTrack application on your development machine.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Configuration](#configuration)
- [Running the App](#running-the-app)
- [Building for Production](#building-for-production)
- [Troubleshooting](#troubleshooting)

## Prerequisites

### Required Software

1. **Flutter SDK** (3.0 or higher)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter --version`

2. **Dart SDK** (3.0 or higher)
   - Comes bundled with Flutter
   - Verify installation: `dart --version`

3. **Git**
   - Download from: https://git-scm.com/downloads
   - Verify installation: `git --version`

### Platform-Specific Requirements

#### For Android Development

1. **Android Studio** (latest version)
   - Download from: https://developer.android.com/studio
   - Install Android SDK (API level 21 or higher)
   - Install Android SDK Command-line Tools
   - Install Android SDK Build-Tools
   - Install Android Emulator

2. **Java Development Kit (JDK)** (11 or higher)
   - Download from: https://www.oracle.com/java/technologies/downloads/

#### For iOS Development (macOS only)

1. **Xcode** (latest version)
   - Download from Mac App Store
   - Install Xcode Command Line Tools: `xcode-select --install`

2. **CocoaPods**
   - Install: `sudo gem install cocoapods`
   - Verify: `pod --version`

### Recommended Tools

- **VS Code** with Flutter extension
- **Android Studio** with Flutter plugin
- **Git GUI** (optional): GitHub Desktop, SourceTree, etc.

## Installation

### Step 1: Clone the Repository

```bash
# Clone the repository
git clone https://github.com/yourusername/fin_track.git

# Navigate to project directory
cd fin_track
```

### Step 2: Verify Flutter Installation

```bash
# Check Flutter installation
flutter doctor

# This should show:
# ✓ Flutter (Channel stable, 3.x.x)
# ✓ Android toolchain
# ✓ Xcode (macOS only)
# ✓ VS Code / Android Studio
# ✓ Connected device
```

Fix any issues reported by `flutter doctor` before proceeding.

### Step 3: Install Dependencies

```bash
# Get all Flutter packages
flutter pub get

# This will download:
# - flutter_riverpod
# - sqflite
# - go_router
# - dartz
# - uuid
# - equatable
# - and other dependencies
```

### Step 4: Verify Installation

```bash
# Check for any issues
flutter analyze

# Should show: "No issues found!"
# (Some deprecation warnings are okay)
```

## Configuration

### Database Configuration

The app uses SQLite for local storage. No additional configuration needed.

The database will be automatically created on first run at:
- **Android**: `/data/data/com.example.fin_track/databases/fin_track.db`
- **iOS**: `~/Library/Application Support/fin_track.db`

### App Configuration

Edit `lib/core/constants/constants.dart` to customize:

```dart
// App name
const String appName = 'FinTrack';

// Database version
const int databaseVersion = 1;

// Default currency
const String defaultCurrency = 'USD';
```

## Running the App

### Development Mode

#### 1. List Available Devices

```bash
flutter devices

# Example output:
# Chrome (web) • chrome • web-javascript • Google Chrome 120.0
# Android SDK (mobile) • emulator-5554 • android-x86 • Android 13 (API 33)
# iPhone 15 Pro (mobile) • 12345678-1234-1234-1234-123456789012 • ios • iOS 17.0
```

#### 2. Run on Specific Device

```bash
# Run on Android emulator
flutter run -d emulator-5554

# Run on iOS simulator
flutter run -d "iPhone 15 Pro"

# Run on physical device (auto-detected)
flutter run

# Run with hot reload enabled (default)
flutter run
```

#### 3. Development Features

While running in development mode:
- Press `r` to hot reload
- Press `R` to hot restart
- Press `p` to toggle performance overlay
- Press `o` to toggle platform (Android/iOS)
- Press `q` to quit

### Debug Mode

```bash
# Run in debug mode with verbose logging
flutter run --debug --verbose

# Run with specific flavor (if configured)
flutter run --flavor development
```

### Profile Mode

```bash
# Run in profile mode (for performance testing)
flutter run --profile
```

## Building for Production

### Android

#### 1. Configure Signing

Create `android/key.properties`:

```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=your_key_alias
storeFile=path/to/your/keystore.jks
```

#### 2. Build APK

```bash
# Build release APK
flutter build apk --release

# Output: build/app/outputs/flutter-apk/app-release.apk

# Build split APKs (smaller size)
flutter build apk --split-per-abi --release
```

#### 3. Build App Bundle (for Play Store)

```bash
# Build release app bundle
flutter build appbundle --release

# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS

#### 1. Configure Signing

Open `ios/Runner.xcworkspace` in Xcode:
1. Select Runner in project navigator
2. Select "Signing & Capabilities" tab
3. Select your team
4. Ensure "Automatically manage signing" is checked

#### 2. Build IPA

```bash
# Build release IPA
flutter build ios --release

# Archive in Xcode for App Store submission
# Open ios/Runner.xcworkspace
# Product > Archive
```

### Web (Optional)

```bash
# Build for web
flutter build web --release

# Output: build/web/
```

## Troubleshooting

### Common Issues

#### 1. "Flutter SDK not found"

**Solution:**
```bash
# Add Flutter to PATH
export PATH="$PATH:/path/to/flutter/bin"

# Add to ~/.bashrc or ~/.zshrc for persistence
echo 'export PATH="$PATH:/path/to/flutter/bin"' >> ~/.bashrc
source ~/.bashrc
```

#### 2. "Android licenses not accepted"

**Solution:**
```bash
flutter doctor --android-licenses
# Accept all licenses
```

#### 3. "CocoaPods not installed" (iOS)

**Solution:**
```bash
sudo gem install cocoapods
pod setup
```

#### 4. "Gradle build failed" (Android)

**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

#### 5. "Pod install failed" (iOS)

**Solution:**
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter run
```

#### 6. "Version conflict" errors

**Solution:**
```bash
flutter clean
flutter pub cache repair
flutter pub get
```

#### 7. Database errors on first run

**Solution:**
- Delete app from device/emulator
- Reinstall: `flutter run`
- Database will be recreated

### Performance Issues

#### Slow Build Times

```bash
# Enable Gradle daemon (Android)
echo "org.gradle.daemon=true" >> android/gradle.properties
echo "org.gradle.parallel=true" >> android/gradle.properties

# Clean build cache
flutter clean
```

#### App Crashes on Startup

1. Check logs:
   ```bash
   # Android
   flutter logs
   
   # iOS
   flutter logs
   ```

2. Verify database initialization in logs
3. Check for missing dependencies

### Getting Help

If you encounter issues not covered here:

1. **Check Flutter documentation**: https://flutter.dev/docs
2. **Search existing issues**: https://github.com/yourusername/fin_track/issues
3. **Create new issue**: Include:
   - Flutter version (`flutter --version`)
   - Error message
   - Steps to reproduce
   - Platform (Android/iOS)

## Development Workflow

### Recommended Setup

1. **IDE**: VS Code or Android Studio
2. **Extensions**:
   - Flutter
   - Dart
   - Riverpod Snippets
   - Error Lens

3. **Hot Reload**: Keep app running and use hot reload for quick iterations

4. **Debugging**:
   ```bash
   # Run with debugging
   flutter run --debug
   
   # Attach debugger in VS Code
   # Run > Start Debugging (F5)
   ```

### Code Quality

```bash
# Format code
flutter format .

# Analyze code
flutter analyze

# Run tests
flutter test

# Generate coverage
flutter test --coverage
```

## Next Steps

After successful setup:

1. Read [USER_GUIDE.md](USER_GUIDE.md) for usage instructions
2. Review [ARCHITECTURE.md](ARCHITECTURE.md) for code structure
3. Check [IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md) for feature details

## Environment Variables (Optional)

Create `.env` file for environment-specific configuration:

```env
# Development
ENV=development
DEBUG=true

# Production
# ENV=production
# DEBUG=false
```

Load in `lib/main.dart`:
```dart
// Add flutter_dotenv package
// Load environment variables
await dotenv.load();
```

---

**Setup complete! You're ready to start developing! 🚀**

# TradesMate Developer Setup Guide

**Version**: 1.0  
**Last Updated**: December 29, 2025

---

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Installation](#installation)
3. [Configuration](#configuration)
4. [Running the Application](#running-the-application)
5. [Building](#building)
6. [Testing](#testing)
7. [Troubleshooting](#troubleshooting)
8. [Development Workflow](#development-workflow)

---

## Prerequisites

### Required Software
- **Flutter SDK**: 3.x or later
- **Dart SDK**: 3.x or later (comes with Flutter)
- **IDE**: 
  - VS Code with Flutter extension, OR
  - Android Studio with Flutter plugin
- **Git**: For version control

### Platform-Specific Requirements

#### For Android Development
- **Android Studio**: Latest stable version
- **Android SDK**: API Level 21 or higher
- **Java Development Kit (JDK)**: Version 11 or higher

#### For iOS Development (macOS only)
- **Xcode**: Latest stable version
- **CocoaPods**: Latest version
- **iOS Simulator**: Included with Xcode

#### For Web Development
- **Chrome**: For debugging

---

## Installation

### 1. Install Flutter

#### macOS
```bash
# Download Flutter SDK
cd ~/development
git clone https://github.com/flutter/flutter.git -b stable

# Add Flutter to PATH (add to ~/.zshrc or ~/.bash_profile)
export PATH="$PATH:$HOME/development/flutter/bin"

# Verify installation
flutter doctor
```

#### Windows
1. Download Flutter SDK from [flutter.dev](https://flutter.dev)
2. Extract to `C:\src\flutter`
3. Add `C:\src\flutter\bin` to PATH
4. Run `flutter doctor`

#### Linux
```bash
# Download Flutter SDK
cd ~/development
git clone https://github.com/flutter/flutter.git -b stable

# Add Flutter to PATH (add to ~/.bashrc)
export PATH="$PATH:$HOME/development/flutter/bin"

# Verify installation
flutter doctor
```

### 2. Verify Installation
```bash
flutter doctor -v
```

Expected output should show:
- ✓ Flutter (Channel stable)
- ✓ Android toolchain
- ✓ Xcode (macOS only)
- ✓ Chrome
- ✓ VS Code or Android Studio

### 3. Clone the Repository
```bash
# Navigate to your workspace
cd ~/Desktop

# Clone the repository
git clone <repository-url> TradesMate-Flutter-api_Intigration

# Navigate to project directory
cd TradesMate-Flutter-api_Intigration
```

### 4. Install Dependencies
```bash
# Get Flutter packages
flutter pub get

# For iOS (macOS only)
cd ios
pod install
cd ..
```

---

## Configuration

### 1. API Configuration

Create or update `lib/config/api_config.dart`:

```dart
class ApiConfig {
  // Development environment
  static const String devBaseUrl = 'https://dev-api.example.com';
  
  // Staging environment
  static const String stagingBaseUrl = 'https://staging-api.example.com';
  
  // Production environment
  static const String prodBaseUrl = 'https://api.example.com';
  
  // Current environment (change based on build)
  static const String baseUrl = devBaseUrl;
  
  // API endpoints
  static const String authEndpoint = '/auth';
  static const String businessesEndpoint = '/businesses';
  static const String customersEndpoint = '/customers';
  static const String jobsEndpoint = '/jobs';
  static const String techniciansEndpoint = '/technicians';
  
  // API version
  static const String apiVersion = 'v1';
  
  // Timeout settings
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
```

### 2. Environment Variables (Optional)

Create `.env` file in project root:
```
API_BASE_URL=https://dev-api.example.com
API_KEY=your_api_key_here
ENVIRONMENT=development
```

**Note**: Add `.env` to `.gitignore` to keep secrets safe.

### 3. Firebase Configuration (if applicable)

#### Android
1. Download `google-services.json` from Firebase Console
2. Place in `android/app/`

#### iOS
1. Download `GoogleService-Info.plist` from Firebase Console
2. Place in `ios/Runner/`

---

## Running the Application

### 1. Check Connected Devices
```bash
flutter devices
```

### 2. Run on Specific Device

#### Android Emulator
```bash
# List available emulators
flutter emulators

# Launch emulator
flutter emulators --launch <emulator_id>

# Run app
flutter run
```

#### iOS Simulator (macOS only)
```bash
# Open simulator
open -a Simulator

# Run app
flutter run
```

#### Physical Device
```bash
# Enable USB debugging on Android device
# Connect device via USB
flutter run
```

#### Chrome (Web)
```bash
flutter run -d chrome
```

### 3. Hot Reload
While app is running:
- Press `r` for hot reload
- Press `R` for hot restart
- Press `q` to quit

### 4. Run with Specific Flavor (if configured)
```bash
# Development
flutter run --flavor dev

# Staging
flutter run --flavor staging

# Production
flutter run --flavor prod
```

---

## Building

### Android APK (Debug)
```bash
flutter build apk --debug
```

### Android APK (Release)
```bash
flutter build apk --release
```

### Android App Bundle (for Play Store)
```bash
flutter build appbundle --release
```

### iOS (macOS only)
```bash
# Debug
flutter build ios --debug

# Release
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

### Build Output Locations
- **Android APK**: `build/app/outputs/flutter-apk/app-release.apk`
- **Android Bundle**: `build/app/outputs/bundle/release/app-release.aab`
- **iOS**: `build/ios/iphoneos/Runner.app`
- **Web**: `build/web/`

---

## Testing

### Run All Tests
```bash
flutter test
```

### Run Specific Test File
```bash
flutter test test/models/business_test.dart
```

### Run Tests with Coverage
```bash
flutter test --coverage
```

### View Coverage Report
```bash
# Install lcov (macOS)
brew install lcov

# Generate HTML report
genhtml coverage/lcov.info -o coverage/html

# Open report
open coverage/html/index.html
```

### Integration Tests
```bash
flutter test integration_test/
```

### Widget Tests
```bash
flutter test test/widgets/
```

---

## Code Quality

### Run Flutter Analyze
```bash
flutter analyze
```

### Format Code
```bash
# Format all files
flutter format .

# Format specific file
flutter format lib/main.dart
```

### Fix Auto-fixable Issues
```bash
dart fix --apply
```

---

## Troubleshooting

### Common Issues

#### 1. "Gradle build failed"
**Solution**:
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

#### 2. "CocoaPods not installed" (iOS)
**Solution**:
```bash
sudo gem install cocoapods
cd ios
pod install
cd ..
```

#### 3. "Package not found"
**Solution**:
```bash
flutter clean
flutter pub get
```

#### 4. "Version conflict"
**Solution**:
```bash
# Delete pubspec.lock
rm pubspec.lock

# Get packages again
flutter pub get
```

#### 5. "Build failed with Xcode"
**Solution**:
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter run
```

#### 6. "Hot reload not working"
**Solution**:
- Press `R` for hot restart
- If still not working, stop and restart the app

### Clear All Caches
```bash
flutter clean
flutter pub cache repair
flutter pub get
```

### Check Flutter Doctor
```bash
flutter doctor -v
```

### Enable Verbose Logging
```bash
flutter run -v
```

---

## Development Workflow

### 1. Create a New Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Make Changes
- Write code
- Add tests
- Update documentation

### 3. Run Quality Checks
```bash
# Format code
flutter format .

# Analyze code
flutter analyze

# Run tests
flutter test

# Check coverage
flutter test --coverage
```

### 4. Commit Changes
```bash
git add .
git commit -m "feat: add your feature description"
```

### 5. Push to Remote
```bash
git push origin feature/your-feature-name
```

### 6. Create Pull Request
- Go to repository on GitHub/GitLab
- Create pull request
- Wait for review

---

## IDE Setup

### VS Code

#### Recommended Extensions
- Flutter
- Dart
- Dart Data Class Generator
- Flutter Widget Snippets
- Error Lens
- GitLens

#### Settings (`.vscode/settings.json`)
```json
{
  "dart.flutterSdkPath": "/path/to/flutter",
  "editor.formatOnSave": true,
  "editor.rulers": [80],
  "dart.lineLength": 80,
  "dart.debugExternalPackageLibraries": true,
  "dart.debugSdkLibraries": false
}
```

### Android Studio

#### Plugins
- Flutter
- Dart
- Rainbow Brackets
- Key Promoter X

#### Settings
1. Go to Preferences > Languages & Frameworks > Flutter
2. Set Flutter SDK path
3. Enable "Format code on save"
4. Set line length to 80

---

## Useful Commands

### Flutter Commands
```bash
# Check Flutter version
flutter --version

# Upgrade Flutter
flutter upgrade

# Clean build
flutter clean

# Get packages
flutter pub get

# Upgrade packages
flutter pub upgrade

# Run app
flutter run

# Build APK
flutter build apk

# Run tests
flutter test

# Analyze code
flutter analyze

# Format code
flutter format .
```

### Dart Commands
```bash
# Run Dart file
dart run lib/main.dart

# Analyze code
dart analyze

# Format code
dart format .

# Fix issues
dart fix --apply
```

---

## Performance Profiling

### Enable Performance Overlay
```bash
flutter run --profile
```

Then in the app, press `P` to toggle performance overlay.

### Profile App
```bash
flutter run --profile
```

### Trace Performance
```bash
flutter run --trace-startup
```

---

## Debugging

### Debug Mode
```bash
flutter run --debug
```

### Enable Debug Logging
```dart
// In main.dart
void main() {
  debugPrint('App started');
  runApp(MyApp());
}
```

### Use Debugger
- Set breakpoints in IDE
- Run in debug mode
- Step through code

### Flutter DevTools
```bash
# Run app in debug mode
flutter run

# Open DevTools
flutter pub global activate devtools
flutter pub global run devtools
```

---

## Resources

### Official Documentation
- [Flutter Docs](https://flutter.dev/docs)
- [Dart Docs](https://dart.dev/guides)
- [Flutter Cookbook](https://flutter.dev/docs/cookbook)

### Community
- [Flutter Community](https://flutter.dev/community)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/flutter)
- [Flutter Discord](https://discord.gg/flutter)

### Learning Resources
- [Flutter YouTube Channel](https://www.youtube.com/c/flutterdev)
- [Flutter Codelabs](https://flutter.dev/docs/codelabs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)

---

## Next Steps

After setup:
1. Read [Architecture Documentation](./ARCHITECTURE.md)
2. Review [API Documentation](./API_DOCUMENTATION.md)
3. Check [Phase 1 Task Checklist](./PHASE1_TASK_CHECKLIST.md)
4. Start contributing!

---

**Need Help?**
- Check [Troubleshooting](#troubleshooting) section
- Run `flutter doctor -v`
- Contact: Anurag Mishra

---

**Last Updated**: December 29, 2025  
**Maintained By**: Anurag Mishra

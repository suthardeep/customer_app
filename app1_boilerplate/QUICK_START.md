# Quick Start Guide

## 📦 What's Included

This boilerplate contains all the functionality from app1, ready to integrate into your existing project.

## 🚀 Quick Integration (5 Steps)

### Step 1: Copy Files
Copy the `lib` folder contents to your project:
```
app1_boilerplate/lib/* → your_project/lib/
```

### Step 2: Add Dependencies
Add to your `pubspec.yaml`:
```yaml
dependencies:
  app_links: ^6.3.1
  http: ^1.2.2
  shared_preferences: ^2.3.2
  url_launcher: ^6.3.1
  device_info_plus: ^12.2.0
```

Run: `flutter pub get`

### Step 3: Configure API
Update `lib/services/api_service.dart`:
- Change `baseUrl` to your API URL
- Change `platform` to your platform identifier

### Step 4: Configure Deep Links
- **Android**: Update `android/app/src/main/AndroidManifest.xml` (see README.md)
- **iOS**: Update `ios/Runner/Info.plist` (see README.md)

### Step 5: Initialize in Your App
Add to your `main.dart`:
```dart
import 'services/deep_link_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final deepLinkService = DeepLinkService();
  deepLinkService.initDeepLinks();
  runApp(MyApp());
}
```

## 📁 File Structure

```
app1_boilerplate/
├── lib/
│   ├── models/              # 8 model files
│   │   ├── api_response.dart
│   │   ├── auth_response.dart
│   │   ├── device.dart
│   │   ├── platform.dart
│   │   ├── profile_response.dart
│   │   ├── refresh_token_response.dart
│   │   ├── send_otp_response.dart
│   │   └── user.dart
│   ├── services/            # 5 service files
│   │   ├── api_service.dart
│   │   ├── app_detector_service.dart
│   │   ├── auth_service.dart
│   │   ├── data_processing_service.dart
│   │   └── deep_link_service.dart
│   ├── screens/             # 3 screen files
│   │   ├── home_screen.dart
│   │   ├── login_screen.dart
│   │   └── otp_screen.dart
│   └── main_example.dart    # Example integration
├── pubspec.yaml            # Dependencies list
├── README.md               # Full documentation
├── INTEGRATION_EXAMPLE.md  # Integration examples
└── QUICK_START.md          # This file
```

## 🔑 Key Features

✅ Phone-based OTP authentication  
✅ Token management (access, refresh, hash)  
✅ Deep linking (Custom URL schemes)  
✅ Universal Links (App Links)  
✅ Cross-app communication  
✅ Automatic token refresh  
✅ Device detection  

## 📚 Documentation

- **README.md** - Complete integration guide with all details
- **INTEGRATION_EXAMPLE.md** - Code examples for different integration scenarios
- **QUICK_START.md** - This quick reference guide

## ⚙️ Configuration Checklist

- [ ] API base URL updated in `api_service.dart`
- [ ] Platform identifier updated in `api_service.dart`
- [ ] Deep link schemes configured (Android & iOS)
- [ ] Universal Links domain configured
- [ ] Dependencies added to `pubspec.yaml`
- [ ] Deep links initialized in `main.dart`
- [ ] Screens integrated into navigation

## 🎯 Next Steps

1. Read **README.md** for detailed instructions
2. Check **INTEGRATION_EXAMPLE.md** for code examples
3. Customize screens to match your app design
4. Test deep linking functionality
5. Test cross-app communication

## 💡 Tips

- Start with test mode enabled in services to test without API calls
- Use the example `main_example.dart` as a starting point
- Customize UI colors and styling to match your brand
- Test deep links on both Android and iOS devices


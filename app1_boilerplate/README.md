# App1 Boilerplate - Integration Guide

This boilerplate contains all the functionality from app1 that can be integrated into your existing Flutter project.

## 📁 Folder Structure

```
app1_boilerplate/
├── lib/
│   ├── models/          # Data models
│   ├── services/        # Business logic services
│   └── screens/         # UI screens
├── pubspec.yaml         # Required dependencies
└── README.md           # This file
```

## 🚀 Integration Steps

### 1. Copy Files to Your Project

Copy the entire `lib` folder contents to your existing project's `lib` folder:

```
app1_boilerplate/lib/models/     → your_project/lib/models/
app1_boilerplate/lib/services/   → your_project/lib/services/
app1_boilerplate/lib/screens/    → your_project/lib/screens/
```

### 2. Add Dependencies

Add the following dependencies to your project's `pubspec.yaml`:

```yaml
dependencies:
  app_links: ^6.3.1
  http: ^1.2.2
  shared_preferences: ^2.3.2
  url_launcher: ^6.3.1
  device_info_plus: ^12.2.0
```

Then run:
```bash
flutter pub get
```

### 3. Configure API Service

Update the API base URL in `lib/services/api_service.dart`:

```dart
static const String baseUrl = 'YOUR_API_BASE_URL';
static const String platform = 'your-platform-identifier';
```

### 4. Configure Deep Links

#### Android Configuration

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<activity
    android:name=".MainActivity"
    ...>
    <!-- Existing intent filters -->
    
    <!-- Deep Link (Custom URL Scheme) -->
    <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="app1" android:host="deeplink" />
    </intent-filter>
    
    <!-- App Link (Universal Link) -->
    <intent-filter android:autoVerify="true">
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data
            android:scheme="https"
            android:host="aavak.finance.com"
            android:pathPrefix="/deeplink" />
    </intent-filter>
</activity>
```

#### iOS Configuration

Add to `ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
    <!-- Deep Link (Custom URL Scheme) -->
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLName</key>
        <string>com.yourapp.deeplink</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>app1</string>
        </array>
    </dict>
    
    <!-- App Link (Universal Link) -->
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLName</key>
        <string>com.yourapp.universallink</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>https</string>
        </array>
    </dict>
</array>

<!-- Associated Domains for Universal Links -->
<key>com.apple.developer.associated-domains</key>
<array>
    <string>applinks:aavak.finance.com</string>
</array>
```

### 5. Integrate into Your Main App

#### Option A: Use as Standalone Screens

Import and use the screens directly:

```dart
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/otp_screen.dart';

// Use in your navigation
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => LoginScreen()),
);
```

#### Option B: Integrate with Existing App Structure

See `INTEGRATION_EXAMPLE.md` for a complete example of integrating with an existing app structure.

### 6. Initialize Deep Links

In your main app initialization, initialize the deep link service:

```dart
import 'services/deep_link_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize deep links
  final deepLinkService = DeepLinkService();
  deepLinkService.initDeepLinks();
  
  runApp(MyApp());
}
```

### 7. Customize Configuration

#### Update App Names and Identifiers

- Update `sourceApp` and `targetApp` in screens where cross-app communication happens
- Update deep link schemes (`app1`, `app2`) to match your app identifiers
- Update domain names in `deep_link_service.dart` for Universal Links

#### Configure FCM (Optional)

If you want to use Firebase Cloud Messaging, update `api_service.dart`:

```dart
import 'package:firebase_messaging/firebase_messaging.dart';

static Future<String> getFcmToken() async {
  return await FirebaseMessaging.instance.getToken() ?? '';
}
```

## 📝 Key Features

### Authentication Flow
- Phone number-based OTP authentication
- Token management (access, refresh, hash tokens)
- Cross-app login support

### Deep Linking
- Custom URL scheme deep links
- Universal Links (App Links)
- Cross-app communication

### Services
- **AuthService**: Manages authentication state and tokens
- **ApiService**: Handles all API calls with automatic token refresh
- **DeepLinkService**: Manages deep link handling and cross-app communication
- **AppDetectorService**: Checks if other apps are installed
- **DataProcessingService**: Processes data between apps

## 🔧 Customization

### Change Platform Identifier

In `lib/services/api_service.dart`:
```dart
static const String platform = 'your-platform-name';
```

### Change Deep Link Schemes

In `lib/services/deep_link_service.dart`:
```dart
// Change 'app2' to your target app's scheme
uri = Uri(scheme: 'app2', host: 'deeplink', queryParameters: data);
```

### Change Universal Link Domain

In `lib/services/deep_link_service.dart`:
```dart
uri = Uri(
  scheme: 'https',
  host: 'your-domain.com',  // Change this
  path: '/deeplink',
  queryParameters: data,
);
```

## 🐛 Troubleshooting

### Deep Links Not Working

1. Verify AndroidManifest.xml and Info.plist configurations
2. For Universal Links, ensure you have a valid `.well-known/apple-app-site-association` file
3. Check that deep link schemes don't conflict with other apps

### API Calls Failing

1. Verify the base URL in `api_service.dart`
2. Check network permissions in AndroidManifest.xml
3. Ensure device has internet connectivity

### Token Refresh Issues

1. Check that refresh tokens are being saved correctly
2. Verify API endpoint for token refresh
3. Check token expiration times

## 📚 Additional Resources

- [Flutter Deep Linking Guide](https://docs.flutter.dev/development/ui/navigation/deep-linking)
- [App Links Documentation](https://developer.android.com/training/app-links)
- [Universal Links Documentation](https://developer.apple.com/ios/universal-links/)

## ⚠️ Important Notes

1. **API Base URL**: Make sure to update the base URL in `api_service.dart` before using in production
2. **Security**: Never commit API keys or sensitive tokens to version control
3. **Platform Identifier**: Update the platform identifier to match your backend configuration
4. **Deep Link Schemes**: Ensure deep link schemes are unique and don't conflict with other apps

## 📄 License

This boilerplate is provided as-is for integration into your existing project.


# Integration Example

This file shows how to integrate app1 functionality into an existing Flutter app.

## Example: Integrating with Existing App Structure

### 1. Update main.dart

```dart
import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'services/deep_link_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize deep links
  final deepLinkService = DeepLinkService();
  deepLinkService.initDeepLinks();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Your App Name',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 1));
    final isLoggedIn = await AuthService.isLoggedIn();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => isLoggedIn ? const HomeScreen() : const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
```

### 2. Using Services in Your Existing Code

```dart
import 'services/auth_service.dart';
import 'services/api_service.dart';

// Check if user is logged in
final isLoggedIn = await AuthService.isLoggedIn();

// Get user tokens
final accessToken = await AuthService.getAccessToken();
final refreshToken = await AuthService.getRefreshToken();

// Make API calls
final profileResponse = await ApiService.getProfile(accessToken!);
```

### 3. Handling Deep Links in Your App

```dart
import 'services/deep_link_service.dart';

class YourScreen extends StatefulWidget {
  @override
  _YourScreenState createState() => _YourScreenState();
}

class _YourScreenState extends State<YourScreen> {
  final DeepLinkService _deepLinkService = DeepLinkService();

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    _deepLinkService.initDeepLinks();
    _deepLinkService.onDeepLinkReceived = (Map<String, String> params) {
      // Handle deep link parameters
      print('Deep link received: $params');
      
      // Example: Handle login request
      if (params['action'] == 'request_login') {
        // Navigate to login or handle login request
      }
    };
  }

  @override
  void dispose() {
    _deepLinkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Your UI
    );
  }
}
```

### 4. Customizing Screens

You can customize the screens to match your app's design:

```dart
// Example: Custom login screen using AuthService
class CustomLoginScreen extends StatelessWidget {
  Future<void> _login(String phone, String otp) async {
    final response = await ApiService.verifyOtp(phone: phone, otp: otp);
    
    if (response.isSuccess && response.data != null) {
      await AuthService.saveTokens(
        accessToken: response.data!.accessToken,
        refreshToken: response.data!.refreshToken,
        hashToken: response.data!.hashToken,
      );
      await AuthService.setLoggedIn(phone);
      // Navigate to home
    }
  }
  
  // Your custom UI
}
```

### 5. Integrating with Existing Navigation

If you're using a navigation package like `go_router` or `auto_route`:

```dart
import 'package:go_router/go_router.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/otp_screen.dart';

final router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => LoginScreen(),
    ),
    GoRoute(
      path: '/otp',
      builder: (context, state) {
        final phone = state.uri.queryParameters['phone'] ?? '';
        return OtpScreen(phoneNumber: phone);
      },
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => HomeScreen(),
    ),
  ],
);
```

### 6. State Management Integration

If you're using a state management solution like Provider, Riverpod, or Bloc:

```dart
// Example with Provider
class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String? _phoneNumber;

  bool get isLoggedIn => _isLoggedIn;
  String? get phoneNumber => _phoneNumber;

  Future<void> checkLoginStatus() async {
    _isLoggedIn = await AuthService.isLoggedIn();
    _phoneNumber = await AuthService.getPhoneNumber();
    notifyListeners();
  }

  Future<void> login(String phone, String otp) async {
    final response = await ApiService.verifyOtp(phone: phone, otp: otp);
    
    if (response.isSuccess && response.data != null) {
      await AuthService.saveTokens(
        accessToken: response.data!.accessToken,
        refreshToken: response.data!.refreshToken,
        hashToken: response.data!.hashToken,
      );
      await AuthService.setLoggedIn(phone);
      await checkLoginStatus();
    }
  }

  Future<void> logout() async {
    await AuthService.logout();
    await checkLoginStatus();
  }
}
```

## Next Steps

1. Copy the boilerplate files to your project
2. Update configuration (API URLs, platform identifiers, etc.)
3. Integrate screens into your navigation
4. Customize UI to match your app's design
5. Test deep linking functionality
6. Test cross-app communication


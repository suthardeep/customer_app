import 'package:app_links/app_links.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  bool _isInitialized = false;
  DateTime? _lastHandledTime;
  String? _lastHandledUri;
  bool _isProcessing = false; // Flag to prevent duplicate processing

  // Callback function to handle incoming deep links
  Function(Map<String, String>)? onDeepLinkReceived;

  void initDeepLinks() {
    if (_isInitialized) {
      return; // Prevent multiple initializations
    }
    _isInitialized = true;

    // Handle app links when app is already running
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri uri) {
        _handleDeepLink(uri);
      },
      onError: (err) {
        print('Deep link error: $err');
      },
    );

    // Handle app links when app is opened from terminated state
    _appLinks.getInitialLink().then((Uri? uri) {
      if (uri != null) {
        _handleDeepLink(uri);
      }
    });
  }

  void _handleDeepLink(Uri uri) {
    final uriString = uri.toString();
    final now = DateTime.now();

    // Prevent duplicate handling within 1 second or if already processing
    if (_isProcessing) {
      print('Skipping deep link - already processing: $uriString');
      return;
    }

    if (_lastHandledUri == uriString &&
        _lastHandledTime != null &&
        now.difference(_lastHandledTime!).inSeconds < 1) {
      print('Skipping duplicate deep link: $uriString');
      return;
    }

    _lastHandledUri = uriString;
    _lastHandledTime = now;
    _isProcessing = true;

    print('Deep link received: $uri');

    // Parse query parameters
    Map<String, String> params = uri.queryParameters;

    if (onDeepLinkReceived != null) {
      onDeepLinkReceived!(params);
    }
  }

  // Clear deep link state - call this after handling (especially on errors)
  void clearDeepLinkState() {
    _isProcessing = false;
    _lastHandledUri = null;
    _lastHandledTime = null;
    print('Deep link state cleared');
  }

  // Launch App 2 with deep link (for login) or app link (for data)
  Future<bool> launchApp2(Map<String, String> data, {bool useAppLink = false}) async {
    try {
      Uri uri;

      if (useAppLink) {
        // Use App Link (Universal Link) for data exchange
        // Format: https://aavak.finance.com/deeplink?param=value
        uri = Uri(
          scheme: 'https',
          host: 'aavak.finance.com',
          path: '/deeplink',
          queryParameters: data,
        );
      } else {
        // Use Deep Link (Custom URL Scheme) for login
        // Format: app2://deeplink?param=value
        uri = Uri(scheme: 'app2', host: 'deeplink', queryParameters: data);
      }

      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        print('Cannot launch App 2: ${uri.toString()}');
        return false;
      }
    } catch (e) {
      print('Error launching App 2: $e');
      return false;
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
    _isInitialized = false;
    _lastHandledUri = null;
    _lastHandledTime = null;
    _isProcessing = false;
  }
}

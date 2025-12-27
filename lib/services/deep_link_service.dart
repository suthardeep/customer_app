import 'dart:io';
import 'package:aavak_egs/api/enums.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/services/aavak_api_service.dart';
import 'package:aavak_egs/services/app_detector_service.dart';
import 'package:aavak_egs/services/data_processing_service.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  bool _isInitialized = false;
  DateTime? _lastHandledTime;
  String? _lastHandledUri;
  bool _isProcessing = false;

  // Callbacks for UI updates (optional - for custom handling)
  Function(String)? onResponseReceived;
  Function(String)? onDataReceived;
  Function()? onNavigateToLogin;
  Function()? onNavigateToHome;

  // Flag to track if deep link is being processed
  bool get isProcessingDeepLink => _isProcessing;

  void initDeepLinks() {
    if (_isInitialized) {
      return;
    }
    _isInitialized = true;

    // Handle app links when app is already running
    _linkSubscription = _appLinks.uriLinkStream.listen((Uri uri) {
      _handleDeepLink(uri);
    }, onError: (err) {});
  }

  // Get initial link (when app opens from terminated state)
  Future<Uri?> getInitialLink() async {
    try {
      return await _appLinks.getInitialLink();
    } catch (e) {
      return null;
    }
  }

  // Check and handle initial deep link
  // Returns true if a deep link was found and handled, false otherwise
  Future<bool> checkAndHandleInitialLink() async {
    try {
      final uri = await getInitialLink();
      if (uri != null) {
        final params = uri.queryParameters;

        // Mark this URI as handled to prevent duplicate processing from stream
        final uriString = uri.toString();
        _lastHandledUri = uriString;
        _lastHandledTime = DateTime.now();

        // Set processing flag before processing
        _isProcessing = true;

        try {
          // Process the deep link and wait for it to complete
          await _processDeepLinkParams(params);
        } catch (e) {
          // Handle any errors during processing
        } finally {
          // Reset processing flag after a short delay so Splash can continue if needed
          Future.delayed(const Duration(milliseconds: 300), () {
            _isProcessing = false;
          });
        }

        return true; // Deep link was found and processed
      }
      return false; // No deep link found
    } catch (e) {
      _isProcessing = false;
      return false;
    }
  }

  void _handleDeepLink(Uri uri) {
    final uriString = uri.toString();
    final now = DateTime.now();

    if (_isProcessing) {
      return;
    }

    // Check if this URI was already handled (from initial link check)
    // Increase time window to 5 seconds to prevent duplicate processing
    if (_lastHandledUri == uriString &&
        _lastHandledTime != null &&
        now.difference(_lastHandledTime!).inSeconds < 5) {
      return;
    }

    _lastHandledUri = uriString;
    _lastHandledTime = now;
    _isProcessing = true;

    // Parse query parameters
    Map<String, String> params = uri.queryParameters;

    // Process asynchronously but don't block
    _processDeepLinkParams(
      params,
    ).then((_) {}).catchError((e, stackTrace) {}).whenComplete(() {
      // Reset processing flag after a short delay to allow UI to update
      Future.delayed(const Duration(milliseconds: 500), () {
        _isProcessing = false;
      });
    });
  }

  // Centralized deep link processing
  Future<void> _processDeepLinkParams(Map<String, String> params) async {
    if (params.containsKey('action')) {
      final action = params['action'];
      if (action == 'request_login') {
        await _handleLoginRequest();
      } else if (action == 'process_data') {
        final data = params['data'] ?? '';
        await _handleDataProcessing(data);
      }
    } else if (params.containsKey('token') || params.containsKey('response')) {
      final response = params['token'] ?? params['response'] ?? '';
      await _handleResponseReceived(response);
    }
  }

  // Handle login request from Invest app
  Future<void> _handleLoginRequest() async {
    try {
      final isLoggedIn = await AuthService.isLoggedIn();

      if (isLoggedIn) {
        final refreshTokenValue = await AuthService.getRefreshToken();

        if (refreshTokenValue == null || refreshTokenValue.isEmpty) {
          await AuthService.setPendingLoginRequest(true);
          _navigateToLogin();
          return;
        }

        // Try refreshing tokens silently with a couple of attempts before falling back
        bool refreshSuccess = false;
        const int refreshAttempts = 2;
        for (int attempt = 1; attempt <= refreshAttempts; attempt++) {
          try {
            refreshSuccess = await AavakEgsApiService.refreshTokenIfNeeded();
          } catch (e) {
            refreshSuccess = false;
          }
          if (refreshSuccess) break;
          // Small delay before retrying
          if (attempt < refreshAttempts)
            await Future.delayed(const Duration(milliseconds: 300));
        }
        if (!refreshSuccess) {
          await AuthService.setPendingLoginRequest(true);
          _navigateToLogin();
          return;
        }

        final accessToken = await AuthService.getAccessToken();
        if (accessToken == null) {
          await AuthService.setPendingLoginRequest(true);
          _navigateToLogin();
          return;
        }

        String? hashToken;
        const int profileAttempts = 2;
        bool gotProfile = false;
        for (int attempt = 1; attempt <= profileAttempts; attempt++) {
          try {
            final profileResponse = await AavakEgsApiService.getProfile();
            if (profileResponse.status == ApiStatus.success &&
                profileResponse.data != null) {
              hashToken = profileResponse.data!.hashToken;
              gotProfile = true;
              if (hashToken != null && hashToken.isNotEmpty) {
                final refreshToken = await AuthService.getRefreshToken() ?? '';
                await AuthService.saveTokens(
                  accessToken: accessToken,
                  refreshToken: refreshToken,
                  hashToken: hashToken,
                );
              }
              break;
            }
          } catch (e) {}
          if (attempt < profileAttempts)
            await Future.delayed(const Duration(milliseconds: 300));
        }

        if (!gotProfile) {
          hashToken = await AuthService.getHashToken();
        }

        if (hashToken != null && hashToken.isNotEmpty) {
          await _sendTokenToInvest(hashToken);
        } else {
          await AuthService.setPendingLoginRequest(true);
          _navigateToLogin();
        }
      } else {
        await AuthService.setPendingLoginRequest(true);

        try {
          SnackBarUtils.showSimple(
            title: 'Login Request',
            message: 'Aavak Invest requested login. Please login to share credentials.',
            color: AppColors.info,
          );
        } catch (e) {}

        _navigateToLogin();
      }
    } catch (e) {
      await AuthService.setPendingLoginRequest(true);
      _navigateToLogin();
    }
  }

  // Handle data processing request from Invest
  Future<void> _handleDataProcessing(String data) async {
    // Use callback if provided, otherwise show default dialog
    if (onDataReceived != null) {
      onDataReceived!(data);
      return;
    }

    // Default handling: show dialog and process
    final shouldProcess = await _showDataReceivedDialog(data);

    if (shouldProcess) {
      // Process data
      final token = await DataProcessingService.processDataFromInvest(data);

      // Send response back to Invest
      await launchInvest({'token': token, 'response': token});
    }
  }

  // Handle response/token received from Invest
  Future<void> _handleResponseReceived(String response) async {
    // Use callback if provided
    if (onResponseReceived != null) {
      onResponseReceived!(response);
      return;
    }

    // Default handling: show dialog
    _showResponseDialog(response);

    // Call final API if not in test mode
    if (!DataProcessingService.testMode) {
      DataProcessingService.processFinalApiCall(response);
    }
  }

  // Show dialog for data received
  Future<bool> _showDataReceivedDialog(String data) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Data Received'),
        content: Text('Process data: $data?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Process'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // Show response dialog
  void _showResponseDialog(String response) {
    Get.dialog(
      AlertDialog(
        title: const Text('Response from Invest'),
        content: Text(response),
        actions: [TextButton(onPressed: () => Get.back(), child: const Text('OK'))],
      ),
    );
  }

  // Send token to Invest app
  // Uses Universal Link for reliability (as per documentation)
  Future<void> _sendTokenToInvest(String hashToken) async {
    final isInvestInstalled = await AppDetectorService.isInvestInstalled();
    if (!isInvestInstalled) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Invest app is not installed'),
      );
      _navigateToLogin();
      return;
    }

    final data = {
      'hashToken': hashToken,
      'sourceApp': 'aavak-retail',
      'targetApp': 'aavak-invest',
      'from_app': 'egs',
    };

    // Use Universal Link for sending tokens (more reliable as per documentation)
    final success = await launchInvest(data, useAppLink: true);
    if (success) {
      // Close the app after successfully sending token (minimal delay for launch to complete)
      await Future.delayed(const Duration(milliseconds: 100));
      if (Platform.isAndroid) {
        SystemNavigator.pop();
      } else if (Platform.isIOS) {
        exit(0);
      }
    } else {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Failed to launch Invest app'),
      );
    }
  }

  // Send data to Invest app (public method for UI)
  Future<void> sendDataToInvest(String data) async {
    final isInvestInstalled = await AppDetectorService.isInvestInstalled();
    if (!isInvestInstalled) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Invest app is not installed'),
      );
      return;
    }

    final params = {'action': 'process_data', 'from_app': 'egs', 'data': data};

    // Use Universal Link for data exchange
    final success = await launchInvest(params, useAppLink: true);
    if (!success) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Failed to send data to Invest'),
      );
    }
  }

  // Launch invest app with deep link (for login) or app link (for data)
  Future<bool> launchInvest(Map<String, String> data, {bool useAppLink = false}) async {
    try {
      Uri uri;
      Uri? fallbackUri;

      if (useAppLink) {
        // Use App Link (Universal Link) for data exchange
        uri = Uri(
          scheme: 'https',
          host: 'aavak.finance.com',
          path: '/deeplink',
          queryParameters: data,
        );
        // Fallback to custom URL scheme if Universal Link fails
        fallbackUri = Uri(scheme: 'invest', host: 'deeplink', queryParameters: data);
      } else {
        // Use Deep Link (Custom URL Scheme) for login
        uri = Uri(scheme: 'invest', host: 'deeplink', queryParameters: data);
      }

      // Try Universal Link first
      try {
        if (await canLaunchUrl(uri)) {
          final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
          if (launched) {
            return true;
          }
        }
      } catch (e) {}

      // Fallback to custom URL scheme if Universal Link failed
      if (fallbackUri != null) {
        try {
          if (await canLaunchUrl(fallbackUri)) {
            final launched = await launchUrl(
              fallbackUri,
              mode: LaunchMode.externalApplication,
            );
            if (launched) {
              return true;
            }
          }
        } catch (e) {}
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  // Navigation helpers
  void _navigateToLogin() {
    if (onNavigateToLogin != null) {
      onNavigateToLogin!();
    } else {
      Get.offAllNamed(RouterUtils.login);
    }
  }

  // Clear deep link state
  void clearDeepLinkState() {
    _lastHandledUri = null;
    _lastHandledTime = null;
    // Don't reset _isProcessing here - let it reset after delay
  }

  void dispose() {
    _linkSubscription?.cancel();
    _isInitialized = false;
    _lastHandledUri = null;
    _lastHandledTime = null;
    _isProcessing = false;
  }
}

import 'dart:io';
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
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri uri) {
        _handleDeepLink(uri);
      },
      onError: (err) {
        print('Deep link error: $err');
      },
    );
  }

  // Get initial link (when app opens from terminated state)
  Future<Uri?> getInitialLink() async {
    try {
      return await _appLinks.getInitialLink();
    } catch (e) {
      print('Error getting initial link: $e');
      return null;
    }
  }

  // Check and handle initial deep link
  // Returns true if a deep link was found and handled, false otherwise
  Future<bool> checkAndHandleInitialLink() async {
    try {
      final uri = await getInitialLink();
      if (uri != null) {
        print('DeepLinkService: Initial deep link found: $uri');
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
          print('DeepLinkService: Initial deep link processing completed');
        } catch (e, stackTrace) {
          print('DeepLinkService: Error processing initial deep link: $e');
          print('Stack trace: $stackTrace');
        } finally {
          // Keep processing flag true for a bit to prevent immediate navigation
          // It will be reset by the normal flow
        }

        return true; // Deep link was found and processed
      }
      return false; // No deep link found
    } catch (e) {
      print('DeepLinkService: Error checking initial deep link: $e');
      _isProcessing = false;
      return false;
    }
  }

  void _handleDeepLink(Uri uri) {
    final uriString = uri.toString();
    final now = DateTime.now();

    if (_isProcessing) {
      print('Skipping deep link - already processing: $uriString');
      return;
    }

    // Check if this URI was already handled (from initial link check)
    // Increase time window to 5 seconds to prevent duplicate processing
    if (_lastHandledUri == uriString &&
        _lastHandledTime != null &&
        now.difference(_lastHandledTime!).inSeconds < 5) {
      print('Skipping duplicate deep link (already handled): $uriString');
      return;
    }

    _lastHandledUri = uriString;
    _lastHandledTime = now;
    _isProcessing = true;

    print('Deep link received: $uri');

    // Parse query parameters
    Map<String, String> params = uri.queryParameters;

    // Process asynchronously but don't block
    _processDeepLinkParams(params)
        .then((_) {
          print('Deep link processing completed');
        })
        .catchError((e, stackTrace) {
          print('Error handling deep link: $e');
          print('Stack trace: $stackTrace');
        })
        .whenComplete(() {
          // Reset processing flag after a short delay to allow UI to update
          Future.delayed(const Duration(milliseconds: 500), () {
            _isProcessing = false;
            print('Deep link processing flag reset');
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
    print('DeepLinkService: Handling login request');

    try {
      final isLoggedIn = await AuthService.isLoggedIn();
      print('DeepLinkService: User logged in status: $isLoggedIn');

      if (isLoggedIn) {
        // User is logged in - refresh token and send hashToken
        print('DeepLinkService: User is logged in, refreshing token...');

        final refreshTokenValue = await AuthService.getRefreshToken();
        if (refreshTokenValue == null || refreshTokenValue.isEmpty) {
          print('DeepLinkService: No refresh token found, redirecting to login');
          await AuthService.setPendingLoginRequest(true);
          _navigateToLogin();
          return;
        }

        // Refresh token - this updates access and refresh tokens
        print('DeepLinkService: Refreshing token...');
        final refreshSuccess = await AavakEgsApiService.refreshTokenIfNeeded();
        if (!refreshSuccess) {
          print('DeepLinkService: Failed to refresh token, redirecting to login');
          await AuthService.setPendingLoginRequest(true);
          _navigateToLogin();
          return;
        }

        // Get hashToken from profile API (refresh token API doesn't return hashToken)
        final accessToken = await AuthService.getAccessToken();
        if (accessToken == null) {
          print('DeepLinkService: No access token after refresh');
          await AuthService.setPendingLoginRequest(true);
          _navigateToLogin();
          return;
        }

        print('DeepLinkService: Getting hashToken from profile API...');
        final profileResponse = await AavakEgsApiService.getProfile(accessToken);
        String? hashToken;

        if (profileResponse.isSuccess && profileResponse.data != null) {
          // ProfileResponse model includes hashToken field - use it
          hashToken = profileResponse.data!.hashToken;

          if (hashToken != null && hashToken.isNotEmpty) {
            // Update hashToken in storage
            final refreshToken = await AuthService.getRefreshToken() ?? '';
            await AuthService.saveTokens(
              accessToken: accessToken,
              refreshToken: refreshToken,
              hashToken: hashToken,
            );
            print('DeepLinkService: HashToken updated from profile API');
          } else {
            // Fallback to stored hashToken
            hashToken = await AuthService.getHashToken();
            print(
              'DeepLinkService: HashToken not in profile response, using stored value',
            );
          }
        } else {
          // Fallback to stored hashToken
          hashToken = await AuthService.getHashToken();
          print('DeepLinkService: Profile API failed, using stored hashToken');
        }

        print(
          'DeepLinkService: HashToken retrieved: ${hashToken != null && hashToken.isNotEmpty ? "Found (${hashToken.length} chars)" : "Empty or null"}',
        );

        if (hashToken != null && hashToken.isNotEmpty) {
          // Send to Invest - this will close the app
          print('DeepLinkService: Sending hashToken to Invest...');
          await _sendTokenToInvest(hashToken);
          // App will close after sending, so no navigation needed
        } else {
          print('DeepLinkService: HashToken is empty, cannot send to Invest');
          await AuthService.setPendingLoginRequest(true);
          _navigateToLogin();
        }
      } else {
        // User is not logged in - set pending flag and navigate to login
        print('DeepLinkService: User is not logged in, redirecting to login');
        await AuthService.setPendingLoginRequest(true);

        // Show snackbar only if we can (might not be available during splash)
        try {
          SnackBarUtils.showSimple(
            title: 'Login Request',
            message: 'Aavak Invest requested login. Please login to share credentials.',
            color: AppColors.info,
          );
        } catch (e) {
          print('DeepLinkService: Could not show snackbar: $e');
        }

        _navigateToLogin();
      }
    } catch (e, stackTrace) {
      print('DeepLinkService: Error in _handleLoginRequest: $e');
      print('Stack trace: $stackTrace');
      // On error, navigate to login as fallback
      await AuthService.setPendingLoginRequest(true);
      _navigateToLogin();
    }
  }

  // Handle data processing request from Invest
  Future<void> _handleDataProcessing(String data) async {
    print('DeepLinkService: Handling data processing: $data');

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
    print('DeepLinkService: Handling response from Invest: $response');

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
      print('DeepLinkService: Invest app is not installed');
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
      print('DeepLinkService: Successfully sent hashToken to Invest');
      // Close the app after successfully sending token (minimal delay for launch to complete)
      await Future.delayed(const Duration(milliseconds: 100));
      if (Platform.isAndroid) {
        SystemNavigator.pop();
      } else if (Platform.isIOS) {
        exit(0);
      }
    } else {
      print('DeepLinkService: Failed to launch Invest app');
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
            print('DeepLinkService: Successfully launched via Universal Link');
            return true;
          }
        }
      } catch (e) {
        print('DeepLinkService: Universal Link failed: $e');
      }

      // Fallback to custom URL scheme if Universal Link failed
      if (fallbackUri != null) {
        print('DeepLinkService: Falling back to custom URL scheme');
        try {
          if (await canLaunchUrl(fallbackUri)) {
            final launched = await launchUrl(
              fallbackUri,
              mode: LaunchMode.externalApplication,
            );
            if (launched) {
              print('DeepLinkService: Successfully launched via custom URL scheme');
              return true;
            }
          }
        } catch (e) {
          print('DeepLinkService: Custom URL scheme also failed: $e');
        }
      }

      print('Cannot launch invest app: ${uri.toString()}');
      return false;
    } catch (e) {
      print('Error launching invest app: $e');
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

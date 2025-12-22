import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/services/deep_link_service.dart';
import 'package:aavak_egs/utils/router_utils.dart';

class SplashController extends GetxController with GetTickerProviderStateMixin {
  final DeepLinkService _deepLinkService = DeepLinkService();
  final isHandlingDeepLink = false.obs;
  final isOpenedFromDeepLink = false.obs;

  late AnimationController logoAnimationController;
  late AnimationController textAnimationController;
  late Animation<double> logoScale;
  late Animation<double> logoRotation;
  late Animation<Offset> logoPosition;
  late Animation<double> logoOpacity;
  late Animation<Offset> textSlide;
  late Animation<double> textOpacity;

  @override
  void onInit() {
    super.onInit();
    _setupAnimations();
    _initDeepLinks();
    _checkLoginStatus();
  }

  void _setupAnimations() {
    // Logo animation: 1.2 seconds - scale and rotate
    logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Text animation: 0.8 seconds - slides in from right to left
    textAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Logo scale: 0 to 1
    logoScale = Tween<double>(
      begin: 0.0,
      end: 0.8,
    ).animate(CurvedAnimation(parent: logoAnimationController, curve: Curves.easeOut));

    // Logo rotation: 0 to 2 radians (360 degrees)
    logoRotation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: logoAnimationController, curve: Curves.easeOut));

    // Logo position: center (0, 0) to left (-0.3, 0) when text animation starts
    logoPosition = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.8, 0),
    ).animate(CurvedAnimation(parent: textAnimationController, curve: Curves.easeOut));

    // Logo opacity: 1 to 0 (fades out when text appears)
    logoOpacity = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: textAnimationController, curve: Curves.easeOut));

    // Text slide: from right (1.0, 0) to left (0, 0)
    textSlide = Tween<Offset>(
      begin: const Offset(-1.0, 0),
      end: const Offset(0, 0),
    ).animate(CurvedAnimation(parent: textAnimationController, curve: Curves.easeOut));

    // Text opacity: 0 to 1
    textOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: textAnimationController, curve: Curves.easeOut));

    // Start logo animation
    logoAnimationController.forward();

    // Start text animation after logo settles (1.2s)
    Future.delayed(const Duration(milliseconds: 1200), () {
      textAnimationController.forward();
    });
  }

  void _initDeepLinks() {
    // Initialize deep links - all logic is centralized in DeepLinkService
    _deepLinkService.initDeepLinks();

    // Set navigation callback
    _deepLinkService.onNavigateToLogin = () {
      // Mark that a deep-link login navigation is in progress
      isHandlingDeepLink.value = true;
      // Navigate to the login route (not onboarding) so Invest login requests
      // bring the user to the login flow as other controllers do.
      Get.offAllNamed(RouterUtils.login);
    };

    // Detect if the app was opened from an initial deep link so we can
    // skip long splash animations and proceed faster.
    _deepLinkService
        .getInitialLink()
        .then((uri) {
          if (uri != null) {
            isOpenedFromDeepLink.value = true;
            print('SplashController: App opened from deep link: $uri');
          }
        })
        .catchError((e) {});
  }

  Future<void> _checkLoginStatus() async {
    print('SplashScreen: Starting login status check...');

    // Wait for animation to complete (minimum 2 seconds for full sequence)
    // If the app was opened from a deep link, skip the wait so processing
    // can begin immediately and navigation isn't delayed by the animation.
    if (!isOpenedFromDeepLink.value) {
      await Future.delayed(const Duration(milliseconds: 2000));
    } else {
      print('SplashScreen: Skipping animation wait because app opened from deep link');
    }

    // First, check for initial deep link (when app opens from terminated state)
    // This must complete before checking login status
    final hadDeepLink = await _deepLinkService.checkAndHandleInitialLink();
    print('SplashScreen: Initial deep link check result: $hadDeepLink');

    // If deep link was found, wait for processing to complete
    if (hadDeepLink) {
      print('SplashScreen: Deep link found, waiting for processing...');
      // Wait for deep link processing to complete (max 3 seconds, check every 50ms)
      for (int i = 0; i < 60; i++) {
        await Future.delayed(const Duration(milliseconds: 50));

        // Check if still processing
        final stillProcessing =
            _deepLinkService.isProcessingDeepLink || isHandlingDeepLink.value;

        if (!stillProcessing) {
          print('SplashScreen: Deep link processing completed after ${i * 50}ms');
          break;
        }

        // If we've waited too long, break anyway
        if (i == 59) {
          print('SplashScreen: Deep link processing timeout, continuing...');
        }
      }

      // Final check - if still processing or handling, don't navigate
      if (_deepLinkService.isProcessingDeepLink || isHandlingDeepLink.value) {
        print('SplashScreen: Deep link still processing, skipping navigation');
        return;
      }
    }

    // Minimal delay to ensure any immediate async operations complete
    await Future.delayed(const Duration(milliseconds: 100));

    // Final check before navigation
    if (_deepLinkService.isProcessingDeepLink || isHandlingDeepLink.value) {
      print('SplashScreen: Deep link handling in progress, skipping navigation');
      return;
    }

    // Check login status
    final isLoggedIn = await AuthService.isLoggedIn();
    print('SplashScreen: User logged in: $isLoggedIn');

    // Only navigate if not handling deep link
    if (!_deepLinkService.isProcessingDeepLink && !isHandlingDeepLink.value) {
      final route = isLoggedIn ? RouterUtils.dashboard : RouterUtils.onboarding;
      print('SplashScreen: Navigating to $route');
      Get.offAllNamed(route);
    } else {
      print(
        'SplashScreen: Skipping navigation - processing: ${_deepLinkService.isProcessingDeepLink}, handling: ${isHandlingDeepLink.value}',
      );
    }
  }

  @override
  void onClose() {
    logoAnimationController.dispose();
    textAnimationController.dispose();
    super.onClose();
  }
}

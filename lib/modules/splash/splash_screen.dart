import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/services/deep_link_service.dart';
import 'package:aavak_egs/utils/router_utils.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  final DeepLinkService _deepLinkService = DeepLinkService();
  bool _isHandlingDeepLink = false;

  late AnimationController _logoAnimationController;
  late AnimationController _nameAnimationController;
  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<Offset> _logoPosition;
  late Animation<Offset> _textSlide;
  late Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initDeepLinks();
    _checkLoginStatus();
  }

  void _setupAnimations() {
    // Logo animation: 1.2 seconds - scale, rotate, move from center to left
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Text animation: 0.8 seconds - slides in from left to right
    _nameAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Logo scale: 0 to 1
    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoAnimationController, curve: Curves.easeOut),
    );

    // Logo rotation: 0 to 2 radians (360 degrees)
    _logoRotation = Tween<double>(begin: 0.0, end: 2.0).animate(
      CurvedAnimation(parent: _logoAnimationController, curve: Curves.easeOut),
    );

    // Logo position: center (0, 0) to left (-0.3, 0)
    _logoPosition =
        Tween<Offset>(begin: Offset.zero, end: const Offset(-0.3, 0)).animate(
          CurvedAnimation(
            parent: _logoAnimationController,
            curve: Curves.easeOut,
          ),
        );

    // Text slide: from far left (-1.0, 0) to right (0, 0)
    _textSlide = Tween<Offset>(begin: const Offset(-1.0, 0), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _nameAnimationController,
            curve: Curves.easeOut,
          ),
        );

    // Text opacity: 0 to 1
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _nameAnimationController, curve: Curves.easeOut),
    );

    // Start logo animation
    _logoAnimationController.forward();

    // Start text animation after logo completes (1.2s)
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        _nameAnimationController.forward();
      }
    });
  }

  void _initDeepLinks() {
    // Initialize deep links - all logic is centralized in DeepLinkService
    _deepLinkService.initDeepLinks();

    // Set navigation callback
    _deepLinkService.onNavigateToLogin = () {
      if (mounted) {
        _isHandlingDeepLink = true;
        Get.offAllNamed(RouterUtils.login);
      }
    };
  }

  Future<void> _checkLoginStatus() async {
    print('SplashScreen: Starting login status check...');

    // Wait for animation to complete (minimum 2 seconds for full sequence)
    await Future.delayed(const Duration(milliseconds: 2000));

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
            _deepLinkService.isProcessingDeepLink || _isHandlingDeepLink;

        if (!stillProcessing) {
          print(
            'SplashScreen: Deep link processing completed after ${i * 50}ms',
          );
          break;
        }

        // If we've waited too long, break anyway
        if (i == 59) {
          print('SplashScreen: Deep link processing timeout, continuing...');
        }
      }

      // Final check - if still processing or handling, don't navigate
      if (_deepLinkService.isProcessingDeepLink || _isHandlingDeepLink) {
        print('SplashScreen: Deep link still processing, skipping navigation');
        return;
      }
    }

    // Minimal delay to ensure any immediate async operations complete
    await Future.delayed(const Duration(milliseconds: 100));

    // Final check before navigation
    if (_deepLinkService.isProcessingDeepLink || _isHandlingDeepLink) {
      print(
        'SplashScreen: Deep link handling in progress, skipping navigation',
      );
      return;
    }

    // Check login status
    final isLoggedIn = await AuthService.isLoggedIn();
    print('SplashScreen: User logged in: $isLoggedIn');

    // Only navigate if not handling deep link and widget is still mounted
    if (mounted &&
        !_deepLinkService.isProcessingDeepLink &&
        !_isHandlingDeepLink) {
      final route = isLoggedIn ? RouterUtils.dashboard : RouterUtils.login;
      print('SplashScreen: Navigating to $route');
      Get.offAllNamed(route);
    } else {
      print(
        'SplashScreen: Skipping navigation - mounted: $mounted, processing: ${_deepLinkService.isProcessingDeepLink}, handling: $_isHandlingDeepLink',
      );
    }
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _nameAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF8B5CF6), // Purple
              const Color(0xFF3B82F6), // Blue
            ],
          ),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo animation: scales, rotates 360, and moves left
              SlideTransition(
                position: _logoPosition,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: RotationTransition(
                    turns: _logoRotation,
                    child: Image.asset(
                      'assets/images/logo_icon.png',
                      width: 120,
                      height: 120,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // Text animation: slides in from left to right with fade
              SlideTransition(
                position: _textSlide,
                child: FadeTransition(
                  opacity: _textOpacity,
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 150,
                    height: 45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

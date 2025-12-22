import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/splash/splash_controller.dart';

class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put<SplashController>(SplashController());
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
        child: Stack(
          children: [
            // Base logo animation: scales, rotates 360, moves to left, then fades out
            Center(
              child: SlideTransition(
                position: controller.logoPosition,
                child: FadeTransition(
                  opacity: controller.logoOpacity,
                  child: ScaleTransition(
                    scale: controller.logoScale,
                    child: RotationTransition(
                      turns: controller.logoRotation,
                      child: SvgPicture.asset(
                        'assets/svgs/base_logo.svg',
                        width: 120,
                        height: 120,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Full logo+text: slides in from right to left, taking full width
            Center(
              child: SlideTransition(
                position: controller.textSlide,
                child: FadeTransition(
                  opacity: controller.textOpacity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: SvgPicture.asset(
                      'assets/svgs/animation_logo.svg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

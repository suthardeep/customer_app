import 'package:aavak_egs/utils/extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:aavak_egs/modules/auth/onboarding/onboarding_controller.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/const/asset_const.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnboardingController());

    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              AssetConst.onboardingBg,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.grey[200],
              ),
            ),
          ),
          // Gradient Overlay only at the bottom (under the content)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.45,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withAlphaOpacity(0.6),
                    Colors.black,
                  ],
                ),  
              ),
            ),
          ),
          // Content
          SafeArea(
            child: BackdropFilter(
              filter: ColorFilter.mode(Colors.black54, BlendMode.srcOut),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 28.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Spacer(),
                    // Bottom Section: logo on left, paragraph on right
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.asset(
                          'assets/svgs/animation_logo.svg',
                          width: 144,
                        ),
                        18.g,
                        const CustomText(
                          text:
                              'Smart finds for smarter living because the right choices, at the right prices, can turn ordinary moments into effortless, elevated experiences.',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    // Get Started Button
                    CustomRaisedButton(
                      onTap: () => controller.navigateToLogin(),
                      text: 'Get Started',
                      width: double.infinity,
                      bgColor: AppColors.brandPrimary,
                      textColor: Colors.white,
                      border: 8,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

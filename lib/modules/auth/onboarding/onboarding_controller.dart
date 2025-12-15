import 'package:get/get.dart';
import 'package:aavak_egs/utils/router_utils.dart';

class OnboardingController extends GetxController {
  void navigateToLogin() {
    Get.offAllNamed(RouterUtils.login);
  }

  void navigateToSignUp() {
    Get.offAllNamed(RouterUtils.signup);
  }
}

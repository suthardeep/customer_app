import 'package:get/get.dart';

// Import your screens and controllers here
import 'package:aavak_egs/modules/auth/login/login_controller.dart';
import 'package:aavak_egs/modules/auth/login/login_screen.dart';
import 'package:aavak_egs/modules/auth/otp/otp_controller.dart';
import 'package:aavak_egs/modules/auth/otp/otp_screen.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/modules/home/home_screen.dart';
import 'package:aavak_egs/modules/splash/splash_screen.dart';

class RouterUtils {
  RouterUtils._();

  // Initial route is always splash screen
  static String get initialRouter => RouterUtils.splash;

  /// Auth Routes
  static String get login => "/login";
  static String get phoneLogin => "/phone_login";
  static String get otp => "/otp_screen";
  static String get accountCreate => "/account_create";
  static String get splash => "/splash";

  /// Dashboard Routes
  static String get dashboard => "/dashboard";

  // Add your custom routes here
  // static String get profile => "/profile";
  // static String get settings => "/settings";

  static List<GetPage> get pages => [
    // Splash Screen
    GetPage(name: splash, page: () => const SplashScreen()),

    // Dashboard
    GetPage(
      name: dashboard,
      page: () => const HomeScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => HomeController())),
    ),

    // Auth Screens
    GetPage(
      name: login,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => LoginController())),
    ),

    GetPage(
      name: otp,
      page: () => const OtpScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => OtpController())),
    ),

    // Add more routes as needed
    // GetPage(
    //   name: profile,
    //   page: () => const ProfileScreen(),
    //   binding: BindingsBuilder(() => Get.lazyPut(() => ProfileController())),
    // ),
  ];
}

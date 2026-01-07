import 'package:aavak_egs/modules/cart/cart_controller.dart';
import 'package:aavak_egs/modules/category/category_detail_controller.dart';
import 'package:aavak_egs/modules/category/subcategory_detail_controller.dart';
import 'package:aavak_egs/modules/explore/explore_controller.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/modules/search/search_controller.dart';
import 'package:aavak_egs/modules/search/search_screen.dart';
import 'package:get/get.dart';

// Import your screens and controllers here
import 'package:aavak_egs/modules/auth/onboarding/onboarding_controller.dart';
import 'package:aavak_egs/modules/auth/onboarding/onboarding_screen.dart';
import 'package:aavak_egs/modules/auth/login/login_controller.dart';
import 'package:aavak_egs/modules/auth/login/login_screen.dart';
import 'package:aavak_egs/modules/auth/signup/signup_controller.dart';
import 'package:aavak_egs/modules/auth/signup/signup_screen.dart';
import 'package:aavak_egs/modules/auth/otp/otp_controller.dart';
import 'package:aavak_egs/modules/auth/otp/otp_screen.dart';
import 'package:aavak_egs/modules/dashboard/dashboard_controller.dart';
import 'package:aavak_egs/modules/dashboard/dashboard_screen.dart';
import 'package:aavak_egs/modules/splash/splash_controller.dart';
import 'package:aavak_egs/modules/splash/splash_screen.dart';
import 'package:aavak_egs/modules/no_connection/no_connection_screen.dart';

import 'package:aavak_egs/modules/category/category_detail_screen.dart';
import 'package:aavak_egs/modules/category/subcategory_detail_screen.dart';
import 'package:aavak_egs/modules/product/product_detail_screen.dart';
import 'package:aavak_egs/modules/product/product_detail_controller.dart';
import 'package:aavak_egs/modules/wishlist/wishlist_screen.dart';
import 'package:aavak_egs/modules/wishlist/wishlist_controller.dart';
import 'package:aavak_egs/modules/profile/profile_controller.dart';
import 'package:aavak_egs/modules/profile/profile_screen.dart';
import 'package:aavak_egs/modules/profile/profile_edit_controller.dart';
import 'package:aavak_egs/modules/profile/profile_edit_screen.dart';
import 'package:aavak_egs/modules/wishlist/wishlist_detail_screen.dart';
import 'package:aavak_egs/modules/cart/cart_screen.dart';
import 'package:aavak_egs/modules/orders/orders_screen.dart';
import 'package:aavak_egs/modules/orders/orders_controller.dart';
import 'package:aavak_egs/modules/orders/return_order/return_order_screen.dart';
import 'package:aavak_egs/modules/orders/return_order/return_order_controller.dart';
import 'package:aavak_egs/modules/wallet/wallet_screen.dart';
import 'package:aavak_egs/modules/wallet/wallet_controller.dart';
import 'package:aavak_egs/modules/payment/payment_selection_screen.dart';
import 'package:aavak_egs/modules/payment/payment_controller.dart';

class RouterUtils {
  RouterUtils._();

  // Initial route is always splash screen
  static String get initialRouter => RouterUtils.splash;

  /// Auth Routes
  static String get onboarding => "/onboarding";
  static String get login => "/login";
  static String get signup => "/signup";
  static String get phoneLogin => "/phone_login";
  static String get otp => "/otp_screen";
  static String get accountCreate => "/account_create";
  static String get splash => "/splash";

  /// Dashboard Routes
  static String get dashboard => "/dashboard";

  // Category Detail Route
  static String get categoryDetail => "/category_detail";
  static String get subCategoryDetail => "/subcategory_detail";
  static String get productDetail => "/product_detail";
  static String get noConnection => "/no_connection";
  static String get wishlist => "/wishlist";
  static String get wishlistDetail => "/wishlist_detail";
  static String get cart => "/cart";
  static String get searchScreen => "/search_screen";
  static String get profile => "/profile";
  static String get profileEdit => "/profile_edit";
  static String get orders => "/orders";
  static String get returnOrder => "/return_order";
  static String get wallet => "/wallet";
  static String get paymentSelection => "/payment_selection";

  static List<GetPage> get pages => [
    // Splash Screen
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => SplashController())),
    ),

    // Dashboard
    GetPage(
      name: dashboard,
      page: () => const DashboardScreen(),
      bindings: [
        // Add other bindings if necessary
        BindingsBuilder(() => Get.lazyPut(() => DashboardController())),
        BindingsBuilder(() => Get.lazyPut(() => HomeController())),
        BindingsBuilder(() => Get.lazyPut(() => ExploreController())),
      ],
    ),

    GetPage(
      name: onboarding,
      page: () => const OnboardingScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => OnboardingController())),
    ),

    GetPage(
      name: login,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => LoginController())),
    ),

    GetPage(
      name: signup,
      page: () => const SignupScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => SignupController())),
    ),

    GetPage(
      name: otp,
      page: () => const OtpScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => OtpController())),
    ),

    // Category Detail Screen
    GetPage(
      name: categoryDetail,
      page: () => const CategoryDetailScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => CategoryDetailController())),
      // Controller is injected in the screen using Get.put with arguments
    ),
    GetPage(
      name: subCategoryDetail,
      page: () => const SubCategoryDetailScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => SubCategoryDetailController())),
    ),
    GetPage(
      name: productDetail,
      page: () => const ProductDetailScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => ProductDetailController())),
    ),
    GetPage(
      name: wishlist,
      page: () => const WishlistScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<WishlistController>()) {
          Get.put(WishlistController(), permanent: true);
        }
      }),
    ),
    GetPage(
      name: wishlistDetail,
      page: () => const WishlistDetailScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<WishlistController>()) {
          Get.put(WishlistController(), permanent: true);
        }
      }),
    ),
    GetPage(name: noConnection, page: () => const NoConnectionScreen()),
    GetPage(
      name: cart,
      page: () => const CartScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => CartController())),
    ),
    GetPage(
      name: searchScreen,
      page: () => const SearchScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => SearchScreenController())),
    ),
    GetPage(
      name: profile,
      page: () => const ProfileScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => ProfileController())),
    ),
    GetPage(
      name: profileEdit,
      page: () => const ProfileEditScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => ProfileEditController())),
    ),
    GetPage(
      name: orders,
      page: () => const OrdersScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => OrdersController())),
    ),
    GetPage(
      name: returnOrder,
      page: () => const ReturnOrderScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => ReturnOrderController())),
    ),
    GetPage(
      name: wallet,
      page: () => const WalletScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => WalletController())),
    ),
    GetPage(
      name: paymentSelection,
      page: () => const PaymentSelectionScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => PaymentController())),
    ),
    // Add more routes as needed
    // GetPage(
    //   name: profile,
    //   page: () => const ProfileScreen(),
    //   binding: BindingsBuilder(() => Get.lazyPut(() => ProfileController())),
    // ),
  ];
}

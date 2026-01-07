import 'package:aavak_egs/models/user_model.dart';
import 'package:aavak_egs/services/storage_service/storage.dart';
import 'package:aavak_egs/services/firebase_service/firebase_service.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:get/get.dart';

class AppUtils {
  AppUtils._() {
    _checkLogin();
  }

  static final Rx<UserModel?> _userDetails = Rx<UserModel?>(null);
  static bool _isLoggedInFromAuthService = false;

  static set userDetails(UserModel? user) => _userDetails.value = user;

  // Check login status from both UserModel and AuthService
  static bool get isLogin {
    // Check if user has auth token in UserModel
    final hasUserAuthToken = _userDetails.value?.authToken != null;
    // Check if logged in via AuthService (stored in secure storage)
    return hasUserAuthToken || _isLoggedInFromAuthService;
  }

  static Rx<UserModel> get userDetails =>
      _userDetails.value != null ? _userDetails.value!.obs : (UserModel().obs);

  static Future<void> initDependency() async {
    /// Firebase services
    await FirebaseService.instance.init();

    /// Storage
    await Storage.instance.initHive();

    await _checkLogin();
  }

  static Future<void> updateUser() async {
    try {
      // Check user from Hive storage
      await Storage.instance.getUser().then((value) async {
        if (value != null) {
          AppUtils.userDetails = value;
        }
      });
    } catch (e) {
      AppUtils.userDetails = null;
    }
  }

  static Future<void> _checkLogin() async {
    try {
      // Check login state from AuthService (stored in secure storage)
      _isLoggedInFromAuthService = await AuthService.isLoggedIn();

      // Check user from Hive storage
      await Storage.instance.getUser().then((value) async {
        if (value != null) {
          AppUtils.userDetails = value;
          if (AppUtils.userDetails.value.authToken != null) {
            // Uncomment and customize based on your needs
            // await AppUtils.getUserDetails();
          }
        }
      });
    } catch (e) {
      AppUtils.userDetails = null;
      _isLoggedInFromAuthService = false;
    }
  }

  // Method to refresh login status (call this after login/logout)
  static Future<void> refreshLoginStatus() async {
    _isLoggedInFromAuthService = await AuthService.isLoggedIn();
  }

  // Add your custom initialization methods here
  // Example:
  // static Future<void> getUserDetails() async {
  //   try {
  //     final response = await Api.client.get<Map<String, dynamic>>(
  //       endPoint: ApiConst.getUserDetails,
  //       directAssign: false,
  //     );
  //     if (response.status == ApiStatus.success) {
  //       // Handle success
  //     }
  //   } catch (e) {
  //     LogsUtils.error("Error fetching user details: ${e.toString()}");
  //   }
  // }
}

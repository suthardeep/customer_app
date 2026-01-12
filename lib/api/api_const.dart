// Add your model imports here
// import 'package:aavak_egs/models/user_model.dart';
import 'package:aavak_egs/models/category_tree_model.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/models/address_model.dart';
import 'package:aavak_egs/models/cart_item.dart';
import 'package:aavak_egs/models/order_model.dart';
import 'package:aavak_egs/models/autocomplete_suggestion.dart';
import 'package:aavak_egs/services/api/product_api_service.dart';

class ApiConst {
  ApiConst._();

  // Updated base URLs - Configure these using environment variables
  // Example: flutter run --dart-define=base_url=https://api.example.com
  static const String baseUrl = String.fromEnvironment(
    "base_url",
    defaultValue: "https://api.example.com",
  );
  static const String baseUrlMedia = String.fromEnvironment(
    "base_media_url",
    defaultValue: "https://media.example.com",
  );

  /// Add model here for decode on api response
  /// if UserModel then add like this UserModel:UserModel.fromJson
  static final Map<Type, Function> decoders = {
    dynamic: (t) => t,
    String: (t) => t,
    Map<String, dynamic>: (t) => t,
    // Add your model decoders here
    // UserModel: (json) => UserModel.fromApiResponse(json),
    // List<UserModel>: (json) => (json as List<dynamic>).map((e) => UserModel.fromJson(e)).toList(),
    CategoryTree: (json) => CategoryTree.fromJson(json),
    List<CategoryTree>: (json) => (json as List<dynamic>)
        .map((e) => CategoryTree.fromJson(e as Map<String, dynamic>))
        .toList(),
    CategoryTreeResponse: (json) => CategoryTreeResponse.fromJson(json),
    Product: (json) => Product.fromJson(json),
    List<Product>: (json) => (json as List<dynamic>)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList(),
    ProductListResponse: (json) => ProductListResponse.fromJson(json),
    AutocompleteResponse: (json) => AutocompleteResponse.fromJson(json),
    AddressModel: (json) => AddressModel.fromJson(json),
    List<AddressModel>: (json) => (json as List<dynamic>)
        .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
        .toList(),
    CartModel: (json) => CartModel.fromJson(json),
    CartItemModel: (json) => CartItemModel.fromJson(json),
    CheckoutSessionModel: (json) => CheckoutSessionModel.fromJson(json),
    RazorpayOrderModel: (json) => RazorpayOrderModel.fromJson(json),
  };

  /// ++++++++++++++++++++++ Auth Endpoints +++++++++++++++++++++++
  static const String sendOtp = "auth/send-otp";
  static const String verifyOtp = "auth/verify-otp";
  static const String register = "auth/register";
  static const String login = "auth/login";
  static const String logout = "auth/logout";
  static const String refreshToken = "auth/refresh-token";
  static const String getProfile = "customer/profile";
  static const String updateProfile = "customer/profile";
  static const String crossAppLogin = "auth/cross-app-login";

  /// ++++++++++++++++++++++ Categories Endpoints +++++++++++++++++++++++
  static const String categoriesTree = "categories/public/tree";

  /// ++++++++++++++++++++++ Products Endpoints +++++++++++++++++++++++
  static const String products = "products";
  static const String productsList = "products/public/list";
  static const String productDetails = "products/public/details";
  static const String productsAutocomplete = "products/public/autocomplete";

  /// ++++++++++++++++++++++ Address Endpoints +++++++++++++++++++++++
  static const String addresses = "addresses";

  /// ++++++++++++++++++++++ Cart Endpoints +++++++++++++++++++++++
  static const String cart = "cart";
  static const String cartItems = "cart/items";

  /// ++++++++++++++++++++++ Order Endpoints +++++++++++++++++++++++
  static const String orders = "orders";
  static const String ordersCheckout = "orders/checkout";
  static const String ordersBuyNow = "orders/buy-now";
  static const String ordersInitiatePayment = "orders/initiate-payment";

  // Add your API endpoints here
  // static const String getUserDetails = "user/details";
  // static const String updateProfile = "user/update";
}

extension BaseApiExtension on String {
  String getMediaUrl() => "${ApiConst.baseUrlMedia}$this";
}

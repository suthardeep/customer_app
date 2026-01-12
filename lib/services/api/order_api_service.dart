import 'package:aavak_egs/api/api.dart';
import 'package:aavak_egs/api/api_const.dart';
import 'package:aavak_egs/api/api_res.dart';
import 'package:aavak_egs/models/order_model.dart';

/// Service for order and checkout-related API calls
class OrderApiService {
  OrderApiService._();
  static final OrderApiService instance = OrderApiService._();

  /// Checkout from cart
  ///
  /// Creates a checkout session from the user's cart
  ///
  /// Parameters:
  /// - [addressId]: Delivery address ID
  /// - [paymentMethod]: Payment method - PREPAID or COD
  /// - [couponCode]: Coupon code to apply (optional)
  /// - [coinsToApply]: Loyalty coins to apply (optional)
  ///
  /// Example:
  /// ```dart
  /// final response = await OrderApiService.instance.checkoutFromCart(
  ///   addressId: 'd32d351d-58dd-4068-ac8b-d0f58ab5d6bb',
  ///   paymentMethod: 'PREPAID',
  ///   couponCode: 'SAVE20',
  ///   coinsToApply: 100,
  /// );
  /// if (response.status == ApiStatus.success) {
  ///   final session = response.data;
  ///   print('Session ID: ${session.id}');
  ///   print('Amount to pay: ${session.amountToPay}');
  /// }
  /// ```
  Future<ApiRes<CheckoutSessionModel>> checkoutFromCart({
    required String addressId,
    required String paymentMethod,
    String? couponCode,
    int? coinsToApply,
  }) async {
    try {
      final requestBody = {
        'addressId': addressId,
        'paymentMethod': paymentMethod,
        if (couponCode != null && couponCode.isNotEmpty)
          'couponCode': couponCode,
        if (coinsToApply != null && coinsToApply > 0)
          'coinsToApply': coinsToApply,
      };

      final response = await Api.client.post<CheckoutSessionModel>(
        endPoint: ApiConst.ordersCheckout,
        requestBody: requestBody,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Buy Now - Skip cart and directly checkout
  ///
  /// Creates a checkout session directly for a single product variant
  ///
  /// Parameters:
  /// - [variantId]: Product variant ID to purchase
  /// - [quantity]: Quantity to purchase
  /// - [addressId]: Delivery address ID
  /// - [paymentMethod]: Payment method - PREPAID or COD
  /// - [coinsToApply]: Loyalty coins to apply (optional)
  ///
  /// Example:
  /// ```dart
  /// final response = await OrderApiService.instance.buyNow(
  ///   variantId: 'd6986672-31fb-4171-8119-ae4735e22dfa',
  ///   quantity: 1,
  ///   addressId: 'd32d351d-58dd-4068-ac8b-d0f58ab5d6bb',
  ///   paymentMethod: 'PREPAID',
  ///   coinsToApply: 50,
  /// );
  /// ```
  Future<ApiRes<CheckoutSessionModel>> buyNow({
    required String variantId,
    required int quantity,
    required String addressId,
    required String paymentMethod,
    int? coinsToApply,
  }) async {
    try {
      final requestBody = {
        'variantId': variantId,
        'quantity': quantity,
        'addressId': addressId,
        'paymentMethod': paymentMethod,
        if (coinsToApply != null && coinsToApply > 0)
          'coinsToApply': coinsToApply,
      };

      final response = await Api.client.post<CheckoutSessionModel>(
        endPoint: ApiConst.ordersBuyNow,
        requestBody: requestBody,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Initiate Razorpay payment
  ///
  /// Creates a Razorpay order for the checkout session
  ///
  /// Parameters:
  /// - [sessionId]: Checkout session ID from checkout/buy-now response
  ///
  /// Example:
  /// ```dart
  /// final response = await OrderApiService.instance.initiatePayment(
  ///   sessionId: '79aea4fd-6696-42b1-91c2-e307992ffd1b',
  /// );
  /// if (response.status == ApiStatus.success) {
  ///   final razorpayOrder = response.data;
  ///   // Use razorpayOrder.razorpayOrderId and razorpayOrder.razorpayKeyId
  ///   // to initialize Razorpay payment
  /// }
  /// ```
  Future<ApiRes<RazorpayOrderModel>> initiatePayment({
    required String sessionId,
  }) async {
    try {
      final requestBody = {'sessionId': sessionId};

      final response = await Api.client.post<RazorpayOrderModel>(
        endPoint: ApiConst.ordersInitiatePayment,
        requestBody: requestBody,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Verify payment after Razorpay payment completion
  ///
  /// Call this after the user completes payment with Razorpay. This sends the
  /// Razorpay payment id and signature to the backend which should verify the
  /// signature with Razorpay and confirm the order.
  ///
  /// Parameters:
  /// - [orderId]: Order ID from initiate payment response
  /// - [razorpayPaymentId]: `razorpay_payment_id` returned by Razorpay
  /// - [razorpaySignature]: `razorpay_signature` returned by Razorpay
  ///
  /// Example:
  /// ```dart
  /// final response = await OrderApiService.instance.verifyPayment(
  ///   orderId: 'order-uuid',
  ///   razorpayPaymentId: 'pay_XXXX',
  ///   razorpaySignature: 'signature',
  /// );
  /// if (response.status == ApiStatus.success) {
  ///   // Payment verified successfully
  /// }
  /// ```
  Future<ApiRes<dynamic>> verifyPayment({
    required String orderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final requestBody = {
        'razorpayPaymentId': razorpayPaymentId,
        'razorpaySignature': razorpaySignature,
      };

      final response = await Api.client.post<dynamic>(
        endPoint: '${ApiConst.orders}/$orderId/verify-payment',
        requestBody: requestBody,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get order details
  ///
  /// Fetch details of a specific order
  ///
  /// Example:
  /// ```dart
  /// final response = await OrderApiService.instance.getOrderById(
  ///   orderId: 'order-uuid',
  /// );
  /// ```
  Future<ApiRes<dynamic>> getOrderById({required String orderId}) async {
    try {
      final response = await Api.client.get<dynamic>(
        endPoint: '${ApiConst.orders}/$orderId',
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get all orders for the logged-in customer
  ///
  /// Example:
  /// ```dart
  /// final response = await OrderApiService.instance.getOrders();
  /// ```
  Future<ApiRes<dynamic>> getOrders({int page = 1, int pageSize = 10}) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'pageSize': pageSize.toString(),
      };

      final response = await Api.client.get<dynamic>(
        endPoint: ApiConst.orders,
        queryParams: queryParams,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Cancel an order
  ///
  /// Example:
  /// ```dart
  /// final response = await OrderApiService.instance.cancelOrder(
  ///   orderId: 'order-uuid',
  ///   reason: 'Changed my mind',
  /// );
  /// ```
  Future<ApiRes<dynamic>> cancelOrder({
    required String orderId,
    String? reason,
  }) async {
    try {
      final requestBody = {
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      };

      final response = await Api.client.post<dynamic>(
        endPoint: '${ApiConst.orders}/$orderId/cancel',
        requestBody: requestBody,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}

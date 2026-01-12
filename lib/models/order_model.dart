class OrderItemModel {
  final String productId;
  final String variantId;
  final String vendorId;
  final String productName;
  final String variantSku;
  final int quantity;
  final String price;
  final String mrp;
  final int cashbackPercent;
  final String? productImage;
  final int earnCoins;

  OrderItemModel({
    required this.productId,
    required this.variantId,
    required this.vendorId,
    required this.productName,
    required this.variantSku,
    required this.quantity,
    required this.price,
    required this.mrp,
    required this.cashbackPercent,
    this.productImage,
    required this.earnCoins,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: json['productId'] as String? ?? '',
      variantId: json['variantId'] as String? ?? '',
      vendorId: json['vendorId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      variantSku: json['variantSku'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 1,
      price: json['price'] as String? ?? '0',
      mrp: json['mrp'] as String? ?? '0',
      cashbackPercent: json['cashbackPercent'] as int? ?? 0,
      productImage: json['productImage'] as String?,
      earnCoins: json['earnCoins'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'variantId': variantId,
      'vendorId': vendorId,
      'productName': productName,
      'variantSku': variantSku,
      'quantity': quantity,
      'price': price,
      'mrp': mrp,
      'cashbackPercent': cashbackPercent,
      'productImage': productImage,
      'earnCoins': earnCoins,
    };
  }
}

enum OrderType { regularCart, buyNow }

enum PaymentMethod { prepaid, cod }

class CheckoutSessionModel {
  final String customerId;
  final String type; // REGULAR_CART or BUY_NOW
  final String? sourceCartId;
  final List<OrderItemModel> items;
  final String addressId;
  final String couponDiscount;
  final int coinsToApply;
  final double subtotal;
  final String shippingCharges;
  final String gstAmount;
  final double totalAmount;
  final double amountToPay;
  final String paymentMethod;
  final DateTime expiresAt;
  final bool isExpired;
  final bool isConverted;
  final String? couponCode;
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;

  CheckoutSessionModel({
    required this.customerId,
    required this.type,
    this.sourceCartId,
    required this.items,
    required this.addressId,
    required this.couponDiscount,
    required this.coinsToApply,
    required this.subtotal,
    required this.shippingCharges,
    required this.gstAmount,
    required this.totalAmount,
    required this.amountToPay,
    required this.paymentMethod,
    required this.expiresAt,
    required this.isExpired,
    required this.isConverted,
    this.couponCode,
    required this.id,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CheckoutSessionModel.fromJson(Map<String, dynamic> json) {
    return CheckoutSessionModel(
      customerId: json['customerId'] as String? ?? '',
      type: json['type'] as String? ?? 'REGULAR_CART',
      sourceCartId: json['sourceCartId'] as String?,
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (item) => OrderItemModel.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      addressId: json['addressId'] as String? ?? '',
      couponDiscount: json['couponDiscount'] as String? ?? '0.00',
      coinsToApply: json['coinsToApply'] as int? ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      shippingCharges: json['shippingCharges'] as String? ?? '0.00',
      gstAmount: json['gstAmount'] as String? ?? '0.00',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      amountToPay: (json['amountToPay'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: json['paymentMethod'] as String? ?? 'PREPAID',
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'])
          : DateTime.now().add(Duration(hours: 6)),
      isExpired: json['isExpired'] as bool? ?? false,
      isConverted: json['isConverted'] as bool? ?? false,
      couponCode: json['couponCode'] as String?,
      id: json['id'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'type': type,
      'sourceCartId': sourceCartId,
      'items': items.map((item) => item.toJson()).toList(),
      'addressId': addressId,
      'couponDiscount': couponDiscount,
      'coinsToApply': coinsToApply,
      'subtotal': subtotal,
      'shippingCharges': shippingCharges,
      'gstAmount': gstAmount,
      'totalAmount': totalAmount,
      'amountToPay': amountToPay,
      'paymentMethod': paymentMethod,
      'expiresAt': expiresAt.toIso8601String(),
      'isExpired': isExpired,
      'isConverted': isConverted,
      'couponCode': couponCode,
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  double get shippingChargesValue => double.tryParse(shippingCharges) ?? 0.0;
  double get gstAmountValue => double.tryParse(gstAmount) ?? 0.0;
  double get couponDiscountValue => double.tryParse(couponDiscount) ?? 0.0;
}

class RazorpayOrderModel {
  final String orderId;
  final String razorpayOrderId;
  final double amount;
  final String currency;
  final String razorpayKeyId;

  RazorpayOrderModel({
    required this.orderId,
    required this.razorpayOrderId,
    required this.amount,
    required this.currency,
    required this.razorpayKeyId,
  });

  factory RazorpayOrderModel.fromJson(Map<String, dynamic> json) {
    // Handle amount as either string or number
    double amountValue = 0.0;
    final amountData = json['amount'];
    if (amountData is num) {
      amountValue = amountData.toDouble();
    } else if (amountData is String) {
      amountValue = double.tryParse(amountData) ?? 0.0;
    }

    return RazorpayOrderModel(
      orderId: json['orderId'] as String? ?? '',
      razorpayOrderId: json['razorpayOrderId'] as String? ?? '',
      amount: amountValue,
      currency: json['currency'] as String? ?? 'INR',
      razorpayKeyId: json['razorpayKeyId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'razorpayOrderId': razorpayOrderId,
      'amount': amount,
      'currency': currency,
      'razorpayKeyId': razorpayKeyId,
    };
  }
}

import 'package:aavak_egs/api/api.dart';
import 'package:aavak_egs/api/api_const.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/api/api_res.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/data/mock_products.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/models/cart_item.dart';
import 'package:aavak_egs/modules/product/product_detail_arguments.dart';
import 'package:aavak_egs/services/cart_service.dart';
import 'package:aavak_egs/services/api/cart_api_service.dart';
import 'package:aavak_egs/services/api/order_api_service.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/utils/loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductDetailController extends GetxController {
  late Product product;

  // Image carousel
  final RxList<String> images = <String>[].obs;
  late PageController pageController;
  final RxInt currentImageIndex = 0.obs;

  // UI state
  final RxInt selectedColorIndex = 0.obs;
  final RxInt selectedSizeIndex = 0.obs;
  final Rxn<ProductVariant> selectedVariant = Rxn<ProductVariant>();
  final RxInt quantity = 1.obs;
  final RxBool isExpanded = true.obs;
  final RxBool isSellerDetailsExpanded = true.obs;

  // Product options
  final List<String> colors = ['White', 'Beige', 'Pink', 'Blue'];
  final List<Map<String, dynamic>> sizes = [
    {'label': '1 Pack (25 wipes)', 'price': 89.00, 'mrp': 157.00},
    {'label': '2 Pack (50 wipes)', 'price': 156.00, 'mrp': 314.00},
  ];

  // Offers
  final List<Map<String, String>> offers = [
    {
      'title': 'Available Offers & Coupons',
      'description': 'Buy for ₹999 + cashback',
      'badge': 'Apply',
    },
    {
      'title': 'Available Offers & Coupons',
      'description': 'MX Credit Cards',
      'badge': 'Apply',
    },
    {
      'title': 'Get 3 for ₹99 + rewards',
      'description': 'MX Credit Cards',
      'badge': 'Apply',
    },
  ];

  // Sample reviews
  final RxDouble rating = 4.0.obs;
  final RxInt totalReviews = 2154.obs;
  // Cart state
  final RxBool inCart = false.obs;

  // API state for product details
  final Rx<ApiRes<Product>> productRes = Rx(ApiRes.loading());

  /// Get current price based on selected variant or product base price
  double get currentPrice {
    return selectedVariant.value?.sellingPrice ?? product.price;
  }

  /// Get current MRP based on selected variant or product base MRP
  double get currentMrp {
    return selectedVariant.value?.mrp ?? product.mrp;
  }

  /// Get discount percentage
  String get discountPercent {
    final mrp = currentMrp;
    final price = currentPrice;
    if (mrp > 0 && price > 0) {
      final discount = ((mrp - price) / mrp * 100).round();
      return '$discount%';
    }
    return '0%';
  }

  /// Get earn coins based on selected variant or product
  int get currentEarnCoins {
    return selectedVariant.value?.earnCoins ?? product.earnCoins;
  }

  @override
  void onInit() {
    super.onInit();
    // Initialize with first mock product to prevent late initialization error
    product = mockProducts.first;

    // Initialize page controller and listener
    pageController = PageController(viewportFraction: 0.88);
    pageController.addListener(() {
      final page = pageController.hasClients ? pageController.page ?? 0.0 : 0.0;
      currentImageIndex.value = page.round();
    });

    // Get typed arguments
    final args = Get.arguments;
    ProductDetailArguments? detailArgs;

    // Support both new typed arguments and legacy Map arguments
    if (args is ProductDetailArguments) {
      detailArgs = args;
    } else if (args is Map<String, dynamic>) {
      // Legacy support
      if (args['product'] is Product) {
        detailArgs = ProductDetailArguments.fromProduct(
          args['product'] as Product,
        );
      } else if (args['productId'] is String) {
        detailArgs = ProductDetailArguments.fromId(args['productId'] as String);
      }
    }

    // Handle arguments
    if (detailArgs != null) {
      if (detailArgs.productId != null) {
        // Fetch product by ID
        _fetchProductDetails(detailArgs.productId!);
      } else if (detailArgs.product != null) {
        // Use provided product but also fetch latest details
        product = detailArgs.product!;
        _fetchProductDetails(detailArgs.product!.id);
      } else {
        _initializeProduct();
      }
    } else {
      _initializeProduct();
    }
  }

  void _initializeProduct() {
    // Initialize images for carousel; use product's mediaUrls if available
    if (product.mediaUrls.isNotEmpty) {
      images.assignAll(product.mediaUrls);
    } else {
      // Fallback to thumbnail if mediaUrls is empty
      images.assignAll([product.thumbnailUrl]);
    }

    // Set default variant if available and initialize indices
    if (product.variants.isNotEmpty) {
      // First, check if any variant is already in the cart
      ProductVariant? variantInCart;
      for (final variant in product.variants) {
        final cartItem = CartService.instance.findCartItemByVariantId(
          variant.id,
        );
        if (cartItem != null) {
          variantInCart = variant;
          break;
        }
      }

      // Select the variant in cart, or default to first variant
      selectedVariant.value = variantInCart ?? product.variants.first;

      // Initialize size and color indices to match the selected variant
      final variant = selectedVariant.value!;
      final variantSize = variant.attributes['size']?.toString();
      final variantColor = variant.attributes['color']?.toString();

      if (variantSize != null) {
        final sizeIndex = availableSizes.indexOf(variantSize);
        if (sizeIndex >= 0) {
          selectedSizeIndex.value = sizeIndex;
        }
      }

      if (variantColor != null) {
        final colorIndex = availableColors.indexOf(variantColor);
        if (colorIndex >= 0) {
          selectedColorIndex.value = colorIndex;
        }
      }
    }

    // Check if this product (or any of its variants) is already in the cart
    inCart.value = false;
    quantity.value = 1;

    if (product.variants.isNotEmpty) {
      // Product has variants - check if selected variant is in cart by variantId
      final cartItem = CartService.instance.findCartItemByVariantId(
        selectedVariant.value?.id ?? '',
      );
      if (cartItem != null) {
        inCart.value = true;
        quantity.value = cartItem.quantity.value;
      }
    } else {
      // No variants - check by product ID
      final cartItem = CartService.instance.findCartItemByVariantId(product.id);
      if (cartItem != null) {
        inCart.value = true;
        quantity.value = cartItem.quantity.value;
      }
    }
  }

  Future<void> _fetchProductDetails(String productId) async {
    productRes.value = ApiRes.loading();

    try {
      final response = await Api.client.get<Product>(
        endPoint: '${ApiConst.productDetails}/$productId',
        // endPoint: '${ApiConst.productDetails}/206452a1-60ec-4259-8029-58cd88b359cd',
        cacheRes: true,
        getCacheData: (value) {
          // Ensure product is updated before signaling success to UI
          if (value.status == ApiStatus.success) {
            product = value.data;
            _initializeProduct();
          }
          productRes.value = value;
        },
      );

      // Update product first so UI rebuild sees latest data
      if (response.status == ApiStatus.success) {
        product = response.data;
        _initializeProduct();
      } else {
        // Fallback to mock data on error
        product = _findProductById(productId) ?? mockProducts.first;
        _initializeProduct();
      }

      // Now publish the response to trigger UI rebuild
      productRes.value = response;
    } catch (e) {
      // Fallback to mock data on exception
      product = _findProductById(productId) ?? mockProducts.first;
      _initializeProduct();

      productRes.value = ApiRes.copy(
        status: ApiStatus.error,
        message: 'Failed to load product details: $e',
        error: ApiError.unknown(title: 'Error', message: e.toString()),
      );
    }
  }

  /// Retry loading product details
  void retryLoadProduct() {
    final args = Get.arguments;
    ProductDetailArguments? detailArgs;

    if (args is ProductDetailArguments) {
      detailArgs = args;
    } else if (args is Map<String, dynamic>) {
      if (args['product'] is Product) {
        detailArgs = ProductDetailArguments.fromProduct(
          args['product'] as Product,
        );
      } else if (args['productId'] is String) {
        detailArgs = ProductDetailArguments.fromId(args['productId'] as String);
      }
    }

    if (detailArgs?.productId != null) {
      _fetchProductDetails(detailArgs!.productId!);
    } else if (detailArgs?.product != null) {
      _fetchProductDetails(detailArgs!.product!.id);
    }
  }

  Product? _findProductById(String id) {
    try {
      return mockProducts.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  void selectColor(int index) {
    selectedColorIndex.value = index;
    _updateSelectedVariant();
  }

  void selectSize(int index) {
    selectedSizeIndex.value = index;
    _updateSelectedVariant();
  }

  /// Get unique sizes from product variants
  List<String> get availableSizes {
    if (product.variants.isEmpty) return [];
    final sizes = product.variants
        .map((v) => v.attributes['size']?.toString() ?? '')
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
    return sizes;
  }

  /// Get unique colors from product variants
  List<String> get availableColors {
    if (product.variants.isEmpty) return [];
    final colors = product.variants
        .map((v) => v.attributes['color']?.toString() ?? '')
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    return colors;
  }

  /// Get currently selected size
  String? get selectedSize {
    if (availableSizes.isEmpty) return null;
    if (selectedSizeIndex.value >= availableSizes.length) return null;
    return availableSizes[selectedSizeIndex.value];
  }

  /// Get currently selected color
  String? get selectedColor {
    if (availableColors.isEmpty) return null;
    if (selectedColorIndex.value >= availableColors.length) return null;
    return availableColors[selectedColorIndex.value];
  }

  /// Find variant matching current size/color selection
  ProductVariant? _findMatchingVariant() {
    if (product.variants.isEmpty) return null;

    final size = selectedSize;
    final color = selectedColor;

    return product.variants.firstWhereOrNull((variant) {
      final variantSize = variant.attributes['size']?.toString();
      final variantColor = variant.attributes['color']?.toString();

      final sizeMatch = size == null || variantSize == size;
      final colorMatch = color == null || variantColor == color;

      return sizeMatch && colorMatch;
    });
  }

  /// Update selected variant when size/color changes
  void _updateSelectedVariant() {
    selectedVariant.value = _findMatchingVariant();

    // Check if the newly selected variant is in cart
    inCart.value = false;
    quantity.value = 1;

    if (selectedVariant.value != null) {
      final cartItem = CartService.instance.findCartItemByVariantId(
        selectedVariant.value!.id,
      );
      if (cartItem != null) {
        inCart.value = true;
        quantity.value = cartItem.quantity.value;
      }
    }
  }

  void incrementQuantity() {
    if (inCart.value) {
      // Check stock availability before incrementing
      final variant = selectedVariant.value;
      final variantId = variant?.id ?? product.id;

      // Get current cart quantity
      final cartItem = CartService.instance.findCartItemByVariantId(variantId);
      final currentQty = cartItem?.quantity.value ?? 0;

      // Check if we can add more (if variant exists, check its stock)
      if (variant != null && currentQty >= variant.quantity) {
        SnackBarUtils.showSimple(
          title: 'Stock Limit',
          message: 'Only ${variant.quantity} items available in stock',
          color: Colors.orange,
        );
        return;
      }

      CartService.instance.adjustQuantity(
        variantId,
        1,
        productSnapshot: product,
      );
      // sync local quantity with cart
      final item = CartService.instance.findCartItemByVariantId(variantId);
      if (item != null) quantity.value = item.quantity.value;
    } else {
      quantity.value++;
    }
  }

  void decrementQuantity() {
    if (inCart.value) {
      // Use selected variant ID if available, otherwise product ID
      final variantId = selectedVariant.value?.id ?? product.id;
      CartService.instance.adjustQuantity(variantId, -1);
      final item = CartService.instance.findCartItemByVariantId(variantId);
      if (item == null) {
        // Item removed from cart
        inCart.value = false;
      } else {
        quantity.value = item.quantity.value;
      }
    } else {
      if (quantity.value > 1) {
        quantity.value--;
      } else {
        inCart.value = false;
      }
    }
  }

  void toggleDescription() {
    isExpanded.value = !isExpanded.value;
  }

  void toggleSellerDetails() {
    isSellerDetailsExpanded.value = !isSellerDetailsExpanded.value;
  }

  void createAffiliate() {
    SnackBarUtils.showSimple(
      title: 'Create Affiliate',
      message: 'Affiliate link creation coming soon!',
    );
  }

  Future<void> addToCart() async {
    // Validate variant selection if product has variants
    if (product.hasVariants && selectedVariant.value == null) {
      SnackBarUtils.showSimple(
        title: 'Selection Required',
        message: 'Please select size and color',
      );
      return;
    }

    // Check if selected variant has stock
    final variant = selectedVariant.value;
    if (variant != null && variant.quantity <= 0) {
      SnackBarUtils.showSimple(
        title: 'Out of Stock',
        message: '${variant.displayName} is currently out of stock',
        color: Colors.orange,
      );
      return;
    }

    LoadingDialog.show(message: 'Adding to cart...');

    try {
      // Use variant ID if variant is selected, otherwise use product ID
      final variantId = selectedVariant.value?.id ?? product.id;

      // Check if item already exists in cart
      final existingCartItem = CartService.instance.findCartItemByVariantId(
        variantId,
      );
      final quantityToAdd = existingCartItem != null
          ? existingCartItem.quantity.value + quantity.value
          : quantity.value;

      // Debug logging
      print('🛒 Add to Cart Debug:');
      print('  Product ID: ${product.id}');
      print('  Product has variants: ${product.hasVariants}');
      print('  Selected variant: ${selectedVariant.value?.id}');
      print('  Variant ID being sent: $variantId');
      print('  Existing in cart: ${existingCartItem != null}');
      print(
        '  Current cart quantity: ${existingCartItem?.quantity.value ?? 0}',
      );
      print('  Quantity to add: $quantityToAdd');
      if (selectedVariant.value != null) {
        print('  Variant details: ${selectedVariant.value!.displayName}');
        print('  Variant SKU: ${selectedVariant.value!.aavakSku}');
      }

      final response = await CartApiService.instance.addToCart(
        variantId: variantId,
        quantity: quantityToAdd,
      );

      LoadingDialog.hide();

      if (response.status == ApiStatus.success) {
        // Update local cart on successful API call
        if (existingCartItem != null) {
          // Item exists, update quantity
          existingCartItem.quantity.value = quantityToAdd;
        } else {
          // New item, add to cart
          CartService.instance.addProduct(
            product,
            quantity: quantity.value,
            variantIdOverride: variantId,
          );
        }
        inCart.value = true;

        // sync local quantity with cart - use variant ID if available
        final cartItem = CartService.instance.findCartItemByVariantId(
          variantId,
        );
        if (cartItem != null) quantity.value = cartItem.quantity.value;

        SnackBarUtils.showSimple(
          title: 'Added to Cart',
          message: existingCartItem != null
              ? 'Quantity updated in cart'
              : '${product.name} added to cart',
        );
      } else {
        SnackBarUtils.showSimple(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to add to cart',
        );
      }
    } catch (e) {
      LoadingDialog.hide();

      SnackBarUtils.showSimple(
        title: 'Error',
        message:
            'Failed to add to cart. Please check your connection and try again.',
      );
    }
  }

  Future<void> buyNow() async {
    // Validate variant selection if product has variants
    if (product.hasVariants && selectedVariant.value == null) {
      SnackBarUtils.showSimple(
        title: 'Selection Required',
        message: 'Please select size and color',
      );
      return;
    }

    // Check if selected variant has stock
    final variant = selectedVariant.value;
    if (variant != null && variant.quantity <= 0) {
      SnackBarUtils.showSimple(
        title: 'Out of Stock',
        message: '${variant.displayName} is currently out of stock',
        color: Colors.orange,
      );
      return;
    }

    // Get selected address from HomeController
    final homeController = Get.find<HomeController>();
    final selectedAddress = homeController.selectedAddress;

    if (selectedAddress == null) {
      SnackBarUtils.showSimple(
        title: 'No Address Selected',
        message:
            'Please select a delivery address before proceeding to checkout',
        color: Colors.orange,
      );
      // Open location bottom sheet to select address
      homeController.openLocationBottomSheet();
      return;
    }

    LoadingDialog.show(message: 'Processing buy now...');

    try {
      // Use variant ID if variant is selected, otherwise use product ID
      final variantId = selectedVariant.value?.id ?? product.id;

      // Call buy-now API
      final response = await OrderApiService.instance.buyNow(
        variantId: variantId,
        quantity: quantity.value,
        addressId: selectedAddress.id,
        paymentMethod:
            'PREPAID', // Default to PREPAID, user can change in payment screen
      );

      LoadingDialog.hide();

      if (response.status == ApiStatus.success) {
        final checkoutSession = response.data;

        // Convert checkout session items to cart items for display
        final buyNowCartItems = checkoutSession.items.map((orderItem) {
          final priceValue = double.tryParse(orderItem.price) ?? 0.0;
          return CartItemModel(
            id: '', // Not needed for buy-now display
            variantId: orderItem.variantId,
            quantity: orderItem.quantity,
            price: orderItem.price,
            subtotal: priceValue * orderItem.quantity,
            productName: orderItem.productName,
            productImage: orderItem.productImage,
            earnCoins: orderItem.earnCoins,
            inStock: true,
          );
        }).toList();

        // Navigate to cart screen with buy-now checkout session
        Get.toNamed(
          RouterUtils.cart,
          arguments: {
            'buyNow': true,
            'checkoutSession': checkoutSession,
            'cartItems': buyNowCartItems,
          },
        );
      } else {
        SnackBarUtils.showSimple(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to proceed with buy now',
        );
      }
    } catch (e) {
      LoadingDialog.hide();

      SnackBarUtils.showSimple(
        title: 'Error',
        message:
            'Failed to proceed with buy now. Please check your connection and try again.',
      );
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_cart/flutter_cart.dart' as cart_package;
import 'package:flutter_cart/model/cart_model.dart';
import 'package:myapp/features/shop/model/product_detail.dart';
import 'package:myapp/shared/model/product.dart';

import 'package:myapp/core/utils/logger_service.dart';

class CartService extends ChangeNotifier {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final cart_package.FlutterCart _flutterCart = cart_package.FlutterCart();
  List<Product> _productList = [];

  final logger = LoggerService.instance;

  final Map<String, String> _productImages = {
    'prod_001': 'assets/images/Home1.png',
    'prod_002': 'assets/images/Home2.png',
    'prod_003': 'assets/images/Home3.png',
  };

  // Initialize product data
  void initializeProductData(List<Product> products) {
    _productList = products;
  }

  // Getters
  List<CartModel> getCartItems() => _flutterCart.cartItemsList;
  int getCartCount() => _flutterCart.cartLength;
  double getTotalAmount() => _flutterCart.total;

  int getItemQuantity(String productId) {
    final item = _flutterCart.cartItemsList.firstWhere(
      (item) => item.productId == productId,
      orElse: () => CartModel(
        productId: '',
        productName: '',
        productImages: [],
        variants: [],
        productMeta: {},
        productDetails: '',
      ),
    );
    return item.quantity;
  }

  // Get product image by ID
  String getProductImage(String productId) {
    return _productImages.containsKey(productId)
        ? _productImages[productId]!
        : 'assets/images/default_group_avatar.png';
  }

  // Find product by ID
  Product getProductFromId(String productId) {
    return _productList.firstWhere(
      (p) => p.productId == productId,
      orElse: () => Product(
        productId: '',
        productName: 'Unknown Product',
        description: '',
        shopId: '',
      ),
    );
  }

  // Add product detail to cart with discount calculation
  void addToCart(
    String shopId,
    String shopName,
    ProductDetail product, {
    Map<String, dynamic> options = const {},
  }) {
    // Check if can add from this shop
    if (!canAddFromShop(shopId)) {
      getCurrentShopId();
      throw Exception(
        'Giỏ hàng đã có sản phẩm từ shop khác ($shopName). Vui lòng thanh toán trước khi thêm sản phẩm từ shop mới.',
      );
    }

    // Calculate discounted price
    double getDiscountedPrice(ProductDetail detail) {
      if (detail.discount == null || detail.discount == 0) {
        return detail.price;
      }
      return detail.price * (1 - detail.discount! / 100);
    }

    final discountedPrice = getDiscountedPrice(product);
    final meta = <String, dynamic>{
      'items': product.toJson(),
      'services': options,
      'shopId': shopId,
      'shopName': shopName,
      'originalPrice': product.price,
      'discountedPrice': discountedPrice,
      'discount': product.discount,
      'savings': product.price - discountedPrice,
    };

    try {
      _flutterCart.addToCart(
        cartModel: CartModel(
          productId: product.id, // Use correct ID field
          productName: product.name,
          productImages: [getProductImage(product.id)],
          variants: [
            ProductVariant(price: discountedPrice),
          ], // Use discounted price
          productMeta: meta,
          productDetails: product.name,
        ),
      );
      notifyListeners();
    } catch (e) {
      logger.d('Error adding to cart: $e');
      rethrow;
    }
  }

  // Remove item from cart
  void removeItemFromCart(CartModel item) {
    try {
      _flutterCart.removeItem(item.productId, item.variants);
      notifyListeners();
    } catch (e) {
      logger.d('Error removing from cart: $e');
      rethrow;
    }
  }

  // Update quantity of item in cart
  void updateQuantity(CartModel item, int newQuantity) {
    try {
      if (newQuantity <= 0) {
        removeItemFromCart(item);
        return;
      }

      _flutterCart.updateQuantity(item.productId, item.variants, newQuantity);
      notifyListeners();
    } catch (e) {
      logger.d('Error updating quantity: $e');
      rethrow;
    }
  }

  // Clear entire cart
  void clearCart() {
    try {
      _flutterCart.clearCart();
      notifyListeners();
    } catch (e) {
      logger.d('Error clearing cart: $e');
      rethrow;
    }
  }

  // Check if product is in cart
  bool isProductInCart(String productId) {
    return _flutterCart.cartItemsList.any(
      (item) => item.productId == productId,
    );
  }

  // Get current shop ID from cart items
  String? getCurrentShopId() {
    if (_flutterCart.cartItemsList.isEmpty) return null;
    return _flutterCart.cartItemsList.first.productMeta?['shopId'] as String?;
  }

  // Check if can add product from this shop
  bool canAddFromShop(String shopId) {
    final currentShopId = getCurrentShopId();
    return currentShopId == null || currentShopId == shopId;
  }

  // Get quantity of specific product in cart
  int getProductQuantityInCart(String productId) {
    final cartItem = _flutterCart.cartItemsList
        .where((item) => item.productId == productId)
        .firstOrNull;

    return cartItem?.quantity ?? 0;
  }

  // Add multiple products to cart
  void addMultipleToCart(
    String shopId,
    String shopName,
    List<ProductDetail> products,
  ) {
    try {
      for (var product in products) {
        addToCart(shopId, shopName, product);
      }
    } catch (e) {
      logger.d('Error adding multiple products to cart: $e');
      rethrow;
    }
  }

  // Get cart summary
  Map<String, dynamic> getCartSummary() {
    return {
      'totalItems': getCartCount(),
      'totalAmount': getTotalAmount(),
      'products': getCartItems()
          .map(
            (item) => {
              'productId': item.productId,
              'productName': item.productName,
              'quantity': item.quantity,
              'price': item.variants.first.price,
            },
          )
          .toList(),
    };
  }

  // Update product images
  void updateProductImages(Map<String, String> images) {
    _productImages.addAll(images);
    notifyListeners();
  }
}

// lib/features/shop/screen/product_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:myapp/core/currency_format.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:myapp/route/navigate_helper.dart';
import 'package:myapp/features/cart/screen/cart_widget.dart';
import 'package:myapp/features/shop/logic/shop_logic.dart';

import '../service/product_detail_service.dart';
import '../model/product_detail.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  final String productName;
  final String shopId;
  final String shopName;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    required this.productName,
    required this.shopId,
    required this.shopName,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ProductDetailService _productDetailService = ProductDetailService();
  final CartService _cartService = CartService();
  final logger = LoggerService.instance;

  List<ProductDetail> _productDetails = [];
  bool _isLoading = false;
  String? _error;
  ProductDetail? _selectedDetail;
  int _quantity = 1;

  // Calculate discounted price
  double _getDiscountedPrice(ProductDetail detail) {
    if (detail.discount == null || detail.discount == 0) {
      return detail.price;
    }
    return detail.price * (1 - detail.discount! / 100);
  }

  @override
  void initState() {
    super.initState();
    _loadProductDetails();
  }

  Future<void> _loadProductDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await _productDetailService.initialize();
      final response = await _productDetailService.getProductDetails(
        widget.productId,
      );

      if (response != null && response.success) {
        setState(() {
          _productDetails = response.data.items;
          // Auto select default variant
          _selectedDetail = _productDetails.firstWhere(
            (detail) => detail.isDefault,
            orElse: () => _productDetails.isNotEmpty
                ? _productDetails.first
                : _productDetails.first,
          );
        });
      } else {
        setState(() {
          _error = response?.message ?? 'Không thể tải chi tiết sản phẩm';
        });
      }
    } catch (e) {
      logger.d('[ProductDetailScreen] Load details error: $e');
      setState(() {
        _error = 'Có lỗi xảy ra: $e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addToCart() {
    if (_selectedDetail == null) return;

    try {
      final discountedPrice = _getDiscountedPrice(_selectedDetail!);
      final totalAmount = discountedPrice * _quantity;
      final originalTotal = _selectedDetail!.price * _quantity;
      final savings = originalTotal - totalAmount;

      _cartService.addToCart(widget.shopId, widget.shopName, _selectedDetail!);

      String message =
          'Đã thêm $_quantity x ${_selectedDetail!.name} vào giỏ hàng\n'
          'Tổng: ${Currency.formatVND(totalAmount)}';

      if (savings > 0) {
        message += '\nTiết kiệm: ${Currency.formatVND(savings)}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green[600],
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Xem giỏ hàng',
            textColor: Colors.white,
            onPressed: () {
              CartWidget(
                _cartService,
              ).modalShowWithFloatingButtons(context, _cartService);
            },
          ),
        ),
      );
    } catch (e) {
      logger.d('[ProductDetailScreen] Add to cart error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể thêm sản phẩm vào giỏ hàng: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildVariantCard(ProductDetail detail) {
    final isSelected = _selectedDetail?.id == detail.id;

    return Card(
      elevation: isSelected ? 4 : 1,
      color: isSelected ? Colors.blue.shade50 : null,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedDetail = detail;
            _quantity = 1; // Reset quantity when changing variant
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      detail.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (detail.isDefault)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Mặc định',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              // Price section with discount
              if (detail.discount != null && detail.discount! > 0) ...[
                // Original price with strikethrough
                Text(
                  Currency.formatVND(detail.price),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const SizedBox(height: 4),
                // Discounted price
                Text(
                  Currency.formatVND(_getDiscountedPrice(detail)),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.blue : Colors.red,
                  ),
                ),
              ] else
                // Regular price (no discount)
                Text(
                  Currency.formatVND(detail.price),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.blue : Colors.green,
                  ),
                ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    detail.status ? Icons.check_circle : Icons.cancel,
                    color: detail.status ? Colors.green : Colors.red,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    detail.status ? 'Có sẵn' : 'Hết hàng',
                    style: TextStyle(
                      color: detail.status ? Colors.green : Colors.red,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Tồn kho: ${detail.quantityInStock}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              if (detail.discount != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Giảm giá: ${detail.discount}%',
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuantitySelector() {
    if (_selectedDetail == null) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Số lượng',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  onPressed: _quantity > 1
                      ? () => setState(() => _quantity--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _quantity.toString(),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                IconButton(
                  onPressed: _quantity < _selectedDetail!.quantityInStock
                      ? () => setState(() => _quantity++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Show original total if there's a discount
                    if (_selectedDetail!.discount != null &&
                        _selectedDetail!.discount! > 0) ...[
                      Text(
                        'Giá gốc: ${Currency.formatVND(_selectedDetail!.price * _quantity)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      Text(
                        'Tiết kiệm: ${Currency.formatVND((_selectedDetail!.price - _getDiscountedPrice(_selectedDetail!)) * _quantity)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    // Final total (discounted)
                    Text(
                      'Tổng: ${Currency.formatVND(_getDiscountedPrice(_selectedDetail!) * _quantity)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color:
                            _selectedDetail!.discount != null &&
                                _selectedDetail!.discount! > 0
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => NavigateHelper.pop(context),
        ),
        actions: [
          ListenableBuilder(
            listenable: _cartService,
            builder: (context, _) {
              final cartCount = _cartService.getCartCount();
              return IconButton(
                icon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text(cartCount.toString()),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                onPressed: () {
                  CartWidget(
                    _cartService,
                  ).modalShowWithFloatingButtons(context, _cartService);
                },
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadProductDetails,
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                )
              : _productDetails.isEmpty
              ? const Center(
                  child: Text(
                    'Không có thông tin chi tiết sản phẩm',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Chọn biến thể sản phẩm:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Product variants
                            ..._productDetails.map(
                              (detail) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: _buildVariantCard(detail),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Quantity selector
                            _buildQuantitySelector(),
                          ],
                        ),
                      ),
                    ),

                    // Add to Cart Button
                    if (_selectedDetail != null && _selectedDetail!.status)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16.0),
                        child: ElevatedButton(
                          onPressed: _addToCart,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text(
                            'Thêm vào giỏ hàng',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                  ],
                ),
        ],
      ),
    );
  }
}

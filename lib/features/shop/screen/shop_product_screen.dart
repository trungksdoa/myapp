import 'dart:async';
import 'package:flutter/material.dart';
import 'package:myapp/core/colors.dart';
import 'package:myapp/core/utils/device_size.dart';
import 'package:myapp/features/cart/screen/cart_widget.dart';
import 'package:myapp/features/shop/logic/shop_logic.dart';
import 'package:myapp/features/shop/widgets/shop_product_grid_widget.dart';
import 'package:myapp/features/shop/service/product_service.dart';
import 'package:myapp/features/shop/interface/product-interface.dart';
import 'package:myapp/core/utils/logger_service.dart';

class ShopProductScreen extends StatefulWidget {
  final String? searchValue;
  final String title;
  final String? categoryFilter; // Filter theo category ID
  final String? shopId; // Filter theo shop ID
  final String? shopName; // Tên shop

  const ShopProductScreen({
    super.key,
    this.title = 'Sản phẩm thú cưng',
    this.searchValue,
    this.categoryFilter,
    this.shopId,
    this.shopName,
  });

  @override
  State<ShopProductScreen> createState() => _ShopProductScreenState();
}

class _ShopProductScreenState extends State<ShopProductScreen> {
  // Controllers & Services
  final TextEditingController _searchController = TextEditingController();
  final CartService _cartService = CartService();
  final ProductService _productService = ProductService();
  final logger = LoggerService.instance;

  // State variables
  List<Product> _productList = [];
  final Map<String, GlobalKey> _productKeys = {};
  String? _error;

  bool _isInitializing = true;
  bool _isLoadingMore = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  static const int _pageSize = 20;

  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _cartService.addListener(_onCartUpdated);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _cartService.removeListener(_onCartUpdated);
    super.dispose();
  }

  Future<void> _initializeData() async {
    if (!mounted) return;

    setState(() {
      _isInitializing = true;
      _error = null;
    });

    try {
      await _productService.initialize();

      if (widget.searchValue?.isNotEmpty ?? false) {
        _searchController.text = widget.searchValue!;
      }

      await _loadProducts(isRefresh: true);
    } catch (e) {
      logger.d('[ShopProductScreen] Initialize failed: $e');
      if (mounted) {
        setState(() => _error = 'Không thể tải dữ liệu sản phẩm');
      }
    } finally {
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    }
  }

  Future<void> _loadProducts({bool isRefresh = false}) async {
    if (!mounted || (!isRefresh && (_isLoadingMore || !_hasMoreData))) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await _productService.getAllProducts(
        pageIndex: isRefresh ? 1 : _currentPage,
        pageSize: _pageSize,
        searchTerm: _searchController.text.isNotEmpty
            ? _searchController.text
            : null,
        productCategoryId: widget.categoryFilter, // Sử dụng filter từ widget
        status: true,
      );

      if (mounted) {
        setState(() {
          if (isRefresh) {
            _productList = response.items;
            _currentPage = 1;
          } else {
            _productList.addAll(response.items);
          }
          _hasMoreData = response.hasNextPage;
          _currentPage++;

          for (var product in response.items) {
            _productKeys.putIfAbsent(product.id, () => GlobalKey());
          }
        });
      }
    } catch (e) {
      logger.d('[ShopProductScreen] Load products failed: $e');
      if (mounted) {
        setState(() => _error = 'Không thể tải danh sách sản phẩm');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  Future<void> _performSearch(String query) async {
    if (!mounted) return;

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _currentPage = 1;
        _hasMoreData = true;
      });
      _loadProducts(isRefresh: true);
    });
  }

  void _onSearchChanged() {
    if (_searchController.text.isEmpty) {
      _performSearch('');
    }
  }

  void _onCartUpdated() {
    if (mounted) setState(() {});
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tìm kiếm sản phẩm'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Nhập tên sản phẩm...',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.search),
          ),
          autofocus: true,
          onSubmitted: (value) {
            Navigator.pop(context);
            _performSearch(value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _performSearch(_searchController.text);
            },
            child: const Text('Tìm kiếm'),
          ),
        ],
      ),
    );
  }

  void _openCart() {
    CartWidget(
      _cartService,
    ).modalShowWithFloatingButtons(context, _cartService);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final paddingResponsive = DeviceSize.getResponsivePadding(width);

    return Scaffold(
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: () => _loadProducts(isRefresh: true),
        child: Column(
          children: [
            if (_error != null) _buildErrorBanner(),
            Expanded(child: _buildProductContent(paddingResponsive)),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(widget.title, style: const TextStyle(color: Colors.white)),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0.5,
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Colors.white),
          onPressed: _showSearchDialog,
        ),
        IconButton(
          icon: const Icon(Icons.shopping_cart, color: Colors.white),
          onPressed: _openCart,
        ),
      ],
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red[600], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _error!,
              style: TextStyle(color: Colors.red[700], fontSize: 14),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() => _error = null);
              _initializeData();
            },
            child: Text('Thử lại', style: TextStyle(color: Colors.red[600])),
          ),
        ],
      ),
    );
  }

  Widget _buildProductContent(double paddingResponsive) {
    if (_isInitializing && _productList.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Đang tải sản phẩm...'),
          ],
        ),
      );
    }

    if (_productList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Không có sản phẩm nào',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Vui lòng thử lại sau hoặc chọn danh mục khác',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ShopProductGridWidget(
      productList: _productList,
      productKeys: _productKeys,
      searchController: _searchController,
      paddingResponsive: paddingResponsive,
      openCart: _openCart,
      onLoadMore: _hasMoreData ? _loadProducts : null,
      isLoading: _isLoadingMore,
      shopId: widget.shopId,
      shopName: widget.shopName,
    );
  }
}

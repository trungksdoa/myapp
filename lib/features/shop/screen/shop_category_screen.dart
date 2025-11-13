// lib/features/shop/screen/shop_category_screen.dart
import 'package:flutter/material.dart';
import 'package:myapp/core/colors.dart';
import 'package:myapp/features/shop/screen/service_screen.dart';
import 'package:myapp/features/shop/service/product_category_service.dart';
import 'package:myapp/features/shop/service/service_category_service.dart';
import 'package:myapp/features/shop/interface/product_category-interface.dart';
import 'package:myapp/features/shop/interface/service_category.dart';
import 'package:myapp/features/shop/screen/shop_product_screen.dart';

class ShopCategoryScreen extends StatefulWidget {
  final String shopId;
  final String shopName;
  final String categoryType; // 'product' or 'service'

  const ShopCategoryScreen({
    super.key,
    required this.shopId,
    required this.shopName,
    required this.categoryType,
  });

  @override
  State<ShopCategoryScreen> createState() => _ShopCategoryScreenState();
}

class _ShopCategoryScreenState extends State<ShopCategoryScreen> {
  List<dynamic> categories = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      if (widget.categoryType == 'product') {
        final service = ProductCategoryService();
        await service.initialize();
        final response = await service.getAllProductCategories(
          pageSize: 50,
          shopId: widget.shopId,
        );
        setState(() {
          categories = response.items;
          isLoading = false;
        });
      } else {
        final service = ServiceCategoryService();
        await service.initialize();
        final response = await service.getAllServiceCategories(
          pageSize: 50,
          shopId: widget.shopId,
        );
        setState(() {
          categories = response.items;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Không thể tải danh mục: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          '${widget.categoryType == 'product' ? 'Danh mục sản phẩm' : 'Danh mục dịch vụ'} - ${widget.shopName}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: RefreshIndicator(onRefresh: _fetchCategories, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Đang tải danh mục...'),
          ],
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchCategories,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.categoryType == 'product'
                  ? Icons.category_outlined
                  : Icons.miscellaneous_services_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Không có danh mục nào',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return _buildCategoryCard(category);
      },
    );
  }

  Widget _buildCategoryCard(dynamic category) {
    String categoryId, categoryName, categoryImage = '';

    if (widget.categoryType == 'product' && category is ProductCategory) {
      categoryId = category.id;
      categoryName = category.name;
      categoryImage = ''; // No image field available
    } else if (widget.categoryType == 'service' &&
        category is ServiceCategory) {
      categoryId = category.id;
      categoryName = category.name;
      categoryImage = ''; // No image field available
    } else {
      // Fallback for dynamic type
      categoryId = category.id ?? '';
      categoryName = category.name ?? 'Unknown';
      categoryImage = '';
    }

    return GestureDetector(
      onTap: () {
        // Navigate to Items screen based on category type
        if (widget.categoryType == 'product') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ShopProductScreen(
                title: '$categoryName - ${widget.shopName}',
                categoryFilter: categoryId, // Filter sản phẩm theo category
                shopId: widget.shopId, // Filter theo shop
                shopName: widget.shopName, // Truyền tên shop
              ),
            ),
          );
        } else {
          // For services, navigate to service screen with category filter
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ServiceScreen(serviceCategory: category),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Category Image/Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.teal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: categoryImage.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Image.network(
                        categoryImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            widget.categoryType == 'product'
                                ? Icons.shopping_bag_outlined
                                : Icons.medical_services_outlined,
                            size: 30,
                            color: Colors.teal,
                          );
                        },
                      ),
                    )
                  : Icon(
                      widget.categoryType == 'product'
                          ? Icons.shopping_bag_outlined
                          : Icons.medical_services_outlined,
                      size: 30,
                      color: Colors.teal,
                    ),
            ),
            const SizedBox(height: 12),

            // Category Name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                categoryName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

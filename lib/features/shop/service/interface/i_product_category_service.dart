import 'package:myapp/features/shop/service/interface/product_category-interface.dart';

abstract class IProductCategoryService {
  /// Initialize the service
  Future<void> initialize();

  /// Get all product categories with pagination and filtering
  Future<ProductCategoryListResponse> getAllProductCategories({
    int pageIndex = 1,
    int pageSize = 10,
    String sortColumn = 'name',
    String sortDirection = 'asc',
    String? shopId,
    String? searchTerm,
  });

  /// Get a single product category by ID
  Future<ProductCategoryResponse> getProductCategoryById(String categoryId);
}

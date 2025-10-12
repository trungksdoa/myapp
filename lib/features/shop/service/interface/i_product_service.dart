import 'package:myapp/features/shop/service/interface/product-interface.dart';

abstract class IProductService {
  /// Initialize the service
  Future<void> initialize();

  /// Get all products with pagination and filtering
  Future<ProductListResponse> getAllProducts({
    int pageIndex = 1,
    int pageSize = 10,
    String sortColumn = 'createdAt',
    String sortDirection = 'desc',
    String? searchTerm,
    String? productCategoryId,
    bool? status,
  });

  /// Get a single product by ID
  Future<ProductResponse> getProductById(String productId);
}

import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/features/shop/service/interface/i_product_category_service.dart';
import 'package:myapp/features/shop/service/interface/product_category-interface.dart';
import 'package:myapp/core/utils/logger_service.dart';

class ProductCategoryService implements IProductCategoryService {
  static final ProductCategoryService _instance =
      ProductCategoryService._internal();
  factory ProductCategoryService() => _instance;
  ProductCategoryService._internal();

  late final DioClient _dioClient;
  static const String _baseUrl = 'https://product.devnest.io.vn';
  bool _isInitialized = false;

  final logger = LoggerService.instance;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _dioClient = DioClient();
      await _dioClient.initialize(_baseUrl);
      _isInitialized = true;
      logger.d('[ProductCategoryService] Initialized successfully');
    } catch (e) {
      logger.d('[ProductCategoryService] Initialize failed: $e');
      _isInitialized = true;
      rethrow;
    }
  }

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  @override
  Future<ProductCategoryListResponse> getAllProductCategories({
    int pageIndex = 1,
    int pageSize = 10,
    String sortColumn = 'name',
    String sortDirection = 'asc',
    String? shopId,
    String? searchTerm,
  }) async {
    await _ensureInitialized();

    try {
      final queryParameters = <String, dynamic>{
        'pageIndex': pageIndex,
        'pageSize': pageSize,
        'sortColumn': sortColumn,
        'sortDirection': sortDirection,
      };

      if (shopId != null && shopId.isNotEmpty) {
        queryParameters['shopId'] = shopId;
      }

      if (searchTerm != null && searchTerm.isNotEmpty) {
        queryParameters['searchTerm'] = searchTerm;
      }

      final response = await _dioClient.get(
        '/api/ProductCategories',
        queryParameters: queryParameters,
      );

      return ProductCategoryListResponse.fromJson(response.data);
    } catch (e) {
      logger.d(
        '[ProductCategoryService] Get all product categories failed: $e',
      );
      rethrow;
    }
  }

  @override
  Future<ProductCategoryResponse> getProductCategoryById(
    String categoryId,
  ) async {
    await _ensureInitialized();

    try {
      final response = await _dioClient.get(
        '/api/ProductCategories/$categoryId',
      );
      return ProductCategoryResponse.fromJson(response.data);
    } catch (e) {
      logger.d(
        '[ProductCategoryService] Get product category by ID failed: $e',
      );
      rethrow;
    }
  }
}

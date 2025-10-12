import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/features/shop/service/interface/i_product_service.dart';
import 'package:myapp/features/shop/service/interface/product-interface.dart';
import 'package:myapp/core/utils/logger_service.dart';

class ProductService implements IProductService {
  static final ProductService _instance = ProductService._internal();
  factory ProductService() => _instance;
  ProductService._internal();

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
      logger.d('[ProductService] Initialized successfully');
    } catch (e) {
      logger.d('[ProductService] Initialize failed: $e');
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
  Future<ProductListResponse> getAllProducts({
    int pageIndex = 1,
    int pageSize = 10,
    String sortColumn = 'createdAt',
    String sortDirection = 'desc',
    String? searchTerm,
    String? productCategoryId,
    bool? status,
  }) async {
    await _ensureInitialized();

    try {
      final queryParameters = <String, dynamic>{
        'pageIndex': pageIndex,
        'pageSize': pageSize,
        'sortColumn': sortColumn,
        'sortDirection': sortDirection,
      };

      if (searchTerm != null && searchTerm.isNotEmpty) {
        queryParameters['searchTerm'] = searchTerm;
      }

      if (productCategoryId != null && productCategoryId.isNotEmpty) {
        queryParameters['productCategoryId'] = productCategoryId;
      }

      if (status != null) {
        queryParameters['status'] = status;
      }

      final response = await _dioClient.get(
        '/api/Products',
        queryParameters: queryParameters,
      );

      return ProductListResponse.fromJson(response.data);
    } catch (e) {
      logger.d('[ProductService] Get all products failed: $e');
      rethrow;
    }
  }

  @override
  Future<ProductResponse> getProductById(String productId) async {
    await _ensureInitialized();

    try {
      final response = await _dioClient.get('/api/Products/$productId');
      return ProductResponse.fromJson(response.data);
    } catch (e) {
      logger.d('[ProductService] Get product by ID failed: $e');
      rethrow;
    }
  }
}

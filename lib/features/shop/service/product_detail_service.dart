// lib/features/shop/service/product_detail_service.dart

import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../interface/i_product_detail_service.dart';
import '../model/product_detail.dart';

class ProductDetailService implements IProductDetailService {
  static final ProductDetailService _instance =
      ProductDetailService._internal();
  factory ProductDetailService() => _instance;
  ProductDetailService._internal();

  late final DioClient _dioClient;
  static String get _baseUrl =>
      dotenv.env['PRODUCT_BASE_URL'] ?? 'https://product.devnest.io.vn';
  bool _isInitialized = false;

  final AuthService _authService = AuthService();
  final logger = LoggerService.instance;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _authService.initialize();
      _dioClient = DioClient();
      _isInitialized = true;
    } catch (e) {
      logger.d('[ProductDetailService] Initialize failed: $e');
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
  Future<ProductDetailResponse?> getProductDetails(String productId) async {
    await _ensureInitialized();

    try {
      final response = await _dioClient.get(
        '/api/ProductDetails/products/$productId',
        customBaseUrl: _baseUrl,
      );

      return ProductDetailResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      logger.d('[ProductDetailService] Get product details failed: $e');
      return null;
    }
  }
}

// lib/features/shop/service/interface/i_product_detail_service.dart

import '../model/product_detail.dart';

abstract class IProductDetailService {
  Future<void> initialize();
  Future<ProductDetailResponse?> getProductDetails(String productId);
}

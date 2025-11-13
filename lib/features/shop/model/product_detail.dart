// lib/features/shop/model/product_detail.dart

class ProductDetail {
  final String id;
  final String productId;
  final String name;
  final double price;
  final bool status;
  final double? discount;
  final bool isDefault;
  final String? imgUrls;
  final int quantityInStock;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? createdBy;
  final String? updatedBy;

  ProductDetail({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.status,
    this.discount,
    required this.isDefault,
    this.imgUrls,
    required this.quantityInStock,
    required this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
  });

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    return ProductDetail(
      id: json['id'] as String,
      productId: json['productId'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      status: json['status'] as bool,
      discount: json['discount'] != null
          ? (json['discount'] as num).toDouble()
          : null,
      isDefault: json['isDefault'] as bool,
      imgUrls: json['imgUrls'] as String?,
      quantityInStock: json['quantityInStock'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      createdBy: json['createdBy'] as String?,
      updatedBy: json['updatedBy'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'price': price,
      'status': status,
      'discount': discount,
      'isDefault': isDefault,
      'imgUrls': imgUrls,
      'quantityInStock': quantityInStock,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
    };
  }
}

class ProductDetailResponse {
  final bool success;
  final String message;
  final ProductDetailData data;

  ProductDetailResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ProductDetailResponse.fromJson(Map<String, dynamic> json) {
    return ProductDetailResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: ProductDetailData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}

class ProductDetailData {
  final List<ProductDetail> items;
  final int totalItems;
  final int pageNumber;
  final int pageSize;
  final int totalPages;

  ProductDetailData({
    required this.items,
    required this.totalItems,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
  });

  factory ProductDetailData.fromJson(Map<String, dynamic> json) {
    return ProductDetailData(
      items: (json['items'] as List<dynamic>)
          .map((item) => ProductDetail.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalItems: json['totalItems'] as int,
      pageNumber: json['pageNumber'] as int,
      pageSize: json['pageSize'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}

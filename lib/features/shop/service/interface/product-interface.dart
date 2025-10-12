import 'dart:convert';
import 'package:myapp/features/shop/service/interface/product_category-interface.dart';

class Product {
  final String id;
  final String productCategoryId;
  final String productName;
  final String description;
  final bool status;
  final List<String> imgUrls;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? createdBy;
  final String? updatedBy;
  final List<ProductCategory> categories;

  Product({
    required this.id,
    required this.productCategoryId,
    required this.productName,
    required this.description,
    required this.status,
    required this.imgUrls,
    required this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.categories = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    List<String> parseImgUrls(dynamic imgUrls) {
      if (imgUrls == null) return [];
      if (imgUrls is String) {
        try {
          // Try to parse as JSON array string
          final decoded = jsonDecode(imgUrls) as List;
          return decoded.map((e) => e.toString()).toList();
        } catch (e) {
          // If parsing fails, treat as single URL
          return [imgUrls];
        }
      }
      if (imgUrls is List) {
        return imgUrls.map((e) => e.toString()).toList();
      }
      return [];
    }

    return Product(
      id: json['id'] as String,
      productCategoryId: json['productCategoryId'] as String,
      productName: json['productName'] as String,
      description: json['description'] as String,
      status: json['status'] as bool? ?? true,
      imgUrls: parseImgUrls(json['imgUrls']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      createdBy: json['createdBy'] as String?,
      updatedBy: json['updatedBy'] as String?,
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map(
                (cat) => ProductCategory.fromJson(cat as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productCategoryId': productCategoryId,
      'productName': productName,
      'description': description,
      'status': status,
      'imgUrls': json.encode(imgUrls),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
    };
  }

  // Helper getters
  String get firstImageUrl => imgUrls.isNotEmpty ? imgUrls.first : '';

  bool get hasImages => imgUrls.isNotEmpty;

  bool get isActive => status;

  Product copyWith({
    String? id,
    String? productCategoryId,
    String? productName,
    String? description,
    bool? status,
    List<String>? imgUrls,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    List<ProductCategory>? categories,
  }) {
    return Product(
      id: id ?? this.id,
      productCategoryId: productCategoryId ?? this.productCategoryId,
      productName: productName ?? this.productName,
      description: description ?? this.description,
      status: status ?? this.status,
      imgUrls: imgUrls ?? this.imgUrls,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      categories: categories ?? this.categories,
    );
  }
}

// Product List Response Model
class ProductListResponse {
  final List<Product> items;
  final int totalItems;
  final int pageNumber;
  final int pageSize;
  final int totalPages;

  ProductListResponse({
    required this.items,
    required this.totalItems,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
  });

  // Computed properties
  bool get hasNextPage => pageNumber < totalPages;
  bool get hasPreviousPage => pageNumber > 1;
  int get pageIndex => pageNumber;

  factory ProductListResponse.fromJson(Map<String, dynamic> json) {
    final dataJson = json['data'] as Map<String, dynamic>? ?? json;

    return ProductListResponse(
      items:
          (dataJson['items'] as List<dynamic>?)
              ?.map((item) => Product.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      totalItems: dataJson['totalItems'] as int? ?? 0,
      pageNumber: dataJson['pageNumber'] as int? ?? 1,
      pageSize: dataJson['pageSize'] as int? ?? 10,
      totalPages: dataJson['totalPages'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((item) => item.toJson()).toList(),
      'totalItems': totalItems,
      'pageNumber': pageNumber,
      'pageSize': pageSize,
      'totalPages': totalPages,
    };
  }
}

// Product Response Model (for single product)
class ProductResponse {
  final Product product;
  final bool success;
  final String? message;

  ProductResponse({required this.product, this.success = true, this.message});

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final dataJson = json['data'] as Map<String, dynamic>? ?? json;

    return ProductResponse(
      product: Product.fromJson(dataJson),
      success: json['success'] as bool? ?? true,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'data': product.toJson(), 'success': success, 'message': message};
  }
}

// lib/features/order/model/review.dart

class ReviewRequest {
  final String customerId;
  final String itemDetailId;
  final int rating;
  final String contents;
  final String imgUrl;
  final int type;

  ReviewRequest({
    required this.customerId,
    required this.itemDetailId,
    required this.rating,
    required this.contents,
    required this.imgUrl,
    this.type = 3,
  });

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'itemDetailId': itemDetailId,
      'rating': rating,
      'contents': contents,
      'imgUrl': imgUrl,
      'type': type,
    };
  }
}

class ReviewResponse {
  final bool success;
  final String message;
  final dynamic data;

  ReviewResponse({required this.success, required this.message, this.data});

  factory ReviewResponse.fromJson(Map<String, dynamic> json) {
    return ReviewResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'],
    );
  }
}

class Review {
  final String id;
  final String customerId;
  final String itemDetailId;
  final int rating;
  final String contents;
  final String imgUrl;
  final int type;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.customerId,
    required this.itemDetailId,
    required this.rating,
    required this.contents,
    required this.imgUrl,
    required this.type,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      itemDetailId: json['itemDetailId'] as String? ?? '',
      rating: json['rating'] as int? ?? 0,
      contents: json['contents'] as String? ?? '',
      imgUrl: json['imgUrl'] as String? ?? '',
      type: json['type'] as int? ?? 0,
      createdAt: DateTime.parse(
        json['createdAt'] as String? ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}

class ReviewListResponse {
  final bool success;
  final String message;
  final ReviewListData data;

  ReviewListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ReviewListResponse.fromJson(Map<String, dynamic> json) {
    return ReviewListResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: ReviewListData.fromJson(
        json['data'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class ReviewListData {
  final List<Review> items;
  final int totalItems;
  final int pageNumber;
  final int pageSize;
  final int totalPages;

  ReviewListData({
    required this.items,
    required this.totalItems,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
  });

  factory ReviewListData.fromJson(Map<String, dynamic> json) {
    return ReviewListData(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => Review.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalItems: json['totalItems'] as int? ?? 0,
      pageNumber: json['pageNumber'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 10,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }
}

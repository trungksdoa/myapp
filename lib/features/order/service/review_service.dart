// lib/features/order/service/review_service.dart

import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:myapp/features/order/interface/review_interface.dart';
import 'package:myapp/features/order/model/review.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ReviewService implements IReviewService {
  static final ReviewService _instance = ReviewService._internal();
  factory ReviewService() => _instance;
  ReviewService._internal();

  late final DioClient _dioClient;
  static String get _baseUrl =>
      dotenv.env['REVIEW_BASE_URL'] ??
      'https://exotic-rosene-nghi-dna-e732b270.koyeb.app/';
  bool _isInitialized = false;

  final logger = LoggerService.instance;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _dioClient = DioClient();
      _isInitialized = true;
      logger.d('[ReviewService] Initialized');
    } catch (e) {
      logger.d('[ReviewService] Initialize failed: $e');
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
  Future<ReviewResponse> submitReview(ReviewRequest request) async {
    await _ensureInitialized();

    try {
      logger.d('[ReviewService] Submitting review: ${request.toJson()}');

      final response = await _dioClient.post(
        '/api/review',
        data: request.toJson(),
        customBaseUrl: _baseUrl,
      );

      logger.d(
        '[ReviewService] Review submitted successfully: ${response.data}',
      );

      return ReviewResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e, stackTrace) {
      logger.d('[ReviewService] Error submitting review: $e');
      logger.d('[ReviewService] StackTrace: $stackTrace');

      return ReviewResponse(
        success: false,
        message: 'Lỗi khi gửi đánh giá: $e',
      );
    }
  }

  Future<ReviewListResponse> getReviewsByOrderId(
    String orderId, {
    int pageIndex = 1,
    int pageSize = 10,
    String sortDirection = 'asc',
  }) async {
    await _ensureInitialized();

    try {
      final response = await _dioClient.get(
        '/api/review',
        queryParameters: {
          'pageIndex': pageIndex,
          'pageSize': pageSize,
          'sortDirection': sortDirection,
          'type': 3,
          'orderId': orderId,
        },
        customBaseUrl: _baseUrl,
      );

      final responseData = response.data as Map<String, dynamic>;
      if (response.statusCode == 200 && responseData['success'] == true) {
        logger.d(
          '[ReviewService] Reviews fetched successfully for order: $orderId',
        );
        return ReviewListResponse.fromJson(responseData);
      }
      return ReviewListResponse(
        success: false,
        message: responseData['message'] ?? 'Lấy danh sách đánh giá thất bại',
        data: ReviewListData(
          items: [],
          totalItems: 0,
          pageNumber: 1,
          pageSize: pageSize,
          totalPages: 0,
        ),
      );
    } catch (e) {
      logger.d('[ReviewService] Get reviews failed: $e');
      return ReviewListResponse(
        success: false,
        message: 'Lấy danh sách đánh giá thất bại: $e',
        data: ReviewListData(
          items: [],
          totalItems: 0,
          pageNumber: 1,
          pageSize: pageSize,
          totalPages: 0,
        ),
      );
    }
  }
}

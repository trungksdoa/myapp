// lib/features/order/service/order_service.dart

import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../interface/order_interface.dart';
import '../model/order.dart';

class OrderService implements IOrderService {
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;
  OrderService._internal();

  late final DioClient _dioClient;
  static String get _baseUrl =>
      dotenv.env['ORDER_BASE_URL'] ?? 'https://orders.devnest.io.vn';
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
      logger.d('[OrderService] Initialize failed: $e');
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
  Future<OrderResponse> createOrder(OrderCreateRequest request) async {
    await _ensureInitialized();

    try {
      final response = await _dioClient.post(
        '/api/Order',
        data: request.toJson(),
        customBaseUrl: _baseUrl,
      );
      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        logger.d(
          '[OrderService] Order created successfully: ${responseData['data']?['order']?['id']}',
        );
        return OrderResponse.fromJson(responseData);
      }
      return OrderResponse(
        success: false,
        message: responseData['message'] ?? 'Tạo đơn hàng thất bại',
      );
    } catch (e) {
      logger.d('[OrderService] Create order failed: $e');
      return OrderResponse(
        success: false,
        message: 'Tạo đơn hàng thất bại: $e',
      );
    }
  }

  @override
  Future<OrderResponse> checkOrderStatus(String orderId) async {
    await _ensureInitialized();

    try {
      final response = await _dioClient.get(
        '/api/Order/check-status-cancel/$orderId',
        customBaseUrl: _baseUrl,
      );
      final responseData = response.data as Map<String, dynamic>;
      if (response.statusCode == 200) {
        return OrderResponse(
          success: true,
          message: 'Kiểm tra trạng thái thành công',
          data: responseData['data'],
        );
      }
      return OrderResponse(
        success: false,
        message: 'Kiểm tra trạng thái thất bại',
      );
    } catch (e) {
      logger.d('[OrderService] Check order status failed: $e');
      return OrderResponse(
        success: false,
        message: 'Kiểm tra trạng thái thất bại: $e',
      );
    }
  }

  @override
  Future<OrderResponse> updateOrderStatusToCompleted(String orderId) async {
    await _ensureInitialized();

    try {
      final response = await _dioClient.put(
        '/api/Order/update-status-to-cancel/$orderId',
        customBaseUrl: _baseUrl,
      );
      final responseData = response.data as Map<String, dynamic>;
      if (response.statusCode == 200) {
        return OrderResponse(
          success: true,
          message: 'Cập nhật trạng thái thành công',
        );
      }
      return OrderResponse(
        success: false,
        message: 'Cập nhật trạng thái thất bại',
      );
    } catch (e) {
      logger.d('[OrderService] Update order status failed: $e');
      return OrderResponse(
        success: false,
        message: 'Cập nhật trạng thái thất bại: $e',
      );
    }
  }

  Future<OrderListResponse> getAllOrders({
    int pageIndex = 1,
    int pageSize = 1000,
    String sortDirection = 'asc',
  }) async {
    await _ensureInitialized();

    try {
      final response = await _dioClient.get(
        '/api/Order',
        queryParameters: {
          'pageIndex': pageIndex,
          'pageSize': pageSize,
          'sortDirection': sortDirection,
        },
        customBaseUrl: _baseUrl,
      );
      final responseData = response.data as Map<String, dynamic>;
      if (response.statusCode == 200 && responseData['success'] == true) {
        logger.d('[OrderService] Orders fetched successfully');
        return OrderListResponse.fromJson(responseData);
      }
      return OrderListResponse(
        success: false,
        message: responseData['message'] ?? 'Lấy danh sách đơn hàng thất bại',
        data: OrderListData(
          items: [],
          totalItems: 0,
          pageNumber: 1,
          pageSize: pageSize,
          totalPages: 0,
        ),
      );
    } catch (e) {
      logger.d('[OrderService] Get orders failed: $e');
      return OrderListResponse(
        success: false,
        message: 'Lấy danh sách đơn hàng thất bại: $e',
        data: OrderListData(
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

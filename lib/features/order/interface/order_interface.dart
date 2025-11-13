// lib/features/order/interface/order_interface.dart

import '../model/order.dart';

abstract class IOrderService {
  Future<void> initialize();
  Future<OrderResponse> createOrder(OrderCreateRequest request);
  Future<OrderResponse> checkOrderStatus(String orderId);
  Future<OrderResponse> updateOrderStatusToCompleted(String orderId);
}

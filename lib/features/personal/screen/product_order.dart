import 'package:flutter/material.dart';
import 'package:myapp/core/currency_format.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/features/order/screen/review_screen.dart';
import 'package:myapp/features/order/service/order_service.dart';
import 'package:myapp/features/order/model/order.dart';
import 'package:myapp/features/order/service/review_service.dart';
import 'package:myapp/features/order/model/review.dart';

class OrdersBodyWidget extends StatefulWidget {
  const OrdersBodyWidget({super.key});

  @override
  State<OrdersBodyWidget> createState() => _OrdersBodyWidgetState();
}

class _OrdersBodyWidgetState extends State<OrdersBodyWidget>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final OrderService _orderService = OrderService();
  final ReviewService _reviewService = ReviewService();
  late TabController _tabController;

  List<Order> _orders = [];
  bool _isLoading = true;
  String? _error;
  Map<String, List<Review>> _orderReviews = {};

  String get _currentUserId => _authService.userId ?? '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.index = 0; // Thêm dòng này
    _initializeAndFetchOrders();
  }

  Future<void> _initializeAndFetchOrders() async {
    await _orderService.initialize();
    await _reviewService.initialize();
    await _fetchOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchOrders({bool isRefresh = false}) async {
    if (_currentUserId.isEmpty) {
      if (!isRefresh) {
        setState(() {
          _isLoading = false;
          _error = 'Không tìm thấy thông tin người dùng';
        });
      }
      return;
    }

    try {
      if (!isRefresh) {
        setState(() => _isLoading = true);
      }
      final response = await _orderService.getAllOrders();
      if (response.success) {
        setState(() {
          _orders = response.data.items
              .where((order) => order.customerId == _currentUserId)
              .toList();
          if (!isRefresh) _isLoading = false;
        });
        // Fetch reviews for all orders
        await _fetchReviewsForOrders();
      } else {
        if (!isRefresh) {
          setState(() {
            _error = response.message;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (!isRefresh) {
        setState(() {
          _error = 'Lỗi khi tải đơn hàng: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchReviewsForOrders() async {
    for (final order in _orders) {
      try {
        final response = await _reviewService.getReviewsByOrderId(order.id);
        if (response.success) {
          setState(() {
            _orderReviews[order.id] = response.data.items;
          });
        }
      } catch (e) {
        // Ignore errors for individual reviews
      }
    }
  }

  List<Order> _getOrdersByStatus(int status) {
    return _orders.where((order) => order.status == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn hàng của tôi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : RefreshIndicator(
              onRefresh: () => _fetchOrders(isRefresh: true),
              child: Column(
                children: [
                  // Tab selection
                  Container(
                    margin: const EdgeInsets.all(16),
                    child: TabBar(
                      controller: _tabController,
                      tabs: const [
                        Tab(text: 'Chờ xác nhận'), // Pending
                        Tab(text: 'Thành công'), // Successful
                      ],
                      indicator: BoxDecoration(
                        color: const Color(0xFF4A9B8E),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.black,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                    ),
                  ),

                  // Store section (you can customize this)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.store, color: Colors.grey),
                        const SizedBox(width: 8),
                        const Text(
                          'Cửa hàng Petting',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        Text(
                          'Xem cửa hàng',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Order list
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildOrderList(_getOrdersByStatus(0)), // Pending
                        _buildOrderList(_getOrdersByStatus(4)), // Successful
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildOrderList(List<Order> orders) {
    if (orders.isEmpty) {
      return const Center(child: Text('Không có đơn hàng nào'));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Đơn hàng #${order.id.substring(0, 8)}...',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    Currency.formatVND(order.totalAmount),
                    style: const TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Thanh toán: ${order.paymentMethod}',
                style: TextStyle(color: Colors.grey[600]),
              ),
              if (order.note.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Ghi chú: ${order.note}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Ngày tạo: ${order.createdAt.toLocal().toString().split(' ')[0]}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              const SizedBox(height: 12),
              // Review button - only show for successful orders
              if (order.status == 4) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final reviews = _orderReviews[order.id] ?? [];
                      if (reviews.isNotEmpty) {
                        _showReviewsDialog(context, reviews);
                      } else {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReviewScreen(
                              orderId: order.id,
                              productName: 'Sản phẩm đơn hàng',
                            ),
                          ),
                        );
                        if (result == true) {
                          await _fetchOrders();
                        }
                      }
                    },
                    icon: Icon(
                      (_orderReviews[order.id] ?? []).isNotEmpty
                          ? Icons.visibility
                          : Icons.star_outline,
                      size: 18,
                    ),
                    label: Text(
                      (_orderReviews[order.id] ?? []).isNotEmpty
                          ? 'Xem đánh giá (${(_orderReviews[order.id] ?? []).length})'
                          : 'Đánh giá sản phẩm',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          (_orderReviews[order.id] ?? []).isNotEmpty
                          ? Colors.blue[600]
                          : Colors.amber[600],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showReviewsDialog(BuildContext context, List<Review> reviews) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Đánh giá sản phẩm (${reviews.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
                    final review = reviews[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ...List.generate(
                                5,
                                (i) => Icon(
                                  i < review.rating
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                review.createdAt.toLocal().toString().split(
                                  ' ',
                                )[0],
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(review.contents),
                          if (review.imgUrl.isNotEmpty &&
                              Uri.tryParse(review.imgUrl)?.hasScheme ==
                                  true) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                review.imgUrl,
                                height: 100,
                                width: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      height: 100,
                                      width: 100,
                                      color: Colors.grey[200],
                                      child: const Icon(
                                        Icons.broken_image,
                                        color: Colors.grey,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Đóng'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

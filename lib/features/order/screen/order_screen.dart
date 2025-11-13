import 'package:flutter/material.dart';
import 'package:myapp/core/colors.dart';
import 'package:myapp/core/currency_format.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/features/order/model/address.dart';
import 'package:myapp/features/order/service/address_service.dart';
import 'package:myapp/features/personal/interface/user.dart';
import 'package:myapp/route/navigate_helper.dart';
import '../service/order_service.dart';
import '../model/order.dart';
import 'package:myapp/features/order/widgets/customer_info_widget.dart';
import 'package:myapp/features/order/widgets/address_info_widget.dart';
import 'package:myapp/features/order/widgets/payment_info_widget.dart';
import 'package:myapp/features/order/widgets/item_detail_info_widget.dart';

class OrderScreen extends StatefulWidget {
  final String shopId;
  final List<OrderItem> items;
  final double totalAmount;

  const OrderScreen({
    super.key,
    required this.shopId,
    required this.items,
    required this.totalAmount,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final OrderService _orderService = OrderService();
  final AddressService _addressService = AddressService();
  final logger = LoggerService.instance;
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  final _bankIdController = TextEditingController();
  final _bankTransactionIdController = TextEditingController();
  final AuthService _authService = AuthService();

  String get _currentUserId => _authService.userId ?? '';

  double get _calculatedTotalAmount {
    final subtotal = widget.totalAmount;
    final isCashPayment = _paymentMethod == 'CASH';
    final shipping = isCashPayment
        ? 0.0
        : 0.0; // Tạm thời giảm phí vận chuyển về 0
    final taxRate = isCashPayment ? 0.05 : 0.1;
    final tax = subtotal * taxRate;
    return subtotal + shipping + tax;
  }

  User? user;
  String _paymentMethod = 'CASH';
  bool _isLoading = false;
  bool _isInitializing = true;
  String? _error;

  // Address related state
  List<Address> _addresses = [];
  Address? _selectedAddress;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    setState(() {
      _isInitializing = true;
      _error = null;
    });

    try {
      // Initialize services
      await _orderService.initialize();
      await _addressService.initialize();

      // Load user data
      user = await _authService.getCurrentUser();

      // Load addresses
      final addressResponse = await _addressService.getAddressesByAccountId(
        accountId: _currentUserId,
      );
      if (addressResponse.success) {
        _addresses = addressResponse.data?.items ?? [];
        // Select first address as default if available
        if (_addresses.isNotEmpty) {
          _selectedAddress = _addresses.first;
        }
      }

      setState(() {
        _isInitializing = false;
      });
    } catch (e) {
      logger.d('[OrderScreen] Initialize data failed: $e');
      setState(() {
        _error = 'Không thể tải dữ liệu. Vui lòng thử lại.';
        _isInitializing = false;
      });
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _bankIdController.dispose();
    _bankTransactionIdController.dispose();
    super.dispose();
  }

  Future<void> _createOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final request = OrderCreateRequest(
        customerId: _currentUserId,
        shopId: widget.shopId,
        shipAddressId: _selectedAddress?.id ?? '',
        totalAmount: _calculatedTotalAmount,
        paymentMethod: _paymentMethod,
        note: _noteController.text.trim(),
        status: 0,
        bankId: _bankIdController.text.trim(),
        bankTransactionId: _bankTransactionIdController.text.trim(),
        isPaid: false, // Always false since we removed the checkbox
        items: widget.items,
      );

      final response = await _orderService.createOrder(request);

      if (response.success) {
        // Nếu là thanh toán QR, navigate sang trang QR
        if (_paymentMethod == 'QR') {
          if (mounted) {
            NavigateHelper.goToQrPayment(
              context,
              order: response.order!,
              paymentQr: response.paymentQr!,
              amount: _calculatedTotalAmount,
            );
          }
        } else {
          // Thanh toán khác, hiện success và pop
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✓ Đặt hàng thành công'),
                backgroundColor: Colors.green,
              ),
            );
            NavigateHelper.pop(context);
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      logger.d('[OrderScreen] Create order error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Có lỗi xảy ra: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Show loading during initialization
    if (_isInitializing) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                'Đang tải dữ liệu...',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // Show error if initialization failed
    if (_error != null) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _error!,
                style: const TextStyle(fontSize: 16, color: Colors.red),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Xác nhận đơn hàng'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => NavigateHelper.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Order Summary Header - Fixed
              _buildOrderSummaryHeader(theme),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 8),

                        // User Info Section
                        CustomerInfoWidget(user: user),

                        const SizedBox(height: 8),

                        // Shipping Address Section
                        AddressInfoWidget(
                          addressService: _addressService,
                          currentUserId: _currentUserId,
                          selectedAddress: _selectedAddress,
                          onAddressChanged: (address) {
                            setState(() => _selectedAddress = address);
                          },
                        ),

                        const SizedBox(height: 8),

                        // Payment Method Section
                        PaymentInfoWidget(
                          paymentMethod: _paymentMethod,
                          onPaymentMethodChanged: (method) {
                            setState(() => _paymentMethod = method);
                          },
                          bankIdController: _bankIdController,
                          bankTransactionIdController:
                              _bankTransactionIdController,
                        ),

                        const SizedBox(height: 8),

                        // Order Items Section
                        ItemDetailInfoWidget(items: widget.items),

                        const SizedBox(height: 8),

                        // Additional Info Section
                        _buildAdditionalInfoSection(),

                        const SizedBox(height: 8),

                        // Price Breakdown Section
                        _buildPriceBreakdownSection(theme),

                        const SizedBox(height: 100), // Space for button
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Fixed Bottom Button
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomCheckoutButton(theme),
          ),

          // Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  // Order Summary Header (Fixed at top)
  Widget _buildOrderSummaryHeader(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tổng đơn hàng',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                Currency.formatVND(_calculatedTotalAmount),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${widget.items.length} sản phẩm',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Additional Info Section
  Widget _buildAdditionalInfoSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.note_outlined, color: Colors.grey[700]),
              const SizedBox(width: 8),
              const Text(
                'Ghi chú',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Nhập ghi chú cho đơn hàng (tùy chọn)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
          ),
        ],
      ),
    );
  }

  // Price Breakdown Section
  Widget _buildPriceBreakdownSection(ThemeData theme) {
    final subtotal = widget.totalAmount;
    final isCashPayment = _paymentMethod == 'CASH';
    final shipping = isCashPayment
        ? 0.0
        : 0.0; // Tạm thời giảm phí vận chuyển về 0
    final taxRate = isCashPayment ? 0.05 : 0.1;
    final tax = subtotal * taxRate;
    final total = subtotal + shipping + tax;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildPriceRow('Tạm tính', subtotal),
          const SizedBox(height: 8),
          if (shipping > 0) ...[
            _buildPriceRow('Phí vận chuyển', shipping),
            const SizedBox(height: 8),
          ],
          _buildPriceRow('Thuế VAT (${(taxRate * 100).toInt()}%)', tax),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          _buildPriceRow('Tổng cộng', total, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.black : Colors.grey[700],
          ),
        ),
        Text(
          Currency.formatVND(amount),
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? Colors.blue : Colors.black87,
          ),
        ),
      ],
    );
  }

  // Bottom Checkout Button
  Widget _buildBottomCheckoutButton(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: _isLoading ? null : _createOrder,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline),
              const SizedBox(width: 8),
              Text(
                _isLoading ? 'Đang xử lý...' : 'Xác nhận đặt hàng',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

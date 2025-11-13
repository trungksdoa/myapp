// lib/features/order/screen/qr_payment_screen.dart

import 'package:flutter/material.dart';
import 'package:myapp/core/colors.dart';
import 'package:myapp/core/currency_format.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:myapp/features/order/service/order_service.dart';
import 'package:myapp/features/order/model/order.dart';
import 'package:myapp/route/navigate_helper.dart';

class QrPaymentScreen extends StatefulWidget {
  final OrderResponse? orderResponse;
  final Order order;
  final double amount;
  final PaymentQr? paymentQr;

  const QrPaymentScreen({
    super.key,
    this.orderResponse,
    required this.order,
    required this.amount,
    this.paymentQr,
  });

  @override
  State<QrPaymentScreen> createState() => _QrPaymentScreenState();
}

class _QrPaymentScreenState extends State<QrPaymentScreen> {
  final OrderService _orderService = OrderService();
  final logger = LoggerService.instance;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _orderService.initialize();
  }

  String _buildQrUrl() {
    final paymentQr = widget.orderResponse?.paymentQr ?? widget.paymentQr;

    if (paymentQr == null) {
      return '';
    }

    // Ưu tiên sử dụng qrImageUrl từ backend
    if (paymentQr.qrImageUrl.isNotEmpty) {
      return paymentQr.qrImageUrl;
    }

    // Fallback: tạo URL từ sepay
    return 'https://qr.sepay.vn/img?acc=${paymentQr.accountNumber}&bank=${paymentQr.bankCode}&amount=${paymentQr.amount}&des=${Uri.encodeComponent(paymentQr.description)}&template=${paymentQr.template}&download=${paymentQr.download}';
  }

  Future<void> _checkPaymentStatus() async {
    if (_isChecking) return;

    setState(() => _isChecking = true);

    try {
      final orderId = widget.order.id;

      if (orderId == null) {
        _showSnackBar('Không tìm thấy ID đơn hàng', Colors.red);
        return;
      }

      final response = await _orderService.checkOrderStatus(orderId);

      if (response.success && response.data != null) {
        // isCancel = false nghĩa là đơn hàng vẫn active (đã thanh toán)
        final isPaid = response.data!['isCancel'] == true;

        if (isPaid) {
          // Update status to completed
          // await _orderService.updateOrderStatusToCompleted(orderId);

          if (mounted) {
            _showSnackBar('✓ Thanh toán thành công!', Colors.green);
            NavigateHelper.pop(context);
          }
        } else {
          if (mounted) {
            _showSnackBar(
              'Chưa nhận được thanh toán. Vui lòng thử lại sau.',
              Colors.orange,
            );
          }
        }
      } else {
        if (mounted) {
          _showSnackBar(
            'Lỗi kiểm tra thanh toán: ${response.message}',
            Colors.red,
          );
        }
      }
    } catch (e) {
      logger.d('[QrPaymentScreen] Check payment status error: $e');
      if (mounted) {
        _showSnackBar('Lỗi: $e', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final qrUrl = _buildQrUrl();
    final paymentQr = widget.orderResponse?.paymentQr ?? widget.paymentQr;

    if (paymentQr == null) {
      // Hiển thị loading hoặc error nếu không có payment data
      return Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          elevation: 0,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          title: const Text('Thanh toán QR'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => NavigateHelper.pop(context),
          ),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Đang tải thông tin thanh toán...'),
            ],
          ),
        ),
      );
    }

    final amount = paymentQr.amount;
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Thanh toán QR'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => NavigateHelper.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Header with amount
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Số tiền cần thanh toán',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  Currency.formatVND(amount.toDouble()),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                if (paymentQr.orderId.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Mã đơn: ${paymentQr.orderId.substring(0, 8).toUpperCase()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Instructions
                  Container(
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
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.blue[600],
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Hướng dẫn thanh toán',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInstructionItem(
                          '1',
                          'Mở ứng dụng ngân hàng hoặc ví điện tử',
                        ),
                        const SizedBox(height: 12),
                        _buildInstructionItem('2', 'Quét mã QR bên dưới'),
                        const SizedBox(height: 12),
                        _buildInstructionItem(
                          '3',
                          'Kiểm tra số tiền và xác nhận thanh toán',
                        ),
                        const SizedBox(height: 12),
                        _buildInstructionItem(
                          '4',
                          'Nhấn "Đã hoàn thành" sau khi thanh toán',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // QR Code + Bank info card (polished)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Quét mã QR để thanh toán',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // QR image centered and responsive
                        Center(
                          child: Container(
                            constraints: const BoxConstraints(
                              maxWidth: 300,
                              maxHeight: 300,
                            ),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: qrUrl.isNotEmpty
                                  ? Image.network(
                                      qrUrl,
                                      fit: BoxFit.contain,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                            if (loadingProgress == null)
                                              return child;
                                            return const SizedBox(
                                              height: 120,
                                              width: 120,
                                              child: Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                            );
                                          },
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return _buildQrError();
                                          },
                                    )
                                  : _buildQrError(),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Bank info
                        _buildBankInfo(paymentQr),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Complete Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isChecking ? null : _checkPaymentStatus,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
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
                          if (_isChecking)
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          else
                            const Icon(Icons.check_circle_outline),
                          const SizedBox(width: 8),
                          Text(
                            _isChecking ? 'Đang kiểm tra...' : 'Đã hoàn thành',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Note
                  Text(
                    'Vui lòng nhấn "Đã hoàn thành" sau khi thực hiện thanh toán để xác nhận.',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                color: Colors.blue[600],
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4)),
        ),
      ],
    );
  }

  Widget _buildQrError() {
    return Container(
      color: Colors.grey[100],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.qr_code_scanner, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text('Không thể tải mã QR', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildBankInfo(PaymentQr paymentQr) {
    return Column(
      children: [
        _buildInfoRow('Ngân hàng:', paymentQr.bankName),
        const SizedBox(height: 8),
        _buildInfoRow('Số tài khoản:', paymentQr.accountNumber),
        const SizedBox(height: 8),
        _buildInfoRow('Chủ tài khoản:', paymentQr.accountName),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nội dung:',
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                paymentQr.description,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
      ],
    );
  }
}

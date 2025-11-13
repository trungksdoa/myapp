import 'package:flutter/material.dart';

class PaymentInfoWidget extends StatefulWidget {
  final String paymentMethod;
  final ValueChanged<String> onPaymentMethodChanged;
  final TextEditingController bankIdController;
  final TextEditingController bankTransactionIdController;

  const PaymentInfoWidget({
    super.key,
    required this.paymentMethod,
    required this.onPaymentMethodChanged,
    required this.bankIdController,
    required this.bankTransactionIdController,
  });

  @override
  State<PaymentInfoWidget> createState() => _PaymentInfoWidgetState();
}

class _PaymentInfoWidgetState extends State<PaymentInfoWidget> {
  @override
  Widget build(BuildContext context) {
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
              Icon(Icons.payment_outlined, color: Colors.grey[700]),
              const SizedBox(width: 8),
              const Text(
                'Phương thức thanh toán',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPaymentOption('CASH', 'Tại cửa hàng', Icons.money),
          const SizedBox(height: 8),
          _buildPaymentOption('CARD', 'Thẻ ngân hàng', Icons.credit_card),
          const SizedBox(height: 8),
          _buildPaymentOption(
            'TRANSFER',
            'Chuyển khoản',
            Icons.account_balance,
          ),
          const SizedBox(height: 8),
          _buildPaymentOption('QR', 'Thanh toán QR', Icons.qr_code),

          // Bank info fields (show only for TRANSFER)
          if (widget.paymentMethod == 'TRANSFER') ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: widget.bankIdController,
              decoration: InputDecoration(
                labelText: 'Mã ngân hàng',
                prefixIcon: const Icon(Icons.account_balance),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: widget.bankTransactionIdController,
              decoration: InputDecoration(
                labelText: 'Mã giao dịch',
                prefixIcon: const Icon(Icons.receipt_long),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ],

          // Removed isPaid checkbox as requested
        ],
      ),
    );
  }

  Widget _buildPaymentOption(String value, String label, IconData icon) {
    final isSelected = widget.paymentMethod == value;
    return InkWell(
      onTap: () => widget.onPaymentMethodChanged(value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.blue : Colors.grey[600]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? Colors.blue : Colors.black87,
                ),
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: Colors.blue),
          ],
        ),
      ),
    );
  }
}

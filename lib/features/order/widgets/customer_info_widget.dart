import 'package:flutter/material.dart';
import 'package:myapp/features/personal/interface/user.dart';

class CustomerInfoWidget extends StatelessWidget {
  final User? user;

  const CustomerInfoWidget({super.key, required this.user});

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
              Icon(Icons.person_outline, color: Colors.grey[700]),
              const SizedBox(width: 8),
              const Text(
                'Thông tin khách hàng',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (user != null) ...[
            _buildInfoRow(
              Icons.account_circle,
              user!.fullName ?? 'Chưa cập nhật',
            ),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.email_outlined, user?.email ?? 'Chưa cập nhật'),
          ] else
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: Colors.grey[700])),
        ),
      ],
    );
  }
}

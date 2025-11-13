import 'package:flutter/material.dart';
import 'package:myapp/features/order/model/address.dart';
import 'package:myapp/features/order/service/address_service.dart';

class AddressInfoWidget extends StatefulWidget {
  final AddressService addressService;
  final String currentUserId;
  final Address? selectedAddress;
  final ValueChanged<Address?> onAddressChanged;

  const AddressInfoWidget({
    super.key,
    required this.addressService,
    required this.currentUserId,
    required this.selectedAddress,
    required this.onAddressChanged,
  });

  @override
  State<AddressInfoWidget> createState() => _AddressInfoWidgetState();
}

class _AddressInfoWidgetState extends State<AddressInfoWidget> {
  List<Address> _addresses = [];
  bool _isLoadingAddresses = false;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  @override
  void didUpdateWidget(AddressInfoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentUserId != widget.currentUserId) {
      _loadAddresses();
    }
  }

  Future<void> _loadAddresses() async {
    if (widget.currentUserId.isEmpty) return;

    setState(() => _isLoadingAddresses = true);

    try {
      final response = await widget.addressService.getAddressesByAccountId(
        accountId: widget.currentUserId,
      );

      if (response.success && response.data != null) {
        setState(() {
          _addresses = response.data!.items;
          // Auto select first address if available and none selected
          if (_addresses.isNotEmpty && widget.selectedAddress == null) {
            widget.onAddressChanged(_addresses.first);
          }
        });
      }
    } catch (e) {
      // Handle error silently or show snackbar if needed
    } finally {
      if (mounted) {
        setState(() => _isLoadingAddresses = false);
      }
    }
  }

  void _showAddAddressDialog() {
    final receiverNameController = TextEditingController();
    final addressNameController = TextEditingController();
    final phoneNumberController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm địa chỉ mới'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: receiverNameController,
                decoration: const InputDecoration(
                  labelText: 'Tên người nhận',
                  hintText: 'Nhập tên người nhận',
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Vui lòng nhập tên người nhận';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: addressNameController,
                decoration: const InputDecoration(
                  labelText: 'Địa chỉ',
                  hintText: 'Nhập địa chỉ đầy đủ',
                ),
                maxLines: 3,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Vui lòng nhập địa chỉ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phoneNumberController,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  hintText: 'Nhập số điện thoại',
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Vui lòng nhập số điện thoại';
                  }
                  if (!RegExp(r'^[0-9]{10,11}$').hasMatch(value!)) {
                    return 'Số điện thoại không hợp lệ';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                try {
                  final request = CreateAddressRequest(
                    accountId: widget.currentUserId,
                    receiverName: receiverNameController.text.trim(),
                    addressName: addressNameController.text.trim(),
                    phoneNumber: phoneNumberController.text.trim(),
                  );

                  await widget.addressService.createAddress(request);
                  await _loadAddresses(); // Reload addresses

                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Thêm địa chỉ thành công'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Lỗi: ${e.toString()}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on_outlined, color: Colors.grey[700]),
                  const SizedBox(width: 8),
                  const Text(
                    'Địa chỉ giao hàng',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              TextButton.icon(
                onPressed: _showAddAddressDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Thêm'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoadingAddresses)
            const Center(child: CircularProgressIndicator())
          else if (_addresses.isEmpty)
            const Center(
              child: Text(
                'Chưa có địa chỉ nào. Vui lòng thêm địa chỉ mới.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            DropdownButtonFormField<Address>(
              value: widget.selectedAddress,
              decoration: InputDecoration(
                hintText: 'Chọn địa chỉ giao hàng',
                prefixIcon: const Icon(Icons.home_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              items: _addresses.map((address) {
                return DropdownMenuItem<Address>(
                  value: address,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          address.receiverName,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
              onChanged: widget.onAddressChanged,
              validator: (value) {
                if (value == null) {
                  return 'Vui lòng chọn địa chỉ giao hàng';
                }
                return null;
              },
            ),

          if (widget.selectedAddress != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                '${widget.selectedAddress!.addressName}\n'
                'SĐT: ${widget.selectedAddress!.phoneNumber}',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ),
        ],
      ),
    );
  }
}

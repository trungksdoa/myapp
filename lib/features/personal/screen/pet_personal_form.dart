import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:myapp/shared/model/pet.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/features/personal/service/pet_service.dart';
import 'package:myapp/core/utils/logger_service.dart';

class PetFormScreen extends StatefulWidget {
  final Pet? pet;
  const PetFormScreen({super.key, this.pet});

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final formKey = GlobalKey<FormState>();

  // Services
  final PetService _petService = PetService();
  final AuthService _authService = AuthService();
  final logger = LoggerService.instance;

  // State variables
  bool _isLoading = false;
  late final name = TextEditingController(text: widget.pet?.petName);
  late final dob = TextEditingController(
    text: widget.pet?.dateOfBirth != null
        ? DateFormat('dd/MM/yyyy').format(widget.pet!.dateOfBirth)
        : null,
  );
  late final species = TextEditingController(text: widget.pet?.petType);
  late final size = TextEditingController(text: widget.pet?.size);
  late final gender = ValueNotifier<String>(widget.pet?.gender ?? 'Đực');

  Future<void> _createPet() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Lấy account ID từ AuthService
      final accountId = _authService.userId;
      if (accountId == null) {
        throw Exception('Không tìm thấy thông tin tài khoản');
      }

      // Chuyển đổi ngày tháng sang format yyyy-MM-dd
      String? birthdayFormatted;
      if (dob.text.isNotEmpty) {
        final parsedDate = DateFormat('dd/MM/yyyy').tryParse(dob.text);
        if (parsedDate != null) {
          birthdayFormatted = DateFormat('yyyy-MM-dd').format(parsedDate);
        }
      }

      final response = await _petService.createPet(
        accountId: accountId,
        name: name.text.trim(),
        petType: species.text.trim(),
        birthday: birthdayFormatted,
        size: size.text.trim().isNotEmpty ? size.text.trim() : null,
        gender: gender.value,
      );

      if (response.success) {
        // Hiển thị thông báo thành công
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? 'Tạo thú cưng thành công'),
              backgroundColor: Colors.green,
            ),
          );

          // Trả về 'created' để signal cho màn hình trước reload
          Navigator.of(context).pop('created');
        }
      } else {
        throw Exception(response.message ?? 'Tạo thú cưng thất bại');
      }
    } catch (e) {
      logger.d('[PetFormScreen] Create pet error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updatePet() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Lấy account ID từ AuthService
      final accountId = _authService.userId;
      if (accountId == null) {
        throw Exception('Không tìm thấy thông tin tài khoản');
      }

      // Kiểm tra petId
      final petId = widget.pet?.petId;
      if (petId == null) {
        throw Exception('Không tìm thấy ID thú cưng');
      }

      // Chuyển đổi ngày tháng sang format yyyy-MM-dd
      String? birthdayFormatted;
      if (dob.text.isNotEmpty) {
        final parsedDate = DateFormat('dd/MM/yyyy').tryParse(dob.text);
        if (parsedDate != null) {
          birthdayFormatted = DateFormat('yyyy-MM-dd').format(parsedDate);
        }
      }

      final response = await _petService.updatePet(
        petId: petId.toString(),
        accountId: accountId,
        name: name.text.trim(),
        petType: species.text.trim(),
        birthday: birthdayFormatted,
        size: size.text.trim().isNotEmpty ? size.text.trim() : null,
        gender: gender.value,
      );

      if (response.success) {
        // Hiển thị thông báo thành công
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? 'Cập nhật thú cưng thành công'),
              backgroundColor: Colors.green,
            ),
          );

          // Trả về 'updated' để signal cho màn hình trước reload
          Navigator.of(context).pop('updated');
        }
      } else {
        throw Exception(response.message ?? 'Cập nhật thú cưng thất bại');
      }
    } catch (e) {
      logger.d('[PetFormScreen] Update pet error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.pet != null;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE8F5E8), // Light green
            Color(0xFFF3E5F5), // Light purple
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          title: Text(
            isEdit ? 'Cập nhật thú cưng' : 'Thêm thú cưng mới',
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Avatar section
              Center(
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF81C784), Color(0xFF4CAF50)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.3),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.transparent,
                        child: Icon(Icons.pets, size: 40, color: Colors.white),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFA726),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.3),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: () {},
                          icon: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                          ),
                          iconSize: 20,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Form fields
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _field('Tên thú cưng', controller: name, icon: Icons.pets),
                    const SizedBox(height: 16),
                    _field(
                      'Ngày sinh',
                      controller: dob,
                      icon: Icons.calendar_today,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                          initialDate: DateTime.now(),
                        );
                        if (picked != null) {
                          dob.text = DateFormat('dd/MM/yyyy').format(picked);
                          setState(() {});
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _field(
                      'Loại thú',
                      controller: species,
                      icon: Icons.category,
                    ),
                    const SizedBox(height: 16),
                    _field(
                      'Kích thước',
                      controller: size,
                      icon: Icons.aspect_ratio,
                    ),
                    const SizedBox(height: 16),
                    ValueListenableBuilder(
                      valueListenable: gender,
                      builder: (_, g, __) => Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonFormField<String>(
                          value: g,
                          decoration: InputDecoration(
                            labelText: 'Giới tính',
                            prefixIcon: Icon(
                              g == 'Đực' ? Icons.male : Icons.female,
                              color: g == 'Đực' ? Colors.blue : Colors.pink,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          items: const ['Đực', 'Cái']
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Row(
                                    children: [
                                      Icon(
                                        e == 'Đực' ? Icons.male : Icons.female,
                                        color: e == 'Đực'
                                            ? Colors.blue
                                            : Colors.pink,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(e),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => gender.value = v!,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Submit button
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF81C784), Color(0xFF4CAF50)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          if (widget.pet != null) {
                            // Edit mode - gọi API update
                            _updatePet();
                          } else {
                            // Create mode - gọi API create
                            _createPet();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          isEdit ? 'Lưu thay đổi' : 'Tạo mới',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label, {
    TextEditingController? controller,
    int maxLines = 1,
    VoidCallback? onTap,
    IconData? icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        readOnly: onTap != null,
        onTap: onTap,
        validator: (v) =>
            (v == null || v.isEmpty) ? 'Vui lòng nhập $label' : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null
              ? Icon(icon, color: Colors.grey.shade600)
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}

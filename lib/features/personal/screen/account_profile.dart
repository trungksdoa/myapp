import 'package:flutter/material.dart';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:myapp/features/personal/interface/user.dart';
import 'package:myapp/route/navigate_helper.dart';
import 'package:myapp/shared/widgets/common/custom_text_field.dart';
import 'package:myapp/shared/widgets/common/custom_elevated_button.dart';
import 'package:myapp/shared/model/account.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/features/personal/interface/user.dart';
import 'package:myapp/features/family/service/image_upload_service.dart';

class AccountProfileBodyWidget extends StatefulWidget {
  const AccountProfileBodyWidget({super.key});

  @override
  State<AccountProfileBodyWidget> createState() =>
      _AccountProfileBodyWidgetState();
}

class _AccountProfileBodyWidgetState extends State<AccountProfileBodyWidget> {
  final String userId = AuthService().userId ?? "";

  final AuthService _authService = AuthService();
  final ImageUploadService _imageUploadService = ImageUploadService();
  final ImagePicker _picker = ImagePicker();
  File? _avatarFile;
  bool _isUploadingImage = false;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _birthdateController = TextEditingController();

  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAccountData();
  }

  Future<void> _loadAccountData() async {
    try {
      setState(() => _isLoading = true);

      _currentUser = await _authService.getCurrentUser();

      if (_currentUser != null) {
        print('Loaded user: $_currentUser');
        _nameController.text = _currentUser!.fullName ?? '';
        _emailController.text = _currentUser!.email ?? '';
        if (_currentUser!.dateOfBirth != null) {
          final dob = DateTime.parse(_currentUser!.dateOfBirth!);
          _birthdateController.text =
              '${dob.day.toString().padLeft(2, '0')}/${dob.month.toString().padLeft(2, '0')}/${dob.year}';
        }
      }
    } catch (e) {
      // Handle error - maybe show snackbar
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi tải dữ liệu: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ của tôi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar section
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: _avatarFile != null
                        ? FileImage(_avatarFile!) as ImageProvider
                        : (_currentUser?.imgUrl != null &&
                              _currentUser!.imgUrl!.isNotEmpty)
                        ? NetworkImage(_currentUser!.imgUrl!)
                        : const AssetImage('assets/images/user_avatar.jpg'),
                  ),
                  if (_isUploadingImage)
                    const SizedBox(
                      width: 100,
                      height: 100,
                      child: CircularProgressIndicator(),
                    ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _changeAvatar,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Loading indicator or form
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      // Name field
                      CustomTextField(
                        controller: _nameController,
                        labelText: 'Họ và tên',
                        hintText: 'Nhập họ và tên',
                      ),
                      const SizedBox(height: 16),

                      // Email field
                      CustomTextField(
                        controller: _emailController,
                        labelText: 'Email',
                        hintText: 'Nhập email',
                        readOnly: true, // Email usually not editable
                      ),
                      const SizedBox(height: 16),

                      // Birthdate field
                      GestureDetector(
                        onTap: _selectBirthDate,
                        child: AbsorbPointer(
                          child: CustomTextField(
                            controller: _birthdateController,
                            labelText: 'Ngày sinh',
                            hintText: 'Chọn ngày sinh',
                            suffixIcon: const Icon(Icons.calendar_today),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Save profile button
                      CustomElevatedButton.login(
                        text: 'Lưu thông tin',
                        onPressed: _saveProfile,
                      ),
                      const SizedBox(height: 16),

                      //Change password button
                      CustomElevatedButton.login(
                        text: 'Đổi mật khẩu',
                        onPressed: _navigateToChangePassword,
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  void _changeAvatar() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Chọn từ thư viện'),
              onTap: () async {
                Navigator.of(context).pop();
                final XFile? picked = await _picker.pickImage(
                  source: ImageSource.gallery,
                );
                if (picked != null) await _uploadAndSetAvatar(picked.path);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Chụp ảnh'),
              onTap: () async {
                Navigator.of(context).pop();
                final XFile? picked = await _picker.pickImage(
                  source: ImageSource.camera,
                );
                if (picked != null) await _uploadAndSetAvatar(picked.path);
              },
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Hủy'),
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _uploadAndSetAvatar(String filePath) async {
    setState(() {
      _avatarFile = File(filePath);
      _isUploadingImage = true;
    });

    try {
      final uploaded = await _imageUploadService.uploadImages([filePath]);
      if (uploaded.isNotEmpty) {
        final url = uploaded.first.secureUrl;
        if (_currentUser != null) {
          _currentUser = User(
            fullName: _currentUser!.fullName,
            email: _currentUser!.email,
            gender: _currentUser!.gender,
            dateOfBirth: _currentUser!.dateOfBirth,
            nationality: _currentUser!.nationality,
            permanentAddress: _currentUser!.permanentAddress,
            homeTown: _currentUser!.homeTown,
            imgUrl: url,
          );
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Tải ảnh lên thành công')));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Không thể tải ảnh lên')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi tải ảnh: $e')));
    } finally {
      if (mounted) {
        setState(() => _isUploadingImage = false);
      }
    }
  }

  void _selectBirthDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthdateController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_currentUser == null) return;

    try {
      // Parse birthdate
      DateTime? dob;
      if (_birthdateController.text.isNotEmpty) {
        final parts = _birthdateController.text.split('/');
        if (parts.length == 3) {
          dob = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        }
      }

      final profileData = {
        'fullName': _nameController.text.trim(),
        'dateOfBirth': dob?.toIso8601String(),
        // Add other fields if available, for now set to null or default
        'gender': null,
        'nationality': null,
        'permanentAddress': null,
        'homeTown': null,
        'issuedDate': null,
        'issuedBy': null,
        'imgUrl': _currentUser?.imgUrl,
        'status': true,
      };

      await _authService.updateProfile(profileData);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cập nhật thành công!')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi cập nhật: $e')));
    }
  }

  void _navigateToChangePassword() {
    NavigateHelper.goToChangePassword(context);
    // Navigate to change password screen
  }
}

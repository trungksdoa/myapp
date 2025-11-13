// lib/features/family/screen/group_create.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/features/family/service/group_service.dart';
import 'package:myapp/features/family/interface/group_interface.dart';

class GroupCreate extends StatefulWidget {
  const GroupCreate({super.key});

  @override
  State<GroupCreate> createState() => _GroupCreateState();
}

class _GroupCreateState extends State<GroupCreate> {
  final TextEditingController groupNameController = TextEditingController();
  final GroupService _groupService = GroupService();
  final ImagePicker picker = ImagePicker();
  final AuthService _authService = AuthService();

  String get userId => _authService.userId!;
  File? groupImage;
  bool _isCreating = false;
  List<TextEditingController> memberControllers = [
    TextEditingController(),
  ]; // Start with one empty input

  @override
  void dispose() {
    groupNameController.dispose();
    for (var controller in memberControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> pickGroupImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          groupImage = File(image.path);
        });
      }
    } catch (e) {
      _showSnackBar('Lỗi khi chọn ảnh: $e', isError: true);
    }
  }

  Future<void> createGroup() async {
    // Validation
    if (groupNameController.text.trim().isEmpty) {
      _showSnackBar('Vui lòng nhập tên nhóm', isError: true);
      return;
    }

    // Collect member IDs from all controllers
    final memberIds = memberControllers
        .map((controller) => controller.text.trim())
        .where((id) => id.isNotEmpty)
        .toList();

    if (memberIds.isEmpty) {
      _showSnackBar('Vui lòng nhập ít nhất 1 ID thành viên', isError: true);
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      final request = GroupCreateRequest(
        name: groupNameController.text.trim(),
        imagePath: groupImage?.path,
        memberIds: memberIds,
        requesterId: userId,
      );

      final response = await _groupService.createGroup(request);

      if (response.success) {
        _showSnackBar(response.message ?? 'Tạo nhóm thành công!');

        // Return to previous screen
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            Navigator.pop(context, response.data);
          }
        });
      } else {
        _showSnackBar(response.message ?? 'Tạo nhóm thất bại', isError: true);
      }
    } catch (e) {
      _showSnackBar('Lỗi: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  void _addMemberInput() {
    setState(() {
      memberControllers.add(TextEditingController());
    });
  }

  void _removeMemberInput(int index) {
    if (memberControllers.length > 1) {
      setState(() {
        memberControllers[index].dispose();
        memberControllers.removeAt(index);
      });
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo nhóm mới'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        actions: [
          TextButton(
            onPressed: _isCreating ? null : createGroup,
            child: _isCreating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Tạo',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Group image picker
            Center(
              child: GestureDetector(
                onTap: _isCreating ? null : pickGroupImage,
                child: Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.shade200,
                        image: groupImage != null
                            ? DecorationImage(
                                image: FileImage(groupImage!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: groupImage == null
                          ? Icon(
                              Icons.group,
                              size: 48,
                              color: Colors.grey.shade400,
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.teal,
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
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Group name input
            TextField(
              controller: groupNameController,
              enabled: !_isCreating,
              decoration: InputDecoration(
                labelText: 'Tên nhóm',
                hintText: 'VD: Gia đình yêu thú cưng',
                prefixIcon: const Icon(Icons.edit),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Members section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Thành viên',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: _isCreating ? null : _addMemberInput,
                  icon: const Icon(Icons.add_circle, color: Colors.teal),
                  tooltip: 'Thêm thành viên',
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Member inputs list
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: memberControllers.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: memberControllers[index],
                          enabled: !_isCreating,
                          decoration: InputDecoration(
                            labelText: 'ID thành viên ${index + 1}',
                            hintText: 'VD: user1',
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Colors.teal,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (memberControllers.length > 1)
                        IconButton(
                          onPressed: _isCreating
                              ? null
                              : () => _removeMemberInput(index),
                          icon: const Icon(
                            Icons.remove_circle,
                            color: Colors.red,
                          ),
                          tooltip: 'Xóa thành viên',
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

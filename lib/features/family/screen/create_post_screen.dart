// lib/features/family/screen/create_post_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:myapp/features/family/service/blog_service.dart';
import 'package:myapp/features/family/interface/blog_interface.dart';
import 'package:myapp/shared/model/pet.dart';
import 'package:myapp/features/personal/service/pet_service.dart';

class CreatePostScreen extends StatefulWidget {
  final int groupId;
  final String accountId; // 🆕 Add sender account ID
  const CreatePostScreen({
    super.key,
    required this.groupId,
    required this.accountId,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _contentController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final BlogService _blogService = BlogService();
  final PetService _petService = PetService();

  final List<File> _selectedImages = [];
  final List<PetReference> _selectedPets =
      []; // Thay đổi từ Pet? thành List<PetReference>
  bool _isPosting = false;
  bool _showPetSelector = false;

  List<Pet> _pets = [];
  bool _isLoadingPets = true;
  String? _petsError;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    _loadPets();
  }

  @override
  void dispose() {
    _contentController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> pickedImages = await _picker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedImages.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(pickedImages.map((xFile) => File(xFile.path)));
        });
      }
    } catch (e) {
      _showSnackBar('Lỗi khi chọn ảnh: $e', isError: true);
    }
  }

  Future<void> _takePicture() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (photo != null) {
        setState(() {
          _selectedImages.add(File(photo.path));
        });
      }
    } catch (e) {
      _showSnackBar('Lỗi khi chụp ảnh: $e', isError: true);
    }
  }

  Future<void> _loadPets() async {
    try {
      setState(() {
        _isLoadingPets = true;
        _petsError = null;
      });

      final response = await _petService.getUserPets(
        accountId: widget.accountId,
      );

      if (response.success && response.data != null) {
        setState(() {
          _pets = response.data!;
          _isLoadingPets = false;
        });
      } else {
        setState(() {
          _pets = [];
          _isLoadingPets = false;
          _petsError = response.message ?? 'Không thể tải danh sách thú cưng';
        });
      }
    } catch (e) {
      setState(() {
        _pets = [];
        _isLoadingPets = false;
        _petsError = 'Không thể tải danh sách thú cưng: $e';
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _createPost() async {
    if (_contentController.text.trim().isEmpty) {
      _showSnackBar('Vui lòng nhập nội dung bài viết', isError: true);
      return;
    }

    setState(() {
      _isPosting = true;
    });

    try {
      final request = BlogCreateRequest(
        description: _contentController.text.trim(),
        imagePaths: _selectedImages.map((file) => file.path).toList(),
        groupId: widget.groupId,
        petReferences: _selectedPets, // Sử dụng _selectedPets thay vì petId
        senderAccountId: widget.accountId,
      );

      final response = await _blogService.createBlog(request);

      if (response.success && mounted) {
        _showSnackBar(response.message ?? 'Đăng bài thành công!');
        Navigator.pop(context, response.data);
      } else {
        _showSnackBar(response.message ?? 'Đăng bài thất bại', isError: true);
      }
    } catch (e) {
      _showSnackBar('Lỗi: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isPosting = false;
        });
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Thêm ảnh',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageSourceOption(
                  icon: Icons.camera_alt,
                  label: 'Chụp ảnh',
                  onTap: () {
                    Navigator.pop(context);
                    _takePicture();
                  },
                ),
                _buildImageSourceOption(
                  icon: Icons.photo_library,
                  label: 'Thư viện',
                  onTap: () {
                    Navigator.pop(context);
                    _pickImages();
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.teal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, size: 30, color: Colors.teal),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Tạo bài viết mới',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        actions: [
          TextButton(
            onPressed: _isPosting ? null : _createPost,
            child: _isPosting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Đăng',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User avatar and text input
              _buildUserSection(),

              const SizedBox(height: 16),

              // Content input
              _buildContentInput(),

              const SizedBox(height: 20),

              // Selected pets display
              if (_selectedPets.isNotEmpty) _buildSelectedPetsSection(),

              // Pet selector
              if (_showPetSelector) _buildPetSelector(),

              const SizedBox(height: 16),

              // Selected images
              if (_selectedImages.isNotEmpty) _buildSelectedImages(),

              const SizedBox(height: 20),

              // Action buttons
              _buildActionButtons(),

              const SizedBox(height: 100), // Space for bottom padding
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserSection() {
    return Row(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: Colors.teal.withValues(alpha: 0.1),
          child: const Icon(Icons.person, color: Colors.teal, size: 30),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bạn',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Đang chia sẻ với nhóm',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContentInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _contentController,
        maxLines: null,
        minLines: 6,
        enabled: !_isPosting,
        decoration: InputDecoration(
          hintText:
              'Hôm nay thú cưng của bạn thế nào? Chia sẻ những khoảnh khắc đáng yêu nhé...',
          hintStyle: TextStyle(
            color: Colors.grey[400],
            fontSize: 16,
            height: 1.4,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(20),
        ),
        style: const TextStyle(fontSize: 16, height: 1.5),
        textInputAction: TextInputAction.newline,
      ),
    );
  }

  Widget _buildSelectedPetsSection() {
    if (_selectedPets.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thú cưng được gắn thẻ:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _selectedPets
                .map(
                  (pet) => Chip(
                    label: Text(pet.petName),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => _removePet(pet),
                    backgroundColor: Colors.white,
                    labelStyle: const TextStyle(color: Colors.teal),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  void _selectPet(PetReference pet) {
    setState(() {
      if (_selectedPets.contains(pet)) {
        _selectedPets.remove(pet);
      } else {
        _selectedPets.add(pet);
      }
    });
  }

  void _removePet(PetReference pet) {
    setState(() {
      _selectedPets.remove(pet);
    });
  }

  Widget _buildPetSelector() {
    if (_isLoadingPets) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Center(
          child: Column(
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 8),
              Text('Đang tải danh sách thú cưng...'),
            ],
          ),
        ),
      );
    }

    if (_petsError != null) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 8),
              Text(_petsError!),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _loadPets,
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    if (_pets.isEmpty) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(Icons.pets_outlined, size: 48, color: Colors.grey),
              SizedBox(height: 8),
              Text('Không có thú cưng nào'),
            ],
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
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
              const Text(
                'Chọn thú cưng',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _showPetSelector = false;
                  });
                },
                icon: const Icon(Icons.close),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _pets.length,
              itemBuilder: (context, index) {
                final pet = _pets[index];
                return GestureDetector(
                  onTap: () {
                    final petRef = PetReference(
                      petId: pet.petId.toString(),
                      petName: pet.petNameNullable ?? 'N/A',
                    );
                    _selectPet(petRef);
                  },
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color:
                          _selectedPets.any(
                            (selected) =>
                                selected.petId == pet.petId.toString(),
                          )
                          ? Colors.teal.withValues(alpha: 0.2)
                          : Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            _selectedPets.any(
                              (selected) =>
                                  selected.petId == pet.petId.toString(),
                            )
                            ? Colors.teal
                            : Colors.grey.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundImage:
                              pet.petImageNullable != null &&
                                  pet.petImageNullable!.isNotEmpty
                              ? (pet.petImageNullable!.startsWith('http')
                                    ? NetworkImage(pet.petImageNullable!)
                                    : AssetImage(pet.petImageNullable!))
                              : null,
                          child:
                              (pet.petImageNullable == null ||
                                  pet.petImageNullable!.isEmpty)
                              ? const Icon(Icons.pets, color: Colors.teal)
                              : null,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          pet.petNameNullable ?? 'N/A',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color:
                                _selectedPets.any(
                                  (selected) =>
                                      selected.petId == pet.petId.toString(),
                                )
                                ? Colors.teal
                                : null,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (_selectedPets.any(
                          (selected) => selected.petId == pet.petId.toString(),
                        ))
                          const Icon(
                            Icons.check_circle,
                            color: Colors.teal,
                            size: 16,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedImages() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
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
              Text(
                'Ảnh đã chọn (${_selectedImages.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedImages.clear();
                  });
                },
                child: const Text(
                  'Xóa tất cả',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _selectedImages.length,
            itemBuilder: (context, index) {
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      _selectedImages[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _removeImage(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isPosting ? null : _showImageSourceDialog,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('Thêm ảnh'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.withValues(alpha: 0.1),
                    foregroundColor: Colors.teal,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isPosting
                      ? null
                      : () {
                          setState(() {
                            _showPetSelector = !_showPetSelector;
                          });
                        },
                  icon: Icon(
                    Icons.pets,
                    color: _selectedPets.isNotEmpty ? Colors.teal : null,
                  ),
                  label: Text(
                    _selectedPets.isNotEmpty
                        ? 'Đã chọn ${_selectedPets.length} pet${_selectedPets.length > 1 ? 's' : ''}'
                        : 'Chọn thú cưng',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedPets.isNotEmpty
                        ? Colors.teal.withValues(alpha: 0.1)
                        : Colors.grey.withValues(alpha: 0.1),
                    foregroundColor: _selectedPets.isNotEmpty
                        ? Colors.teal
                        : Colors.grey[600],
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

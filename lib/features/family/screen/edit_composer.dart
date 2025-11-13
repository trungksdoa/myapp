// lib/features/family/screen/edit_composer.dart

// import 'dart:io';
import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
import 'package:myapp/features/family/service/blog_service.dart';
import 'package:myapp/features/family/interface/blog_interface.dart';
import 'package:myapp/shared/model/blog.dart';

class EditComposer extends StatefulWidget {
  final Blog blog;

  const EditComposer({super.key, required this.blog});

  @override
  State<EditComposer> createState() => _EditComposerState();
}

class _EditComposerState extends State<EditComposer>
    with SingleTickerProviderStateMixin {
  final TextEditingController contentController = TextEditingController();
  // final ImagePicker picker = ImagePicker();
  final BlogService _blogService = BlogService();

  // Existing images from blog (parsed from imgUrls)
  // List<String> existingImageUrls = [];
  // Since imgUrls is string, can't delete specific existing images
  // List<int> deletedFileIds = [];

  // New images to upload
  // List<File> newImages = [];

  bool _isUpdating = false;
  final bool _hasChanges = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // contentController.text = widget.blog.description;
    // existingImages =
    //     widget.blog.files?.where((file) => file.fileUrl != null).toList() ?? [];

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    // Listen to content changes
    contentController.addListener(_onContentChanged);
  }

  void _onContentChanged() {
    // final hasContentChanged = contentController.text != widget.blog.description;
    // final hasImageChanges = newImages.isNotEmpty || deletedFileIds.isNotEmpty;

    // setState(() {
    //   _hasChanges = hasContentChanged || hasImageChanges;
    // });
  }

  @override
  void dispose() {
    contentController.removeListener(_onContentChanged);
    contentController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // Future<void> pickNewImages() async {
  //   try {
  //     final List<XFile> images = await picker.pickMultiImage(
  //       maxWidth: 800,
  //       maxHeight: 800,
  //       imageQuality: 85,
  //     );

  //     if (images.isNotEmpty) {
  //       setState(() {
  //         newImages.addAll(images.map((xFile) => File(xFile.path)));
  //       });
  //     }
  //   } catch (e) {
  //     _showSnackBar('Lỗi khi chọn ảnh: $e', isError: true);
  //   }
  // }

  // void removeExistingImage(int index) {
  //   final file = existingImages[index];
  //   setState(() {
  //     deletedFileIds.add(file.fileId);
  //     existingImages.removeAt(index);
  //   });
  // }

  // void removeNewImage(int index) {
  //   setState(() {
  //     newImages.removeAt(index);
  //   });
  // }

  Future<void> updateBlog() async {
    // Validation
    if (contentController.text.trim().isEmpty) {
      _showSnackBar('Vui lòng nhập nội dung', isError: true);
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final request = BlogUpdateRequest(
        description: contentController.text.trim(),
        newImagePaths: [], // newImages.map((file) => file.path).toList(),
        deletedFileIds: [], // deletedFileIds,
        senderAccountId: widget.blog.accountId ?? '', // 🆕 Thêm account ID
      );

      final response = await _blogService.updateBlog(widget.blog.id, request);

      if (response.success) {
        _showSnackBar(response.message ?? 'Cập nhật thành công!');

        // Return updated blog
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            Navigator.pop(context, response.data);
          }
        });
      } else {
        _showSnackBar(response.message ?? 'Cập nhật thất bại', isError: true);
      }
    } catch (e) {
      _showSnackBar('Lỗi: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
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
        title: const Text('Chỉnh sửa bài viết'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        actions: [
          TextButton(
            onPressed: _isUpdating ? null : updateBlog,
            child: _isUpdating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Lưu',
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
            // Content editor
            TextField(
              controller: contentController,
              maxLines: null,
              minLines: 5,
              enabled: !_isUpdating,
              decoration: InputDecoration(
                hintText: 'Nội dung bài viết...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 20),

            // // Existing images section
            // if (existingImages.isNotEmpty) ...[
            //   Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       const Text(
            //         'Ảnh hiện tại',
            //         style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            //       ),
            //       if (deletedFileIds.isNotEmpty)
            //         Text(
            //           '${deletedFileIds.length} ảnh sẽ bị xóa',
            //           style: TextStyle(
            //             fontSize: 12,
            //             color: Colors.red.shade600,
            //           ),
            //         ),
            //     ],
            //   ),
            //   const SizedBox(height: 12),
            //   _buildExistingImagesGrid(),
            //   const SizedBox(height: 20),
            // ],

            // // New images section
            // if (newImages.isNotEmpty) ...[
            //   Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       const Text(
            //         'Ảnh mới',
            //         style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            //       ),
            //       Text(
            //         '${newImages.length} ảnh mới',
            //         style: const TextStyle(fontSize: 12, color: Colors.teal),
            //       ),
            //     ],
            //   ),
            //   const SizedBox(height: 12),
            //   _buildNewImagesGrid(),
            //   const SizedBox(height: 20),
            // ],

            // // Add photo button
            // OutlinedButton.icon(
            //   onPressed: _isUpdating ? null : pickNewImages,
            //   icon: const Icon(Icons.add_photo_alternate),
            //   label: const Text('Thêm ảnh mới'),
            //   style: OutlinedButton.styleFrom(
            //     minimumSize: const Size(double.infinity, 48),
            //     side: const BorderSide(color: Colors.teal),
            //     foregroundColor: Colors.teal,
            //   ),
            // ),

            // const SizedBox(height: 20),

            // Summary card
            _buildSummaryCard(),
          ],
        ),
      ),
    );
  }

  // Widget _buildExistingImagesGrid() {
  //   return GridView.builder(
  //     shrinkWrap: true,
  //     physics: const NeverScrollableScrollPhysics(),
  //     gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //       crossAxisCount: 3,
  //       crossAxisSpacing: 8,
  //       mainAxisSpacing: 8,
  //     ),
  //     itemCount: existingImages.length,
  //     itemBuilder: (context, index) {
  //       final image = existingImages[index];
  //       final isMarkedForDeletion = deletedFileIds.contains(image.fileId);

  //       return Stack(
  //         fit: StackFit.expand,
  //         children: [
  //           ClipRRect(
  //             borderRadius: BorderRadius.circular(8),
  //             child: ColorFiltered(
  //               colorFilter: isMarkedForDeletion
  //                   ? ColorFilter.mode(
  //                       Colors.black.withValues(alpha: 0.5),
  //                       BlendMode.darken,
  //                     )
  //                   : const ColorFilter.mode(
  //                       Colors.transparent,
  //                       BlendMode.multiply,
  //                     ),
  //               child: Image.network(
  //                 image.fileUrl!,
  //                 fit: BoxFit.cover,
  //                 errorBuilder: (context, error, stackTrace) {
  //                   return Container(
  //                     color: Colors.grey.shade300,
  //                     child: const Icon(Icons.broken_image, size: 40),
  //                   );
  //                 },
  //               ),
  //             ),
  //           ),
  //           // Delete overlay
  //           Positioned(
  //             top: 4,
  //             right: 4,
  //             child: GestureDetector(
  //               onTap: () {
  //                 if (isMarkedForDeletion) {
  //                   // Undo delete
  //                   setState(() {
  //                     deletedFileIds.remove(image.fileId);
  //                     existingImages.insert(index, image);
  //                   });
  //                 } else {
  //                   removeExistingImage(index);
  //                 }
  //               },
  //               child: Container(
  //                 padding: const EdgeInsets.all(6),
  //                 decoration: BoxDecoration(
  //                   color: isMarkedForDeletion ? Colors.orange : Colors.red,
  //                   shape: BoxShape.circle,
  //                 ),
  //                 child: Icon(
  //                   isMarkedForDeletion ? Icons.undo : Icons.close,
  //                   color: Colors.white,
  //                   size: 16,
  //                 ),
  //               ),
  //             ),
  //           ),
  //           if (isMarkedForDeletion)
  //             Center(
  //               child: Container(
  //                 padding: const EdgeInsets.symmetric(
  //                   horizontal: 8,
  //                   vertical: 4,
  //                 ),
  //                 decoration: BoxDecoration(
  //                   color: Colors.red,
  //                   borderRadius: BorderRadius.circular(4),
  //                 ),
  //                 child: const Text(
  //                   'Sẽ xóa',
  //                   style: TextStyle(
  //                     color: Colors.white,
  //                     fontSize: 10,
  //                     fontWeight: FontWeight.bold,
  //                   ),
  //                 ),
  //               ),
  //             ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // Widget _buildNewImagesGrid() {
  //   return GridView.builder(
  //     shrinkWrap: true,
  //     physics: const NeverScrollableScrollPhysics(),
  //     gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //       crossAxisCount: 3,
  //       crossAxisSpacing: 8,
  //       mainAxisSpacing: 8,
  //     ),
  //     itemCount: newImages.length,
  //     itemBuilder: (context, index) {
  //       return Stack(
  //         fit: StackFit.expand,
  //         children: [
  //         ClipRRect(
  //           borderRadius: BorderRadius.circular(8),
  //           child: Image.file(newImages[index], fit: BoxFit.cover),
  //         ),
  //         // New badge
  //         Positioned(
  //           top: 4,
  //           left: 4,
  //           child: Container(
  //             padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
  //             decoration: BoxDecoration(
  //               color: Colors.teal,
  //               borderRadius: BorderRadius.circular(4),
  //             ),
  //             child: const Text(
  //               'MỚI',
  //               style: TextStyle(
  //                 color: Colors.white,
  //                 fontSize: 10,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //         ),
  //         // Delete button
  //         Positioned(
  //           top: 4,
  //           right: 4,
  //           child: GestureDetector(
  //             onTap: () => removeNewImage(index),
  //             child: Container(
  //               padding: const EdgeInsets.all(6),
  //               decoration: const BoxDecoration(
  //                 color: Colors.red,
  //                 shape: BoxShape.circle,
  //             ),
  //             child: const Icon(Icons.close, color: Colors.white, size: 16),
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  //   }
  // }

  Widget _buildSummaryCard() {
    // final totalImages =
    //     existingImages.length + newImages.length - deletedFileIds.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                'Tóm tắt thay đổi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // _buildSummaryRow(Icons.image, 'Tổng số ảnh', '$totalImages'),
          // if (newImages.isNotEmpty)
          //   _buildSummaryRow(
          //     Icons.add_circle,
          //     'Ảnh mới thêm',
          //     '${newImages.length}',
          //   ),
          // if (deletedFileIds.isNotEmpty)
          //   _buildSummaryRow(
          //     Icons.delete,
          //     'Ảnh đã xóa',
          //     '${deletedFileIds.length}',
          //     isDelete: true,
          //   ),
        ],
      ),
    );
  }

  // Widget _buildSummaryRow(
  //   IconData icon,
  //   String label,
  //   String value, {
  //   bool isDelete = false,
  // }) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 8),
  //     child: Row(
  //       children: [
  //         Icon(
  //           icon,
  //           size: 16,
  //           color: isDelete ? Colors.red : Colors.grey.shade600,
  //         ),
  //         const SizedBox(width: 8),
  //         Expanded(
  //           child: Text(
  //             label,
  //             style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
  //           ),
  //         ),
  //         Text(
  //           value,
  //           style: TextStyle(
  //             fontSize: 13,
  //             fontWeight: FontWeight.bold,
  //             color: isDelete ? Colors.red : Colors.blue.shade700,
  //           ),
  //         ),
  //       ],
  //     );
  // }
}

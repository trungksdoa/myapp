// lib/features/family/interface/blog_interface.dart

import 'package:myapp/shared/model/blog.dart';

/// Reference đến pet trong blog
class PetReference {
  final String petId;
  final String petName;

  PetReference({required this.petId, required this.petName});

  Map<String, dynamic> toJson() {
    return {'petId': petId, 'petName': petName};
  }

  factory PetReference.fromJson(Map<String, dynamic> json) {
    return PetReference(
      petId: json['petId'] as String,
      petName: json['petName'] as String,
    );
  }
}

/// Request để tạo blog mới
class BlogCreateRequest {
  final String description;
  final List<String> imagePaths; // Đường dẫn local files
  final int? groupId;
  final List<PetReference>
  petReferences; // Thay đổi từ petId thành petReferences
  final String senderAccountId;

  BlogCreateRequest({
    required this.description,
    required this.imagePaths,
    this.groupId,
    required this.petReferences, // Required thay vì optional
    required this.senderAccountId,
  });
}

/// Request để update blog
class BlogUpdateRequest {
  final String description;
  final List<String> newImagePaths; // Images mới cần upload
  final List<int> deletedFileIds; // FileIds cần xóa
  final String senderAccountId; // 🆕 Thêm account ID

  BlogUpdateRequest({
    required this.description,
    required this.newImagePaths,
    required this.deletedFileIds,
    required this.senderAccountId,
  });
}

/// Response wrapper
class BlogResponse {
  final bool success;
  final Blog? data;
  final String? message;

  BlogResponse({required this.success, this.data, this.message});
}

/// Interface cho Blog Service
abstract class IBlogService {
  Future<void> initialize();

  /// Lấy blogs của group
  Future<List<Blog>> getBlogsByGroup(int groupId);

  /// Tạo blog mới
  Future<BlogResponse> createBlog(BlogCreateRequest request);

  /// Update blog
  Future<BlogResponse> updateBlog(int blogId, BlogUpdateRequest request);

  /// Xóa blog
  Future<bool> deleteBlog(int blogId, String senderAccountId);
}

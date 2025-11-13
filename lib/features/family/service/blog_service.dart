// lib/features/family/service/blog_service.dart

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:myapp/features/family/interface/blog_interface.dart';
import 'package:myapp/features/family/service/image_upload_service.dart';
import 'package:myapp/shared/model/blog.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class BlogService implements IBlogService {
  static final BlogService _instance = BlogService._internal();
  factory BlogService() => _instance;
  BlogService._internal();

  late final DioClient _dioClient;
  static String get _baseUrl =>
      dotenv.env['BLOG_BASE_URL'] ?? 'https://blog.devnest.io.vn';
  bool _isInitialized = false;

  final AuthService _authService = AuthService();
  final ImageUploadService _imageUploadService = ImageUploadService();
  final logger = LoggerService.instance;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _authService.initialize();
      _dioClient = DioClient();
      _isInitialized = true;
    } catch (e) {
      logger.d('[BlogService] Initialize failed: $e');
      _isInitialized = true;
      rethrow;
    }
  }

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  @override
  Future<List<Blog>> getBlogsByGroup(int groupId) async {
    await _ensureInitialized();

    try {
      final response = await _dioClient.get(
        '/api/v1/groups/$groupId/blogs',
        customBaseUrl: _baseUrl,
      );

      // API returns either a raw list or a wrapper object { ..., data: [...] }
      final dynamic payload = response.data;

      List<dynamic>? list;
      if (payload is List) {
        list = payload;
      } else if (payload is Map && payload['data'] is List) {
        list = payload['data'] as List<dynamic>;
      }

      if (list == null) {
        logger.d('[BlogService] Unexpected response shape for getBlogsByGroup');
        return [];
      }

      return list
          .map((json) => Blog.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      logger.d('[BlogService] Get blogs failed: $e');
      return [];
    }
  }

  @override
  Future<BlogResponse> createBlog(BlogCreateRequest request) async {
    await _ensureInitialized();

    try {
      // Upload images nếu có
      List<String> imageUrls = [];
      if (request.imagePaths.isNotEmpty) {
        logger.d('[BlogService] Uploading images: ${request.imagePaths}');
        final uploadedImages = await _imageUploadService.uploadImages(
          request.imagePaths,
        );
        logger.d(
          '[BlogService] Upload result: ${uploadedImages.length} images',
        );
        if (uploadedImages.isNotEmpty) {
          imageUrls = uploadedImages.map((img) => img.secureUrl).toList();
          logger.d('[BlogService] Image URLs: $imageUrls');
        } else {
          logger.d('[BlogService] No images uploaded');
        }
      }

      // Build request data for JSON body
      final requestData = {
        'description': request.description,
        if (request.groupId != null) 'groupId': request.groupId,
        if (imageUrls.isNotEmpty) 'images': imageUrls,
        if (request.petReferences.isNotEmpty)
          'petReferences': request.petReferences
              .map((pet) => {'petId': pet.petId, 'petName': pet.petName})
              .toList(),
      };

      logger.d('[BlogService] Request data: $requestData');

      // Set headers and content type
      final options = Options(
        headers: {'X-Account-Id': request.senderAccountId},
        contentType: 'application/json',
      );

      logger.d('[BlogService] Sending request to create blog');
      final response = await _dioClient.post(
        '/api/v1/blogs',
        data: requestData,
        customBaseUrl: _baseUrl,
        options: options,
      );

      logger.d('[BlogService] Blog created successfully');
      return BlogResponse(
        success: true,
        data: null,
        message: 'Tạo bài viết thành công!',
      );
    } catch (e) {
      logger.d('[BlogService] Create error: $e');
      return BlogResponse(success: false, message: 'Lỗi: $e');
    }
  }

  @override
  Future<BlogResponse> updateBlog(int blogId, BlogUpdateRequest request) async {
    await _ensureInitialized();

    try {
      // Upload images mới
      List<String> newImageUrls = [];
      if (request.newImagePaths.isNotEmpty) {
        final uploadedImages = await _imageUploadService.uploadImages(
          request.newImagePaths,
        );
        newImageUrls = uploadedImages.map((img) => img.secureUrl).toList();
      }

      // Build requestData để match với backend schema
      final requestData = {
        'description': request.description,
        'images': [
          ...newImageUrls, // Images mới upload
        ],
        'petIds': request.deletedFileIds.map((id) {
          return {
            'petId': id,
            'petName': '', // Hoặc giá trị thích hợp nếu có
          };
        }).toList(),
      };

      final options = Options(
        headers: {'X-Account-Id': request.senderAccountId},
        contentType: 'application/json',
      );

      logger.d(
        '[BlogService] Updating blog $blogId with account ${request.senderAccountId}',
      );
      logger.d('[BlogService] Request data: $requestData');

      final response = await _dioClient.put(
        '/api/v1/blogs/$blogId',
        data: requestData,
        options: options,
        customBaseUrl: _baseUrl,
      );

      final blog = Blog.fromJson(response.data["data"] as Map<String, dynamic>);
      return BlogResponse(
        success: true,
        data: blog,
        message: 'Cập nhật thành công!',
      );
    } catch (e) {
      logger.d('[BlogService] Update error: $e');
      return BlogResponse(success: false, message: 'Lỗi: $e');
    }
  }

  @override
  Future<bool> deleteBlog(int blogId, String senderAccountId) async {
    await _ensureInitialized();
    final options = Options(
      headers: {'X-Account-Id': senderAccountId},
      contentType: 'application/json',
    );
    try {
      await _dioClient.delete(
        '/api/v1/blogs/$blogId',
        options: options,
        customBaseUrl: _baseUrl,
      );
      return true;
    } catch (e) {
      logger.d('[BlogService] Delete error: $e');
      return false;
    }
  }
}

// lib/features/family/service/group_service.dart

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:myapp/features/family/interface/group_interface.dart';
import 'package:myapp/features/family/service/image_upload_service.dart';
import 'package:myapp/shared/model/group.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GroupService implements IGroupService {
  static final GroupService _instance = GroupService._internal();
  factory GroupService() => _instance;
  GroupService._internal();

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
      logger.d('[GroupService] Initialize failed: $e');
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
  Future<GroupResponse> createGroup(GroupCreateRequest request) async {
    await _ensureInitialized();

    try {
      // Upload avatar nếu có
      String? imageUrl;
      if (request.imagePath != null) {
        logger.d('[GroupService] Uploading image: ${request.imagePath}');
        final uploadedImages = await _imageUploadService.uploadImages([
          request.imagePath!,
        ]);
        logger.d(
          '[GroupService] Upload result: ${uploadedImages.length} images',
        );
        if (uploadedImages.isNotEmpty) {
          logger.d(
            '[GroupService] First image secureUrl: ${uploadedImages.first.secureUrl}',
          );
          imageUrl = uploadedImages.first.secureUrl;
          logger.d('[GroupService] Assigned imageUrl: $imageUrl');
        } else {
          logger.d('[GroupService] No images uploaded');
        }
      }

      // Tạo group
      final requestData = FormData();

      // Add fields cho ModelAttribute binding
      requestData.fields.add(MapEntry('name', request.name));

      if (request.memberIds.isNotEmpty) {
        for (int i = 0; i < request.memberIds.length; i++) {
          requestData.fields.add(
            MapEntry('memberIds[$i]', request.memberIds[i]),
          );
        }
      }

      if (imageUrl != null) {
        logger.d('[GroupService] Adding imgUrl to form data: $imageUrl');
        requestData.fields.add(MapEntry('imgUrl', imageUrl));
      }

      final options = Options(headers: {'X-Account-Id': request.requesterId});

      final response = await _dioClient.post(
        '/api/v1/groups',
        data: requestData,
        options: options,
        customBaseUrl: _baseUrl,
      );

      final group = Group.fromJson(response.data as Map<String, dynamic>);
      return GroupResponse(
        success: true,
        data: group,
        message: 'Tạo nhóm thành công!',
      );
    } catch (e) {
      logger.d('[GroupService] Create error: $e');
      return GroupResponse(success: false, message: 'Lỗi: $e');
    }
  }

  @override
  Future<List<GroupMember>> getGroupMembers({
    int pageIndex = 1,
    int pageSize = 10,
    String? sortDirection,
    String? groupId = '',
  }) async {
    await _ensureInitialized();

    try {
      final queryParams = <String, dynamic>{
        'pageIndex': pageIndex,
        'pageSize': pageSize,
        'sortDirection': sortDirection,
      };

      final response = await _dioClient.get(
        '/api/v1/groups/$groupId/members',
        queryParameters: queryParams,
        customBaseUrl: _baseUrl,
      );

      logger.d('[GroupService] Raw members response: ${response.data}');

      final dynamic payload = response.data;
      List<dynamic>? list;

      if (payload is List) {
        list = payload;
      } else if (payload is Map && payload['data'] is List) {
        list = payload['data'] as List<dynamic>;
      }

      if (list == null) {
        logger.d(
          '[GroupService] Unexpected response shape for getGroupMembers',
        );
        return [];
      }

      return list
          .map((json) => GroupMember.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      logger.d('[GroupService] Get group members failed: $e');
      return [];
    }
  }

  @override
  Future<List<Group>> getUserGroups({
    int pageIndex = 1,
    int pageSize = 10,
    String? sortDirection,
    String? userId = '',
  }) async {
    await _ensureInitialized();

    try {
      final queryParams = <String, dynamic>{
        'pageIndex': pageIndex,
        'pageSize': pageSize,
        'sortDirection': sortDirection,
      };

      final options = Options(headers: {'X-Account-Id': userId});

      final response = await _dioClient.get(
        '/api/v1/groups',
        queryParameters: queryParams,
        options: options,
        customBaseUrl: _baseUrl,
      );

      logger.d('[GroupService] Raw response: ${response.data}');

      // API returns either a raw list or a wrapper object { ..., data: [...] }
      final dynamic payload = response.data;

      List<dynamic>? list;
      if (payload is List) {
        list = payload;
      } else if (payload is Map && payload['data'] is List) {
        list = payload['data'] as List<dynamic>;
      }

      if (list == null) {
        logger.d('[GroupService] Unexpected response shape for getUserGroups');
        return [];
      }

      return list
          .map((json) => Group.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      logger.d('[GroupService] Get groups failed: $e');
      return [];
    }
  }

  Future<bool> deleteGroup({
    required String groupId,
    required String userId,
  }) async {
    await _ensureInitialized();

    try {
      final options = Options(headers: {'X-Account-Id': userId});

      final response = await _dioClient.delete(
        '/api/Order/$groupId',
        options: options,
        customBaseUrl: _baseUrl,
      );

      logger.d('[GroupService] Delete group response: ${response.data}');
      return true;
    } catch (e) {
      logger.d('[GroupService] Delete group failed: $e');
      return false;
    }
  }
}

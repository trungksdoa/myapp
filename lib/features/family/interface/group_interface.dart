// lib/features/family/interface/group_interface.dart

import 'package:myapp/shared/model/group.dart';

/// Request tạo group
class GroupCreateRequest {
  final String name;
  final String? imagePath; // Avatar path
  final List<String> memberIds;
  final String requesterId;

  GroupCreateRequest({
    required this.name,
    this.imagePath,
    required this.memberIds,
    required this.requesterId,
  });
}

/// Response wrapper
class GroupResponse {
  final bool success;
  final Group? data;
  final String? message;

  GroupResponse({required this.success, this.data, this.message});
}

/// Interface cho Group Service
abstract class IGroupService {
  Future<void> initialize();

  /// Tạo group mới
  Future<GroupResponse> createGroup(GroupCreateRequest request);

  /// Lấy danh sách groups của user
  Future<List<Group>> getUserGroups();

  /// Lấy thông tin chi tiết của group
  Future<List<GroupMember>> getGroupMembers({
    int pageIndex = 1,
    int pageSize = 10,
    String? sortDirection,
    String? groupId = '',
  });
}

class GroupListResponse {}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/core/utils/device_size.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:myapp/route/navigate_helper.dart';
import 'package:myapp/service/notification_service.dart';
import 'package:myapp/shared/widgets/dialogs/custom_diaglog.dart';
import 'package:myapp/features/family/service/group_service.dart';
import 'package:myapp/shared/model/group.dart';
import 'package:permission_handler/permission_handler.dart';

class GroupSetting extends StatefulWidget {
  final String? groupId;
  final bool isAdmin;

  const GroupSetting({super.key, this.groupId, required this.isAdmin});

  @override
  State<GroupSetting> createState() => _GroupSettingState();
}

List<dynamic> listMenu = [
  {'icon': Icons.group, 'title': 'Danh sách thành viên', 'type': 'members'},
  {
    'icon': Icons.notifications,
    'title': 'Thông báo nhóm',
    'type': 'notifications',
  },
];

class _GroupSettingState extends State<GroupSetting> {
  final AuthService _authService = AuthService();
  final GroupService _groupService = GroupService();

  /// Get current user info
  String? get currentUserId => _authService.userId;
  Map<String, dynamic>? get userData => _authService.userData;

  List<GroupMember> members = [];
  bool isLoadingMembers = true;

  bool get _isGroupLeader {
    // Debug log to check values
    print('=== CHECKING GROUP LEADER ===');
    print('Current userId: "$currentUserId"');

    // Check if current user is group leader by checking if userId is in members
    final isLeader = members.any((member) => member.accountId == currentUserId);
    print('Members count: ${members.length}');
    print('Is userId in members: $isLeader');
    print('============================');

    return isLeader;
  }

  void checkNotificationPermission() async {
    var notiStatus = await Permission.notification.status;

    if (!notiStatus.isGranted) {
      await Permission.notification.request();
    }
  }

  @override
  void initState() {
    super.initState();
    _loadGroupMembers();
  }

  Future<void> _loadGroupMembers() async {
    if (widget.groupId == null) return;

    setState(() {
      isLoadingMembers = true;
    });

    try {
      final members = await _groupService.getGroupMembers(
        groupId: widget.groupId,
      );
      setState(() {
        this.members = members;
        isLoadingMembers = false;
      });
    } catch (e) {
      LoggerService.instance.d('Failed to load group members: $e');
      setState(() {
        isLoadingMembers = false;
      });
    }
  }

  void _navigateMembers() {
    NavigateHelper.goToSettingGroupMembers(
      context,
      widget.groupId!,
      widget.isAdmin,
    );
  }

  void _showDeleteGroupDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Xác nhận xóa nhóm'),
          content: const Text(
            'Bạn có chắc chắn muốn xóa nhóm này không? Tất cả dữ liệu nhóm sẽ bị mất và không thể khôi phục.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog

                // Show loading
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đang xóa nhóm...')),
                );

                try {
                  final success = await _groupService.deleteGroup(
                    groupId: widget.groupId!,
                    userId: currentUserId!,
                  );

                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Xóa nhóm thành công')),
                    );
                    // Navigate back
                    context.pop();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Không thể xóa nhóm. Vui lòng thử lại.'),
                      ),
                    );
                  }
                } catch (e) {
                  LoggerService.instance.d('Delete group error: $e');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Lỗi khi xóa nhóm. Vui lòng thử lại.'),
                    ),
                  );
                }
              },
              child: const Text(
                'Xóa nhóm',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Check if can navigate back
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final responsivePadding = DeviceSize.getResponsivePadding(screenWidth);
    final responsiveBorderRadius = DeviceSize.getResponsiveBorderRadius(
      screenWidth,
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 60.0,
            backgroundColor: Colors.white,
            elevation: 2,
            shadowColor: Colors.black26,
            leading: Padding(
              padding: EdgeInsets.all(responsivePadding),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.black,
                  size: 24,
                ),
                onPressed: () => context.pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(responsiveBorderRadius),
                  ),
                  elevation: 1,
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Cài đặt nhóm ${widget.groupId!}',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(color: Colors.white),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: responsivePadding * 2,
              vertical: responsivePadding,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),
                ...listMenu.map((item) {
                  return Container(
                    margin: EdgeInsets.only(bottom: responsivePadding),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        responsiveBorderRadius,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: Icon(
                        item['icon'] as IconData,
                        color: Colors.teal,
                      ),
                      title: Text(
                        item['title'] as String,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.grey,
                      ),
                      onTap: () {
                        if (item['type'] == 'members') {
                          _navigateMembers();
                        }

                        if (item['type'] == 'notifications') {
                          checkNotificationPermission();
                          NotificationService().showNotification(
                            title: 'Thông báo từ CareNest',
                            body: 'Bạn đã bật thông báo nhóm thành công!',
                          );
                        }
                      },
                    ),
                  );
                }),
                if (_isGroupLeader)
                  Container(
                    margin: EdgeInsets.only(bottom: responsivePadding),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        responsiveBorderRadius,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.edit, color: Colors.teal),
                      title: const Text(
                        'Chỉnh sửa thông tin nhóm',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.grey,
                      ),
                      onTap: () {
                        SnackBar snackBar = SnackBar(
                          content: Text(
                            'Chức năng đang phát triển. Vui lòng chờ cập nhật.',
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(snackBar);
                      },
                    ),
                  ),
                Container(
                  margin: EdgeInsets.only(bottom: responsivePadding),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(responsiveBorderRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.exit_to_app, color: Colors.red),
                    title: const Text(
                      'Rời nhóm',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.red,
                      ),
                    ),
                    onTap: () {
                      CustomDialog.showConfirm(
                        context,
                        title: 'Xác nhận rời nhóm',
                        content: 'Bạn có chắc chắn muốn rời nhóm không?',
                        buttonText: 'Rời nhóm',
                        iconData: Icons.exit_to_app,
                        onButtonPressed: () {
                          Navigator.of(context).pop();
                          context.pop();
                        },
                      );
                    },
                  ),
                ),
              ]),
            ),
          ),

          // Thêm SliverFillRemaining để đẩy nội dung xuống cuối
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsivePadding * 2,
                vertical: responsivePadding,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_isGroupLeader)
                    Container(
                      margin: EdgeInsets.only(bottom: responsivePadding),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          responsiveBorderRadius,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.delete, color: Colors.red),
                        title: const Text(
                          'Xóa nhóm',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.red,
                          ),
                        ),
                        onTap: () {
                          _showDeleteGroupDialog();
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/core/utils/device_size.dart';
import 'package:myapp/features/family/service/group_service.dart';
import 'package:myapp/shared/model/group.dart';
import 'package:myapp/shared/widgets/common/custom_card.dart';
import 'package:myapp/shared/widgets/common/custom_elevated_button.dart';
import 'package:myapp/shared/widgets/common/custom_text.dart';
import 'package:myapp/shared/widgets/common/app_spacing.dart';
import 'package:myapp/features/family/widgets/member_card_widget.dart';
import 'package:myapp/features/auth/service/auth_service.dart';

class GroupSettingMembers extends StatefulWidget {
  final String? groupId;
  final bool isAdmin;
  const GroupSettingMembers({super.key, this.groupId, required this.isAdmin});

  @override
  State<GroupSettingMembers> createState() => _GroupSettingMembersState();
}

// Mock data for members

class _GroupSettingMembersState extends State<GroupSettingMembers> {
  // Future<bool> isGroupAdmin = RoleManager.hasRole("BOSS");
  final GroupService groupService = GroupService();
  final AuthService _authService = AuthService();

  List<GroupMember> members = [];

  String get userId => _authService.userId!;

  @override
  void initState() {
    super.initState();
    _loadGroupMembers();
  }

  _loadGroupMembers() async {
    final members = await groupService.getGroupMembers(groupId: widget.groupId);
    setState(() {
      this.members = members;
    });
  }

  void _handleRemoveMember(GroupMember member) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: CustomText.subtitle(
            text: 'Xóa thành viên',
            color: Colors.red.shade700,
          ),
          content: CustomText.body(
            text:
                'Bạn có chắc chắn muốn xóa ${member.accountId} khỏi nhóm không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: CustomText.button(text: 'Hủy'),
            ),
            TextButton(
              onPressed: () {
                // TODO: Implement remove member
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã xóa thành viên')),
                );
              },
              child: CustomText.button(text: 'Xóa', color: Colors.red.shade700),
            ),
          ],
        );
      },
    );
  }

  void _handleMemberLongPress(GroupMember member) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.admin_panel_settings),
                title: CustomText.body(text: 'Chuyển quyền quản trị'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement transfer admin
                },
              ),
              ListTile(
                leading: const Icon(Icons.block),
                title: CustomText.body(text: 'Chặn thành viên'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement block member
                },
              ),
            ],
          ),
        );
      },
    );
  }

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
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: responsivePadding * 2,
              vertical: responsivePadding,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),

                // Info section
                Container(
                  margin: EdgeInsets.only(bottom: AppSpacing.lg),
                  child: CustomCard.service(
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.teal.shade700,
                          size: 20,
                        ),
                        AppSpacing.horizontal(12),
                        Expanded(
                          child: CustomText.body(
                            text:
                                'Nhấn giữ tên thành viên để xem thêm tùy chọn',
                            color: Colors.teal.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Members list
                ...members.map((member) {
                  return MemberCard(
                    member: member,
                    onRemovePressed: () => _handleRemoveMember(member),
                    onLongPress: () =>
                        widget.isAdmin ? _handleMemberLongPress(member) : null,
                    leaderId: userId,
                  );
                }),

                // Invite button - only show for group leader
                if (widget.isAdmin)
                  Container(
                    margin: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: CustomElevatedButton.primary(
                      text: 'Mời thêm thành viên',
                      onPressed: () {
                        // TODO: Implement invite member
                      },
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

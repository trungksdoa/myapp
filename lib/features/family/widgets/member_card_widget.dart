import 'package:flutter/material.dart';
import 'package:myapp/shared/model/group.dart';
import 'package:myapp/shared/widgets/common/app_spacing.dart';
import 'package:myapp/shared/widgets/common/custom_card.dart';
import 'package:myapp/shared/widgets/common/custom_text.dart';

class MemberCard extends StatelessWidget {
  final GroupMember member;
  final VoidCallback? onRemovePressed;
  final VoidCallback? onLongPress;
  final String leaderId;

  const MemberCard({
    super.key,
    required this.member,
    this.onRemovePressed,
    this.onLongPress,
    this.leaderId = '',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      child: CustomCard.blog(
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.teal.shade100,
            child: Icon(Icons.person, color: Colors.teal.shade700),
          ),
          title: Row(
            children: [
              Expanded(
                child: CustomText(
                  text: member.accountFullName ?? 'Unknown User',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (leaderId == member.accountId) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Leader',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                ),
              ],
            ],
          ),
          trailing: leaderId.isNotEmpty && leaderId != member.accountId
              ? TextButton(
                  onPressed: onRemovePressed,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(40, 40),
                    padding: const EdgeInsets.all(0),
                  ),
                  child: CustomText.button(text: 'Xoá', color: Colors.red),
                )
              : null,
          onLongPress: onLongPress,
        ),
      ),
    );
  }
}

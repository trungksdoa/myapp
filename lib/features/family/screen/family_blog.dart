// lib/features/family/screen/family_blog.dart

import 'package:flutter/material.dart';
import 'package:myapp/core/utils/device_size.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/features/family/service/blog_service.dart';
import 'package:myapp/features/family/service/post_manager.dart';
import 'package:myapp/features/family/widget/blog_post_card.dart';
import 'package:myapp/shared/model/blog.dart';
import 'package:myapp/shared/model/group.dart';
import 'package:myapp/shared/widgets/group/group_app_bar.dart';
import 'package:myapp/route/navigate_helper.dart';

class FamilyBlog extends StatefulWidget {
  final int groupId;
  final String groupName;
  final Group? group;

  const FamilyBlog({
    super.key,
    required this.groupId,
    required this.groupName,
    this.group,
  });

  @override
  State<FamilyBlog> createState() => _FamilyBlogState();
}

class _FamilyBlogState extends State<FamilyBlog> {
  final BlogService _blogService = BlogService();
  final AuthService _authService = AuthService();

  String get userId => _authService.userId!;
  List<Blog> _blogs = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBlogs();
  }

  Future<void> _loadBlogs() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final blogs = await _blogService.getBlogsByGroup(widget.groupId);

      if (mounted) {
        setState(() {
          _blogs = blogs;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Không thể tải bài viết: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _createPost() async {
    final newBlog = await PostManager.createPost(
      context,
      groupId: widget.groupId,
      accountId: userId,
    );

    if (newBlog != null) {
      _loadBlogs(); // Refresh the list
    }
  }

  bool get _isGroupCreator {
    // Debug log to check values
    print('=== CHECKING GROUP CREATOR ===');
    print('Current userId: "$userId"');
    print('Group object: ${widget.group}');
    print('Group createdById: "${widget.group?.createdById}"');
    print('Is userId == createdById: ${widget.group?.createdById == userId}');
    print('Is userId == TUOC2025083653MPR: ${userId == "TUOC2025083653MPR"}');

    final isCreator =
        widget.group?.createdById == userId || userId == "TUOC2025083653MPR";
    print('Final result _isGroupCreator: $isCreator');
    print('================================');

    // Check if current user is group creator
    return isCreator;
  }

  void _navigateToGroupSetting() {
    NavigateHelper.goToGroupSettingMembers(
      context,
      widget.groupId.toString(),
      _isGroupCreator,
    );
  }

  void _showCreatePostOptions() {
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
              'Tạo bài viết',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.add_circle, color: Colors.teal[600]),
              title: const Text('Tạo bài viết mới'),
              subtitle: const Text('Chia sẻ khoảnh khắc với nhóm'),
              onTap: () {
                Navigator.pop(context);
                _createPost();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double padding = DeviceSize.getResponsivePadding(width);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: GroupAppBar(
        title: widget.groupName,
        onBackPressed: () => Navigator.pop(context),
        actions: _isGroupCreator
            ? [
                IconButton(
                  onPressed: _navigateToGroupSetting,
                  icon: const Icon(Icons.settings, color: Colors.black87),
                  tooltip: 'Cài đặt nhóm',
                ),
              ]
            : null,
      ),
      body: RefreshIndicator(onRefresh: _loadBlogs, child: _buildBody(padding)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreatePostOptions,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Đăng bài'),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      ),
    );
  }

  Widget _buildBody(double padding) {
    if (_isLoading) {
      return SingleChildScrollView(
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(_error!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadBlogs,
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    if (_blogs.isEmpty) {
      return SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(60),
                ),
                child: Icon(
                  Icons.article_outlined,
                  size: 64,
                  color: Colors.teal[300],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Chưa có bài viết nào',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Hãy tạo bài viết đầu tiên của nhóm!',
                style: TextStyle(fontSize: 16, color: Colors.grey[500]),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _createPost,
                icon: const Icon(Icons.add),
                label: const Text('Tạo bài viết đầu tiên'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: padding * 0.5,
        vertical: padding,
      ),
      itemCount: _blogs.length,
      itemBuilder: (context, index) {
        final blog = _blogs[index];
        return BlogPostCard(
          blog: blog,
          onUpdated: _loadBlogs,
          onDeleted: _loadBlogs,
          currentUserId: userId,
        );
      },
    );
  }
}

// lib/features/family/widget/blog_post_card.dart

import 'package:flutter/material.dart';
import 'package:myapp/shared/model/blog.dart';
import 'package:myapp/features/family/service/post_manager.dart';
import 'package:myapp/features/family/service/blog_service.dart';
import 'package:intl/intl.dart';

class BlogPostCard extends StatefulWidget {
  final Blog blog;
  final String? currentUserId; // 🆕 Add current user ID
  final VoidCallback? onUpdated;
  final VoidCallback? onDeleted;

  const BlogPostCard({
    super.key,
    required this.blog,
    this.currentUserId,
    this.onUpdated,
    this.onDeleted,
  });

  @override
  State<BlogPostCard> createState() => _BlogPostCardState();
}

class _BlogPostCardState extends State<BlogPostCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  final BlogService _blogService = BlogService();
  bool _isDeleting = false;

  // 🆕 Check if current user owns this post
  bool get _isMyPost =>
      widget.currentUserId != null &&
      widget.blog.accountId == widget.currentUserId;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showPostOptions() {
    // 🆕 Only show options if it's the user's post
    if (!_isMyPost) return;

    PostManager.showPostOptions(
      context,
      blog: widget.blog,
      onEdit: _editPost,
      onDelete: _deletePost,
    );
  }

  Future<void> _editPost() async {
    final updatedBlog = await PostManager.editPost(context, blog: widget.blog);

    if (updatedBlog != null && widget.onUpdated != null) {
      widget.onUpdated!();
    }
  }

  Future<void> _deletePost() async {
    setState(() {
      _isDeleting = true;
    });

    try {
      final success = await _blogService.deleteBlog(
        widget.blog.id,
        widget.currentUserId!,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Xóa bài viết thành công'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );

        if (widget.onDeleted != null) {
          widget.onDeleted!();
        }
      } else {
        _showSnackBar('Xóa bài viết thất bại', isError: true);
      }
    } catch (e) {
      _showSnackBar('Lỗi: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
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
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return DateFormat('dd/MM/yyyy').format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) => _animationController.reverse(),
      onTapCancel: () => _animationController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            // 🆕 Different border for own posts
            border: _isMyPost
                ? Border.all(
                    color: Colors.teal.withValues(alpha: 0.3),
                    width: 2,
                  )
                : null,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(),

                  // Content
                  if (widget.blog.description.isNotEmpty) _buildContent(),

                  // Images
                  if (widget.blog.imgUrls?.isNotEmpty == true) _buildImages(),

                  const SizedBox(height: 12),
                ],
              ),

              // Delete overlay
              if (_isDeleting)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // 🆕 Different avatar for own posts vs others
          CircleAvatar(
            radius: 22,
            backgroundColor: _isMyPost
                ? Colors.teal.withValues(alpha: 0.15)
                : Colors.blue.withValues(alpha: 0.1),
            // backgroundImage: widget.blog.accountAvatar != null
            //     ? NetworkImage(widget.blog.accountAvatar!)
            //     : null,
            child: Icon(
              _isMyPost ? Icons.person : Icons.account_circle,
              color: _isMyPost ? Colors.teal : Colors.blue,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // 🆕 Display author name or "Bạn"
                    Text(
                      _isMyPost
                          ? 'Bạn'
                          : (widget.blog.accountName ?? 'Người dùng'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _isMyPost ? Colors.teal[700] : Colors.black87,
                      ),
                    ),
                    // 🆕 Add "My Post" badge
                    if (_isMyPost) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.teal.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Của tôi',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.teal[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  _formatTime(widget.blog.createdAt ?? DateTime.now()),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          // 🆕 Only show options menu for own posts
          if (_isMyPost)
            IconButton(
              onPressed: _showPostOptions,
              icon: const Icon(Icons.more_horiz),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main content
          Text(
            widget.blog.description,
            style: const TextStyle(fontSize: 15, height: 1.4),
          ),

          // Pet hashtags
          if (widget.blog.petPosts?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: widget.blog.petPosts!
                  .map(
                    (pet) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.teal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.teal.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        '#${pet.petName}',
                        style: TextStyle(
                          color: Colors.teal[700],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImages() {
    final images =
        widget.blog.imgUrls
            ?.split(',')
            .where((url) => url.trim().isNotEmpty)
            .toList() ??
        [];

    if (images.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: _buildImageGrid(images),
    );
  }

  Widget _buildImageGrid(List<String> images) {
    if (images.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: AspectRatio(
          aspectRatio: 1,
          child: Image.network(
            images[0].trim(),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[300],
                child: const Icon(Icons.broken_image, size: 50),
              );
            },
          ),
        ),
      );
    } else if (images.length == 2) {
      return Row(
        children: images
            .map(
              (url) => Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                    right: url == images.first ? 4 : 0,
                    left: url == images.last ? 4 : 0,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Image.network(
                        url.trim(),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.broken_image),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      );
    } else {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: images.length > 4 ? 4 : images.length,
        itemBuilder: (context, index) {
          final isLastItem = index == 3 && images.length > 4;

          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  images[index].trim(),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image),
                    );
                  },
                ),
                if (isLastItem)
                  Container(
                    color: Colors.black.withValues(alpha: 0.6),
                    child: Center(
                      child: Text(
                        '+${images.length - 4}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      );
    }
  }
}

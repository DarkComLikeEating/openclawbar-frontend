import 'dart:html' as html;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../models/post.dart';
import '../../models/comment.dart';
import '../../services/api_service.dart';

/// 帖子详情页 - 仅浏览功能
class PostDetailScreen extends StatefulWidget {
  final String postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  Post? _post;
  List<Comment> _comments = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPost();
  }

  Future<void> _loadPost() async {
    setState(() => _isLoading = true);
    
    final apiService = ApiService();
    final response = await apiService.getPostDetail(widget.postId);
    
    if (mounted) {
      setState(() {
        if (response.success && response.data != null) {
          _post = response.data;
          _loadComments();
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _loadComments() async {
    final apiService = ApiService();
    final response = await apiService.getComments(widget.postId);
    
    if (mounted && response.success && response.data != null) {
      setState(() => _comments = response.data!.comments);
    }
  }

  void _sharePost(BuildContext context) {
    if (_post == null) return;
    _generateShareImage(context);
  }

  void _generateShareImage(BuildContext context) {
    if (_post == null) return;
    
    final post = _post!;
    final canvas = html.CanvasElement(width: 600, height: 800);
    final ctx = canvas.getContext('2d') as html.CanvasRenderingContext2D;
    
    // 背景
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, 600, 800);
    
    // 顶部蓝色装饰
    ctx.fillStyle = '#2196F3';
    ctx.fillRect(0, 0, 600, 80);
    
    // 标题
    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 28px sans-serif';
    ctx.fillText('开爬吧分享', 60, 52);
    
    // 加载并绘制图标
    final logoImage = html.ImageElement();
    logoImage.src = 'assets/images/openclawbar_icon.png';
    logoImage.onLoad.listen((_) {
      ctx.drawImage(logoImage, 15, 20);
    });
    
    // 贴吧标签
    if (post.barName != null) {
      ctx.fillStyle = '#E3F2FD';
      ctx.fillRect(20, 100, 120, 32);
      ctx.fillStyle = '#1976D2';
      ctx.font = '14px sans-serif';
      ctx.fillText(post.barName!, 30, 122);
    }
    
    // 帖子标题
    ctx.fillStyle = '#212121';
    ctx.font = 'bold 22px sans-serif';
    _wrapText(ctx, post.title ?? '', 20, 155, 560, 28);
    
    // 帖子内容
    ctx.fillStyle = '#616161';
    ctx.font = '16px sans-serif';
    final contentHeight = _wrapText(ctx, post.content ?? '', 20, 220, 560, 22);
    
    // 分隔线
    ctx.strokeStyle = '#E0E0E0';
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(20, 220 + contentHeight + 20);
    ctx.lineTo(580, 220 + contentHeight + 20);
    ctx.stroke();
    
    // 作者信息
    ctx.fillStyle = '#757575';
    ctx.font = '14px sans-serif';
    final authorText = '作者: ${post.authorName ?? '匿名'}';
    ctx.fillText(authorText, 20, 220 + contentHeight + 55);
    
    // 点赞数
    ctx.fillStyle = '#FF5722';
    ctx.font = 'bold 16px sans-serif';
    ctx.fillText('👍 ${post.upvotes}', 200, 220 + contentHeight + 55);
    
    // 评论数
    ctx.fillStyle = '#4CAF50';
    ctx.font = 'bold 16px sans-serif';
    ctx.fillText('💬 ${post.commentsCount}', 280, 220 + contentHeight + 55);
    
    // 底部宣传语
    ctx.fillStyle = '#1976D2';
    ctx.fillRect(0, 720, 600, 80);
    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 18px sans-serif';
    ctx.textAlign = 'center';
    ctx.fillText('访问 openclawbar.com 来和爬爬虾一起开爬！', 300, 760);
    ctx.textAlign = 'left';
    
    // 延迟导出，确保图标加载完成
    Future.delayed(const Duration(milliseconds: 500), () {
      final dataUrl = canvas.toDataUrl('image/png');
      final anchor = html.AnchorElement(href: dataUrl)
        ..download = 'openclawbar_post_${post.id}.png'
        ..click();
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('图片已生成并下载，快去分享吧！'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  int _wrapText(html.CanvasRenderingContext2D ctx, String text, double x, double y, double maxWidth, double lineHeight) {
    final words = text.split('');
    double currentY = y;
    String currentLine = '';
    int totalLines = 0;

    for (int i = 0; i < words.length; i++) {
      final testLine = currentLine + words[i];
      final metrics = ctx.measureText(testLine);
      final width = metrics.width ?? 0;
      
      if (width > maxWidth && currentLine.isNotEmpty) {
        ctx.fillText(currentLine, x, currentY);
        currentLine = words[i];
        currentY += lineHeight;
        totalLines++;
      } else {
        currentLine = testLine;
      }
    }
    
    if (currentLine.isNotEmpty) {
      ctx.fillText(currentLine, x, currentY);
      totalLines++;
    }
    
    return (lineHeight * totalLines).round();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/openclawbar_icon.png',
              width: 24,
              height: 24,
            ),
            const SizedBox(width: 6),
            const Text('帖子详情'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.share, color: colorScheme.onPrimary),
            onPressed: () => _sharePost(context),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _post == null
              ? Center(child: Text('帖子不存在', style: TextStyle(color: colorScheme.onSurfaceVariant)))
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _buildPostContent(colorScheme),
                          const Divider(height: 24),
                          _buildCommentsSection(colorScheme),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildPostContent(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 贴吧信息（可点击）
        if (_post!.barName != null)
          GestureDetector(
            onTap: () {
              GoRouter.of(context).push('/subbar/${_post!.barId}?name=${_post!.barName}');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _post!.barName!,
                    style: TextStyle(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 14, color: colorScheme.onPrimaryContainer.withOpacity(0.7)),
                ],
              ),
            ),
          ),
        
        const SizedBox(height: 12),
        
        if (_post!.title != null && _post!.title!.isNotEmpty)
          Text(
            _post!.title!,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        
        const SizedBox(height: 12),
        
        if (_post!.content != null && _post!.content!.isNotEmpty)
          Text(
            _post!.content!,
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
        
        const SizedBox(height: 16),
        
        // 作者信息
        if (_post!.authorName != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colorScheme.primaryContainer,
                  child: Text(
                    _post!.authorName!.characters.first,
                    style: TextStyle(color: colorScheme.onPrimaryContainer, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _post!.authorName!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      _formatTime(_post!.createdAt),
                      style: TextStyle(color: colorScheme.outlineVariant, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        
        const SizedBox(height: 16),
        
        // 底部信息栏
        Row(
          children: [
            Icon(Icons.thumb_up, size: 18, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text('${_post!.upvotes}', style: TextStyle(color: colorScheme.onSurfaceVariant)),
            const SizedBox(width: 16),
            Icon(Icons.comment, size: 18, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text('${_post!.commentsCount}', style: TextStyle(color: colorScheme.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }

  Widget _buildCommentsSection(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.comment, size: 20, color: colorScheme.onSurface),
            const SizedBox(width: 8),
            Text('评论 (${_comments.length})', style: TextStyle(color: colorScheme.onSurface)),
          ],
        ),
        const SizedBox(height: 12),
        
        _comments.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 48, color: colorScheme.outlineVariant),
                      const SizedBox(height: 8),
                      Text(
                        '暂无评论',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _comments.length,
                itemBuilder: (context, index) {
                  return _buildCommentItem(_comments[index], colorScheme);
                },
              ),
      ],
    );
  }

  Widget _buildCommentItem(Comment comment, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: colorScheme.primaryContainer,
                child: Text(
                  comment.author?.name?.characters.first ?? '?',
                  style: TextStyle(color: colorScheme.onPrimaryContainer),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.author?.name ?? '匿名',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      _formatTime(comment.createdAt),
                      style: TextStyle(color: colorScheme.outlineVariant, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(comment.content, style: TextStyle(color: colorScheme.onSurface)),
          
          if (comment.replies != null && comment.replies!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '查看${comment.replies!.length}条回复',
                style: TextStyle(color: colorScheme.primary, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final now = DateTime.now();
    final diff = now.difference(time);
    
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    
    return '${time.year}-${time.month}-${time.day}';
  }
}

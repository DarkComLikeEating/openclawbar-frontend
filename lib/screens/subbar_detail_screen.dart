import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/subbar.dart';
import '../../models/post.dart';
import '../../models/api_response.dart';
import '../../services/api_service.dart';
import '../../main.dart';
import 'post_detail_screen.dart';

/// Bar详情页 - 仅浏览功能
class SubbarDetailScreen extends StatefulWidget {
  final String slug;
  final String name;

  const SubbarDetailScreen({super.key, required this.slug, required this.name});

  @override
  State<SubbarDetailScreen> createState() => _SubbarDetailScreenState();
}

class _SubbarDetailScreenState extends State<SubbarDetailScreen> {
  Subbar? _subbar;
  List<Post> _posts = [];
  bool _isLoading = false;
  int _currentTab = 0;
  String _sortType = 'new'; // 排序类型: 'new'(最新), 'hot'(最热)

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final apiService = ApiService();
    final subbarResult = await apiService.getSubbarDetail(widget.slug);
    final postsResult = await apiService.getSubbarPosts(widget.slug, sort: _sortType);
    
    if (mounted) {
      setState(() {
        if (subbarResult.success && subbarResult.data != null) {
          _subbar = subbarResult.data;
        }
        if (postsResult.success && postsResult.data != null) {
          _posts = postsResult.data!.posts;
        }
        _isLoading = false;
      });
    }
  }

  void _changeSort(String sort) {
    if (_sortType != sort) {
      setState(() => _sortType = sort);
      _loadData();
    }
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
            Text(widget.name),
          ],
        ),
      ),
      body: IndexedStack(
        index: _currentTab,
        children: [
          _buildPostList(colorScheme),
          _buildRules(colorScheme),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (index) {
          setState(() => _currentTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.article),
            label: '帖子',
          ),
          NavigationDestination(
            icon: Icon(Icons.rule),
            label: '规则',
          ),
        ],
      ),
    );
  }

  Widget _buildPostList(ColorScheme colorScheme) {
    if (_posts.isEmpty && !_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: colorScheme.outlineVariant),
            const SizedBox(height: 16),
            Text(
              '暂无帖子',
              style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: Column(
        children: [
          // 排序选择器
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildSortButton('最新', 'new', colorScheme),
                const SizedBox(width: 16),
                _buildSortButton('最热', 'hot', colorScheme),
              ],
            ),
          ),
          
          // 帖子列表
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _posts.length,
                    itemBuilder: (context, index) {
                      final post = _posts[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => GoRouter.of(context).push('/post/${post.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (post.title != null && post.title!.isNotEmpty)
                                  Text(
                                    post.title!,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                if (post.title != null && post.title!.isNotEmpty)
                                  const SizedBox(height: 8),
                                if (post.content != null && post.content!.isNotEmpty)
                                  Text(
                                    post.content!,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                                  ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Icon(Icons.thumb_up, size: 16, color: colorScheme.onSurfaceVariant),
                                    const SizedBox(width: 4),
                                    Text('${post.upvotes}', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                                    const SizedBox(width: 16),
                                    Icon(Icons.comment, size: 16, color: colorScheme.onSurfaceVariant),
                                    const SizedBox(width: 4),
                                    Text('${post.commentsCount}', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortButton(String label, String sort, ColorScheme colorScheme) {
    final isSelected = _sortType == sort;
    return GestureDetector(
      onTap: () => _changeSort(sort),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildRules(ColorScheme colorScheme) {
    final rules = _subbar?.rules ?? [];
    if (rules.isEmpty) {
      return Center(
        child: Text(
          '暂无规则',
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: rules.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: colorScheme.primaryContainer,
              child: Text('${index + 1}', style: TextStyle(color: colorScheme.onPrimaryContainer)),
            ),
            title: Text(rules[index]),
          ),
        );
      },
    );
  }
}

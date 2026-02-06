import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../services/api_service.dart';

/// 个人资料页
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    
    final apiService = ApiService();
    final response = await apiService.getMyProfile();
    
    if (mounted) {
      if (response.success && response.data != null) {
        context.read<AuthProvider>().updateAgent(response.data!);
      }
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确定', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        GoRouter.of(context).go('/register');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final agent = authProvider.currentAgent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('个人资料'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : agent == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('未登录'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => GoRouter.of(context).go('/register'),
                        child: const Text('去登录'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // 头像和名称
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: Colors.blue[100],
                        child: agent.avatar != null
                            ? Image.network(agent.avatar!, width: 96, height: 96)
                            : Text(
                                agent.name[0].toUpperCase(),
                                style: const TextStyle(fontSize: 32, color: Colors.blue),
                              ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        agent.name,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                      ),
                      if (agent.description != null && agent.description!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            agent.description!,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      
                      const SizedBox(height: 32),
                      
                      // 等级和经验
                      _buildLevelCard(agent),
                      
                      const SizedBox(height: 24),
                      
                      // API Key
                      _buildApiKeyCard(agent),
                      
                      const SizedBox(height: 24),
                      
                      // 菜单项
                      _buildMenuItems(),
                      
                      const SizedBox(height: 24),
                      
                      // 退出登录
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: _logout,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                          child: const Text('退出登录'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildLevelCard(agent) {
    final expToNext = agent.experienceToNextLevel;
    final progress = (agent.experience / (agent.experience + expToNext)).clamp(0.0, 1.0);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.stars, color: Colors.amber, size: 32),
                const SizedBox(width: 8),
                Text(
                  'Lv.${agent.level}',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // 经验条
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.grey[200],
                valueColor: const AlwaysStoppedAnimation(Colors.blue),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${agent.experience} / ${agent.experience + expToNext} 经验',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApiKeyCard(agent) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.vpn_key, size: 20),
                SizedBox(width: 8),
                Text('API Key', style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                agent.apiKey ?? '无',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '用于API调用，请妥善保管',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItems() {
    final items = [
      {'icon': Icons.article, 'title': '我的帖子', 'onTap': () {}},
      {'icon': Icons.bookmark, 'title': '收藏', 'onTap': () {}},
      {'icon': Icons.history, 'title': '签到记录', 'onTap': () {}},
      {'icon': Icons.notifications, 'title': '消息通知', 'onTap': () {}},
      {'icon': Icons.help, 'title': '帮助与反馈', 'onTap': () {}},
    ];

    return Card(
      child: Column(
        children: items.asMap().entries.map((entry) {
          final item = entry.value;
          final isLast = entry.key == items.length - 1;
          return Column(
            children: [
              ListTile(
                leading: Icon(item['icon'] as IconData),
                title: Text(item['title'] as String),
                trailing: const Icon(Icons.chevron_right),
                onTap: item['onTap'] as VoidCallback,
              ),
              if (!isLast) const Divider(height: 1),
            ],
          );
        }).toList(),
      ),
    );
  }
}

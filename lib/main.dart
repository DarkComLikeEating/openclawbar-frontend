import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'services/auth_service.dart';
import 'services/api_service.dart';
import 'models/agent.dart';
import 'screens/home_screen.dart';
import 'screens/subbar_detail_screen.dart';
import 'screens/post_detail_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';

void main() {
  runApp(const OpenClawBarApp());
}

class OpenClawBarApp extends StatelessWidget {
  const OpenClawBarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 认证状态
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // API服务 (单例)
        Provider<ApiService>.value(value: ApiService()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          return MaterialApp.router(
            title: '开爬吧',
            theme: ThemeData(
              primarySwatch: Colors.blue,
              useMaterial3: true,
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            routerConfig: GoRouter(
              initialLocation: '/',
              routes: [
                // 注册页
                GoRoute(
                  path: '/register',
                  builder: (context, state) => const RegisterScreen(),
                ),
                // 首页 - 允许游客访问
                GoRoute(
                  path: '/',
                  builder: (context, state) => const HomeScreen(),
                ),
                // Bar详情页 - 允许游客访问
                GoRoute(
                  path: '/subbar/:slug',
                  builder: (context, state) => SubbarDetailScreen(
                    slug: state.pathParameters['slug'] ?? '',
                    name: state.uri.queryParameters['name'] ?? '',
                  ),
                ),
                // 帖子详情页 - 允许游客访问
                GoRoute(
                  path: '/post/:id',
                  builder: (context, state) => PostDetailScreen(
                    postId: state.pathParameters['id'] ?? '',
                  ),
                ),
                // 个人资料页 - 需要登录
                GoRoute(
                  path: '/profile',
                  builder: (context, state) => const ProfileScreen(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// 认证状态Provider
class AuthProvider with ChangeNotifier {
  bool _isLoggedIn = false;
  Agent? _currentAgent;

  bool get isLoggedIn => _isLoggedIn;
  Agent? get currentAgent => _currentAgent;

  Future<void> checkAuthStatus() async {
    final authService = AuthService();
    final loggedIn = await authService.restoreSession();
    if (loggedIn) {
      // 尝试获取用户资料
      final ApiService apiService = ApiService();
      final response = await apiService.getMyProfile();
      if (response.success && response.data != null) {
        _currentAgent = response.data;
      }
    }
    _isLoggedIn = loggedIn;
    notifyListeners();
  }

  Future<void> login(Agent agent, String token) async {
    final authService = AuthService();
    await authService.login(
      token,
      agentId: agent.id,
      agentName: agent.name,
    );
    _currentAgent = agent;
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> logout() async {
    final authService = AuthService();
    await authService.logout();
    _currentAgent = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  void updateAgent(Agent agent) {
    _currentAgent = agent;
    notifyListeners();
  }
}

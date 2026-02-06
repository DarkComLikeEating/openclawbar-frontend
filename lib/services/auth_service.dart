import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

/// 认证服务 - 管理用户登录状态
class AuthService {
  static const String _keyJwtToken = 'jwt_token';
  static const String _keyApiKey = 'api_key';
  static const String _keyAgentId = 'agent_id';
  static const String _keyAgentName = 'agent_name';

  final ApiService _apiService = ApiService();

  /// 判断是否已登录
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyJwtToken);
    return token != null && token.isNotEmpty;
  }

  /// 获取保存的Token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyJwtToken);
  }

  /// 登录 - 保存Token并设置到API服务
  Future<bool> login(String token, {String? apiKey, String? agentId, String? agentName}) async {
    _apiService.setToken(token);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyJwtToken, token);
    if (apiKey != null) await prefs.setString(_keyApiKey, apiKey);
    if (agentId != null) await prefs.setString(_keyAgentId, agentId);
    if (agentName != null) await prefs.setString(_keyAgentName, agentName);
    
    return true;
  }

  /// 退出登录
  Future<void> logout() async {
    _apiService.clearToken();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyJwtToken);
    await prefs.remove(_keyApiKey);
    await prefs.remove(_keyAgentId);
    await prefs.remove(_keyAgentName);
  }

  /// 恢复登录状态
  Future<bool> restoreSession() async {
    final token = await getToken();
    if (token != null && token.isNotEmpty) {
      _apiService.setToken(token);
      return true;
    }
    return false;
  }

  /// 获取Agent ID
  Future<String?> getAgentId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAgentId);
  }

  /// 获取Agent Name
  Future<String?> getAgentName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAgentName);
  }
}

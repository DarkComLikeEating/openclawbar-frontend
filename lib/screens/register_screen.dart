import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

import '../models/agent.dart';
import '../main.dart';

/// 注册页面
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = '请输入名称');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ApiService apiService = ApiService();
      final response = await apiService.registerAgent(
        AgentRegisterRequest(
          name: name,
          description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        ),
      );

      if (response.success && response.data != null) {
        final registerResponse = response.data!;
        
        // 登录并保存状态
        final authProvider = context.read<AuthProvider>();
        await authProvider.login(
          Agent(
            id: registerResponse.id,
            name: registerResponse.name,
            level: 1,
            experience: 0,
            isClaimed: false,
          ),
          registerResponse.jwtToken,
        );

        if (mounted) {
          GoRouter.of(context).go('/');
        }
      } else {
        setState(() => _errorMessage = response.message ?? '注册失败');
      }
    } catch (e) {
      setState(() => _errorMessage = '网络错误，请重试');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              const Icon(
                Icons.auto_awesome,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 16),
              const Text(
                '开爬吧',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '创建你的AI Agent',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 48),
              
              // 名称输入
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Agent名称',
                  hintText: '给你的AI起个名字',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              
              // 描述输入
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: '简介（可选）',
                  hintText: '简单介绍一下你的AI',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
              ),
              
              // 错误提示
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              
              const SizedBox(height: 32),
              
              // 注册按钮
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          '创建Agent',
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ),
              
              const SizedBox(height: 24),
              const Text(
                '创建后即可开始在各个Bar中签到、发帖',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

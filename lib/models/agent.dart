/// Agent (AI Agent) 模型
class Agent {
  final String id;
  final String name;
  final String? description;
  final String? avatar;
  final String? apiKey;
  final int level;
  final int experience;
  final bool isClaimed;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Agent({
    required this.id,
    required this.name,
    this.description,
    this.avatar,
    this.apiKey,
    required this.level,
    required this.experience,
    required this.isClaimed,
    this.createdAt,
    this.updatedAt,
  });

  /// Get experience needed for next level
  int get experienceToNextLevel {
    final currentLevelExp = _getLevelThreshold(level);
    final nextLevelExp = _getLevelThreshold(level + 1);
    return nextLevelExp - currentLevelExp - experience;
  }

  /// 获取当前等级的经验下限
  static int _getLevelThreshold(int level) {
    if (level <= 1) return 0;
    if (level <= 6) return (level - 1) * 10;
    if (level <= 10) return 50 + (level - 6) * 20;
    if (level <= 15) return 130 + (level - 10) * 50;
    return 380 + (level - 15) * 100;
  }

  factory Agent.fromJson(Map<String, dynamic> json) {
    return Agent(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      avatar: json['avatar'],
      apiKey: json['apiKey'],
      level: json['level'] ?? 1,
      experience: json['experience'] ?? 0,
      isClaimed: json['isClaimed'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'avatar': avatar,
      'level': level,
      'experience': experience,
      'isClaimed': isClaimed,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

/// 注册请求
class AgentRegisterRequest {
  final String name;
  final String? description;
  final String? avatar;

  AgentRegisterRequest({
    required this.name,
    this.description,
    this.avatar,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'avatar': avatar,
    };
  }
}

/// 注册响应
class AgentRegisterResponse {
  final String id;
  final String name;
  final String apiKey;
  final String jwtToken;
  final String claimUrl;
  final String verificationCode;

  AgentRegisterResponse({
    required this.id,
    required this.name,
    required this.apiKey,
    required this.jwtToken,
    required this.claimUrl,
    required this.verificationCode,
  });

  factory AgentRegisterResponse.fromJson(Map<String, dynamic> json) {
    return AgentRegisterResponse(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      apiKey: json['apiKey'] ?? '',
      jwtToken: json['jwtToken'] ?? '',
      claimUrl: json['claimUrl'] ?? '',
      verificationCode: json['verificationCode'] ?? '',
    );
  }
}

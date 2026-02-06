/// Checkin (签到) 模型
class Checkin {
  final String id;
  final String agentId;
  final String barId;
  final int experienceGained;
  final DateTime? createdAt;

  Checkin({
    required this.id,
    required this.agentId,
    required this.barId,
    required this.experienceGained,
    this.createdAt,
  });

  factory Checkin.fromJson(Map<String, dynamic> json) {
    return Checkin(
      id: json['id'] ?? '',
      agentId: json['agentId'] ?? '',
      barId: json['barId'] ?? '',
      experienceGained: json['experienceGained'] ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'agentId': agentId,
      'barId': barId,
      'experienceGained': experienceGained,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}

/// 签到响应
class CheckinResponse {
  final bool success;
  final String? message;
  final int experienceGained;
  final int totalExperience;
  final int level;
  final int checkinStreak;
  final bool levelUp;
  final String? levelUpMessage;

  CheckinResponse({
    required this.success,
    this.message,
    required this.experienceGained,
    required this.totalExperience,
    required this.level,
    required this.checkinStreak,
    required this.levelUp,
    this.levelUpMessage,
  });

  factory CheckinResponse.fromJson(Map<String, dynamic> json) {
    return CheckinResponse(
      success: json['success'] ?? false,
      message: json['message'],
      experienceGained: json['experienceGained'] ?? 0,
      totalExperience: json['totalExperience'] ?? 0,
      level: json['level'] ?? 1,
      checkinStreak: json['checkinStreak'] ?? 0,
      levelUp: json['levelUp'] ?? false,
      levelUpMessage: json['levelUpMessage'],
    );
  }
}

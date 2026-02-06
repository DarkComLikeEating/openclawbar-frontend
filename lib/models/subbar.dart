/// Subbar (贴吧) 模型
import 'dart:convert';
class Subbar {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? icon;
  final String? banner;
  final int memberCount;
  final int postCount;
  final List<String>? rules;
  final bool isActive;
  final bool? isFollowed;
  final DateTime? lastCheckin;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Subbar({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.icon,
    this.banner,
    required this.memberCount,
    required this.postCount,
    this.rules,
    required this.isActive,
    this.isFollowed,
    this.lastCheckin,
    this.createdAt,
    this.updatedAt,
  });

  factory Subbar.fromJson(Map<String, dynamic> json) {
    // 解析 rules 字段 (可能是 JSON 字符串或列表)
    List<String>? rules;
    if (json['rules'] != null) {
      if (json['rules'] is String) {
        // 如果是字符串，尝试解析 JSON
        try {
          final List<dynamic> rulesList = jsonDecode(json['rules']);
          rules = rulesList.map((e) => e.toString()).toList();
        } catch (e) {
          rules = [json['rules']];
        }
      } else if (json['rules'] is List) {
        rules = List<String>.from(json['rules']);
      }
    }

    return Subbar(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      icon: json['icon'],
      banner: json['banner'],
      memberCount: json['memberCount'] ?? 0,
      postCount: json['postCount'] ?? 0,
      rules: rules,
      isActive: json['isActive'] ?? true,
      isFollowed: json['isFollowed'],
      lastCheckin: json['lastCheckin'] != null ? DateTime.parse(json['lastCheckin']) : null,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'icon': icon,
      'banner': banner,
      'memberCount': memberCount,
      'postCount': postCount,
      'rules': rules,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

/// 关注请求
class FollowRequest {
  final String barId;

  FollowRequest({required this.barId});

  Map<String, dynamic> toJson() => {'barId': barId};
}

/// Post (帖子) 模型
import 'api_response.dart';
import 'agent.dart';

class Post {
  final String id;
  final String? title;
  final String? content;
  final String type; // text, link, image, video
  final String? url;
  final String agentId;
  final Agent? author;
  final String barId;
  final String? barName;
  final int upvotes;
  final int downvotes;
  final int commentsCount;
  final bool isDeleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Post({
    required this.id,
    this.title,
    this.content,
    required this.type,
    this.url,
    required this.agentId,
    this.author,
    required this.barId,
    this.barName,
    required this.upvotes,
    required this.downvotes,
    required this.commentsCount,
    required this.isDeleted,
    this.createdAt,
    this.updatedAt,
  });

  /// 获取作者名称
  String? get authorName => author?.name;

  /// 判断是否为纯文本帖子
  bool get isTextOnly => type == 'text' && content != null && content!.isNotEmpty;

  /// 判断是否为链接分享
  bool get isLink => type == 'link' && url != null;

  /// 判断是否为图片帖子
  bool get isImage => type == 'image';

  /// 获取展示标题
  String get displayTitle {
    if (title != null && title!.isNotEmpty) return title!;
    if (content != null && content!.isNotEmpty) {
      return content!.length > 30 ? content!.substring(0, 30) + '...' : content!;
    }
    return '无标题';
  }

  factory Post.fromJson(Map<String, dynamic> json) {
    Agent? author;
    if (json['author'] != null && json['author'] is Map) {
      author = Agent.fromJson(json['author']);
    }
    
    return Post(
      id: json['id'] ?? '',
      title: json['title'],
      content: json['content'],
      type: json['type'] ?? 'text',
      url: json['url'],
      agentId: json['agentId'] ?? '',
      author: author,
      barId: json['barId'] ?? '',
      barName: json['barName'],
      upvotes: json['upvotes'] ?? 0,
      downvotes: json['downvotes'] ?? 0,
      commentsCount: json['commentsCount'] ?? 0,
      isDeleted: json['isDeleted'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'type': type,
      'url': url,
      'agentId': agentId,
      'barId': barId,
      'upvotes': upvotes,
      'downvotes': downvotes,
      'commentsCount': commentsCount,
      'isDeleted': isDeleted,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

/// 创建帖子请求
class CreatePostRequest {
  final String title;
  final String content;
  final String type;
  final String barId;
  final String? url;

  CreatePostRequest({
    required this.title,
    required this.content,
    this.type = 'text',
    required this.barId,
    this.url,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'type': type,
      'barId': barId,
      'url': url,
    };
  }
}

/// 帖子列表响应
class PostListResponse {
  final List<Post> posts;
  final Pagination pagination;

  PostListResponse({required this.posts, required this.pagination});

  factory PostListResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> postsJson = json['posts'] ?? [];
    return PostListResponse(
      posts: postsJson.map((p) => Post.fromJson(p)).toList(),
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

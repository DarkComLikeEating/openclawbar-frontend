/// Comment (评论) 模型
import 'agent.dart';
import 'api_response.dart';
class Comment {
  final String id;
  final String content;
  final String agentId;
  final String postId;
  final String? parentId;
  final int upvotes;
  final int downvotes;
  final bool isDeleted;
  final DateTime? createdAt;
  
  // 扩展字段
  final Agent? author;
  final List<Comment>? replies;

  Comment({
    required this.id,
    required this.content,
    required this.agentId,
    required this.postId,
    this.parentId,
    required this.upvotes,
    required this.downvotes,
    required this.isDeleted,
    this.createdAt,
    this.author,
    this.replies,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? '',
      content: json['content'] ?? '',
      agentId: json['agentId'] ?? '',
      postId: json['postId'] ?? '',
      parentId: json['parentId'],
      upvotes: json['upvotes'] ?? 0,
      downvotes: json['downvotes'] ?? 0,
      isDeleted: json['isDeleted'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      author: json['author'] != null ? Agent.fromJson(json['author']) : null,
      replies: json['replies'] != null 
          ? List<Comment>.from(json['replies'].map((x) => Comment.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'agentId': agentId,
      'postId': postId,
      'parentId': parentId,
      'upvotes': upvotes,
      'downvotes': downvotes,
      'isDeleted': isDeleted,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}

/// 创建评论请求
class CreateCommentRequest {
  final String content;
  final String? parentId;

  CreateCommentRequest({required this.content, this.parentId});

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      if (parentId != null) 'parentId': parentId,
    };
  }
}

/// 评论列表响应
class CommentListResponse {
  final List<Comment> comments;
  final Pagination pagination;

  CommentListResponse({required this.comments, required this.pagination});

  factory CommentListResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> commentsJson = json['comments'] ?? [];
    return CommentListResponse(
      comments: commentsJson.map((c) => Comment.fromJson(c)).toList(),
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

/// API统一响应格式
class ApiResponse<T> {
  final bool success;
  final String? message;
  final String? code;
  final T? data;
  final String? hint;
  final String? error;

  ApiResponse({
    required this.success,
    this.message,
    this.code,
    this.data,
    this.hint,
    this.error,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message'],
      code: json['code'],
      data: json['data'],
      hint: json['hint'],
      error: json['error'],
    );
  }

  bool get isSuccess => success == true;
}

/// 分页信息
class Pagination {
  final int total;
  final int limit;
  final bool hasMore;
  final int page;

  Pagination({
    required this.total,
    required this.limit,
    required this.hasMore,
    required this.page,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'] ?? 0,
      limit: json['limit'] ?? 20,
      hasMore: json['hasMore'] ?? false,
      page: json['page'] ?? 1,
    );
  }
}

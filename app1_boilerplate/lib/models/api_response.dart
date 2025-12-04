class ApiResponse<T> {
  final int statusCode;
  final String? message;
  final T? data;

  ApiResponse({
    required this.statusCode,
    this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>)? dataParser,
  ) {
    T? parsedData;
    if (json['data'] != null && dataParser != null) {
      if (json['data'] is Map<String, dynamic>) {
        parsedData = dataParser(json['data'] as Map<String, dynamic>);
      }
    } else if (json['data'] != null) {
      parsedData = json['data'] as T?;
    }

    return ApiResponse<T>(
      statusCode: json['statusCode'] as int? ?? 200,
      message: json['message'] as String?,
      data: parsedData,
    );
  }

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}


class GeminiApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? responseData;

  GeminiApiException({
    required this.message,
    this.statusCode,
    this.responseData,
  });

  @override
  String toString() {
    return 'GeminiApiException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}';
  }

  factory GeminiApiException.fromDioError(dynamic error) {
    if (error is GeminiApiException) return error;

    return GeminiApiException(
      message: error?.message ?? 'Unknown error occurred',
      statusCode: error?.response?.statusCode,
      responseData: error?.response?.data?.toString(),
    );
  }
}

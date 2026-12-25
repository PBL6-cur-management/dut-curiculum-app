import 'dart:io';

import 'package:dio/dio.dart';

import 'api_config.dart';

class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.retryAfterSeconds,
  });

  factory ApiException.fromDio(
    DioException error, {
    required String networkMessage,
    String Function(int seconds)? rateLimitMessage,
    String? genericRateLimitMessage,
  }) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final body = response?.data;
    final message = body is Map ? body['message'] : null;
    final code = body is Map ? body['code'] : null;
    final retryAfterSeconds = statusCode == 429
        ? _parseRetryAfterSeconds(response?.headers.value('retry-after'))
        : null;

    final String resolvedMessage;
    if (statusCode == 429 && retryAfterSeconds != null) {
      resolvedMessage = rateLimitMessage != null
          ? rateLimitMessage(retryAfterSeconds)
          : 'Hệ thống đang bận, vui lòng thử lại sau $retryAfterSeconds giây.';
    } else if (message is String && message.trim().isNotEmpty) {
      resolvedMessage = message;
    } else if (message is List && message.isNotEmpty) {
      resolvedMessage = message.join('\n');
    } else if (statusCode == 429) {
      resolvedMessage =
          genericRateLimitMessage ?? 'Hệ thống đang bận, vui lòng thử lại sau.';
    } else if (response == null) {
      resolvedMessage = networkMessage;
    } else {
      resolvedMessage = error.message ?? error.toString();
    }

    return ApiException(
      statusCode: statusCode,
      code: code is String
          ? code
          : response == null
          ? ApiConfig.networkErrorCode
          : ApiConfig.httpErrorCode,
      message: resolvedMessage,
      retryAfterSeconds: retryAfterSeconds,
    );
  }

  final int? statusCode;
  final String code;
  final String message;
  final int? retryAfterSeconds;

  bool get isRateLimited => statusCode == 429;

  bool get isSessionRequired =>
      statusCode == ApiConfig.unauthorizedStatus &&
      code == ApiConfig.sessionRequiredCode;

  bool get isPasswordChangeRequired =>
      code == ApiConfig.passwordChangeRequiredCode;

  static int? _parseRetryAfterSeconds(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final asInt = int.tryParse(trimmed);
    if (asInt != null) {
      return asInt > 0 ? asInt : null;
    }
    try {
      final date = HttpDate.parse(trimmed);
      final diffMs = date.difference(DateTime.now().toUtc()).inMilliseconds;
      if (diffMs <= 0) return null;
      return (diffMs / 1000).ceil();
    } on FormatException {
      return null;
    }
  }

  @override
  String toString() => message;
}

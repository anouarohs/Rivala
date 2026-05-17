import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// S77.5 — Dio Retry Interceptor.
///
/// Retries on 5xx server errors and network failures.
/// Exponential backoff: 1s → 2s → 4s.
/// Does NOT retry: 401, 403, 422 (logical errors).
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
  });

  final Dio dio;
  final int maxRetries;

  /// Status codes that should NOT be retried (logical errors).
  static const _noRetryStatuses = {401, 403, 422, 400, 404, 409, 429};

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;

    // Don't retry logical errors
    if (statusCode != null && _noRetryStatuses.contains(statusCode)) {
      return handler.next(err);
    }

    // Only retry on server errors (5xx) or network issues
    final shouldRetry = statusCode == null || // Network error
        (statusCode >= 500 && statusCode < 600); // Server error

    if (!shouldRetry) {
      return handler.next(err);
    }

    // Check retry count
    final retryCount = err.requestOptions.extra['_retryCount'] as int? ?? 0;
    if (retryCount >= maxRetries) {
      return handler.next(err);
    }

    // Exponential backoff
    final delay = Duration(seconds: 1 << retryCount); // 1s, 2s, 4s
    debugPrint(
      '[RetryInterceptor] Retry ${retryCount + 1}/$maxRetries '
      'after ${delay.inSeconds}s for ${err.requestOptions.path}',
    );

    await Future<void>.delayed(delay);

    // Retry with incremented count
    final options = err.requestOptions;
    options.extra['_retryCount'] = retryCount + 1;

    try {
      final response = await dio.fetch<dynamic>(options);
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    }
  }
}

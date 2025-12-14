import "dart:async";
import "package:dio/dio.dart";
import "../config/app_config.dart";
import "../storage/auth_storage.dart";
import "api_exception.dart";

class ApiClient {
  final Dio dio;
  final AuthStorage storage;

  ApiClient({required this.storage})
      : dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl.trim(),
      connectTimeout: const Duration(seconds: 35),
      receiveTimeout: const Duration(seconds: 35),
      sendTimeout: const Duration(seconds: 35),
      headers: const {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
    ),
  ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final token = await storage.getToken();
            if (token != null && token.trim().isNotEmpty) {
              options.headers["Authorization"] = "Bearer ${token.trim()}";
            } else {
              options.headers.remove("Authorization");
            }
          } catch (_) {
            options.headers.remove("Authorization");
          }
          return handler.next(options);
        },
        onError: (e, handler) async {
          // Retry only for network / timeout errors (max 2 retries)
          if (_shouldRetry(e)) {
            final currentRetry =
                (e.requestOptions.extra["retryCount"] as int?) ?? 0;

            if (currentRetry < 2) {
              final nextRetry = currentRetry + 1;
              e.requestOptions.extra["retryCount"] = nextRetry;

              // ✅ FIXED: ensure milliseconds is int
              await Future.delayed(
                Duration(milliseconds: (500 * nextRetry).toInt()),
              );

              try {
                final response = await dio.fetch(e.requestOptions);
                return handler.resolve(response);
              } catch (_) {
                // fall through to error handling
              }
            }
          }

          final statusCode = e.response?.statusCode;
          final message = _extractMessage(e);

          return handler.reject(
            DioException(
              requestOptions: e.requestOptions,
              response: e.response,
              type: e.type,
              error: ApiException(
                message,
                statusCode: statusCode,
              ),
            ),
          );
        },
      ),
    );
  }

  bool _shouldRetry(DioException e) {
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError;
  }

  String _extractMessage(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout) {
      return "Connection timeout. Please check your internet.";
    }
    if (e.type == DioExceptionType.receiveTimeout) {
      return "Server took too long to respond. Please try again.";
    }
    if (e.type == DioExceptionType.sendTimeout) {
      return "Request timeout. Please retry.";
    }
    if (e.type == DioExceptionType.connectionError) {
      return "Unable to reach server. Check API URL.";
    }

    final data = e.response?.data;
    if (data is Map && data["message"] != null) {
      return data["message"].toString();
    }

    if (e.message != null && e.message!.trim().isNotEmpty) {
      return e.message!.toString();
    }

    return "Something went wrong. Please try again.";
  }
}

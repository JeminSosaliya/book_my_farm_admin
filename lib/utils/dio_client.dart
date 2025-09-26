import 'package:dio/dio.dart';
import 'dart:developer' as dev;
import 'constants.dart';
import 'dart:convert';
import 'dart:developer';

class DioClient {
  static Dio? _dio;
  static String? _authToken;

  static Dio get instance {
    _dio ??= _createDio();
    return _dio!;
  }

  static void _logInfo(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    dev.log(
      '\n----------------------------------------\n'
      '$message\n'
      '----------------------------------------\n',
      name: 'DioClient',
      error: error,
      stackTrace: stackTrace,
    );
  }

  static String _prettyJson(dynamic json) {
    try {
      if (json is Map || json is List) {
        return const JsonEncoder.withIndent('  ').convert(json);
      }
      return json.toString();
    } catch (e) {
      return json.toString();
    }
  }

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.BASE_URL,
        connectTimeout: Duration(milliseconds: ApiConfig.CONNECTION_TIMEOUT),
        receiveTimeout: Duration(milliseconds: ApiConfig.RECEIVE_TIMEOUT),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_authToken != null) 'Authorization': 'Bearer $_authToken',
        },
        validateStatus: (status) {
          return status! < 500;
        },
      ),
    );

    // Add interceptors for logging, error handling, etc.
    dio.interceptors.addAll([
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Ensure auth token is always included in requests if available
          if (_authToken != null) {
            options.headers['Authorization'] = 'Bearer $_authToken';
          }

          _logInfo(
            '🌐 REQUEST: ${options.method} ${options.uri}\n'
            '📤 HEADERS:\n${_prettyJson(options.headers)}\n'
            '📦 DATA:\n${_prettyJson(options.data)}',
          );
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _logInfo(
            '✅ RESPONSE [${response.statusCode}]: ${response.requestOptions.uri}\n'
            '📥 HEADERS:\n${_prettyJson(response.headers.map)}\n'
            '📦 DATA:\n${_prettyJson(response.data)}',
          );
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          String errorMessage =
              '❌ ERROR [${e.type}]: ${e.requestOptions.uri}\n';
          errorMessage +=
              '📤 REQUEST DATA:\n${_prettyJson(e.requestOptions.data)}\n';

          if (e.response != null) {
            errorMessage +=
                '📥 RESPONSE DATA:\n${_prettyJson(e.response?.data)}\n';
            errorMessage += '🔍 STATUS CODE: ${e.response?.statusCode}\n';
          }

          errorMessage += '💬 ERROR MESSAGE: ${e.message}\n';

          _logInfo(errorMessage, error: e, stackTrace: e.stackTrace);

          // Handle specific error cases
          if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              e.type == DioExceptionType.sendTimeout) {
            return handler.next(
              DioException(
                requestOptions: e.requestOptions,
                error:
                    'Connection timed out. Please check your internet connection.',
                type: e.type,
              ),
            );
          }

          if (e.type == DioExceptionType.connectionError) {
            return handler.next(
              DioException(
                requestOptions: e.requestOptions,
                error:
                    'Network error occurred. Please check your internet connection.',
                type: e.type,
              ),
            );
          }

          if (e.response?.statusCode != null &&
              e.response!.statusCode! >= 500) {
            return handler.next(
              DioException(
                requestOptions: e.requestOptions,
                error: 'Server error occurred. Please try again later.',
                type: e.type,
                response: e.response,
              ),
            );
          }

          return handler.next(e);
        },
      ),
    ]);

    return dio;
  }

  static void setAuthToken(String token) {
    _authToken = token;
    if (_dio != null) {
      _dio!.options.headers['Authorization'] = 'Bearer $token';
    }
    _logInfo('🔑 Auth token set: Bearer $token');
  }

  static void clearAuthToken() {
    _authToken = null;
    if (_dio != null) {
      _dio!.options.headers.remove('Authorization');
    }
    _logInfo('🔑 Auth token cleared');
  }

  static void clearInstance() {
    _dio = null;
    _logInfo('🗑️ Dio instance cleared');
  }

  static final Dio dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.BASE_URL,
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 3),
        validateStatus: (status) {
          return status! < 500;
        },
      ),
    )
    ..interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
        logPrint: (object) {
          log('DioClient: $object');
        },
      ),
    );
}

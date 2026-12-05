import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData;
import 'package:get_storage/get_storage.dart';
import 'package:suguna_teachers_app/core/constants/app_constants.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';

class ApiService {
  late Dio _dio;
  final GetStorage _storage = GetStorage();
  bool _isRefreshing = false;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.timeout,
        receiveTimeout: AppConstants.timeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Log interceptor first (so it logs before auth interceptor handles errors)
    _dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true, error: true),
    );

    // Add interceptor to include auth token in headers (except for login)
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Don't add auth token for login or refresh endpoints
          final isAuthEndpoint = options.path.contains('/ims/user/login');
              // || options.path.contains('/ims/user/auth/refresh');
          if (!isAuthEndpoint) {
            final token = _storage.read<String>('auth_token');
            if (token != null) {
              options.headers['x-access-token'] = token;
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          print('🔐 Interceptor onError: ${error.response?.statusCode} - ${error.requestOptions.path}');
          print('🔐 _isRefreshing: $_isRefreshing');
          // Handle 401 — attempt token refresh
          if (error.response?.statusCode == 401 && !_isRefreshing) {
            final isAuthEndpoint =
                error.requestOptions.path.contains('/ims/user/login') ||
                    error.requestOptions.path.contains('/ims/user/auth/refresh');
            if (isAuthEndpoint) {
              return handler.next(error);
            }

            _isRefreshing = true;
            try {
              print('🔐 Attempting token refresh...');
              final newToken = await _refreshToken();
              print('🔐 Refresh result: ${newToken != null ? 'success' : 'failed'}');
              if (newToken != null) {
                // Retry the original request with the new token
                error.requestOptions.headers['x-access-token'] = newToken;
                final retryResponse = await _dio.fetch(error.requestOptions);
                _isRefreshing = false;
                return handler.resolve(retryResponse);
              }
            } catch (e) {
              print('🔐 Refresh exception: $e');
            }
            _isRefreshing = false;
            // Refresh failed — force logout
            print('🔐 Refresh failed — forcing logout');
            _forceLogout();
          }
          handler.next(error);
        },
      ),
    );
  }

  /// Call the refresh endpoint using the stored refresh token cookie.
  Future<String?> _refreshToken() async {
    final refreshToken = _storage.read<String>('refresh_token');
    print('🔐 Stored refresh_token: ${refreshToken != null ? '${refreshToken.substring(0, 20)}...' : 'NULL'}');
    if (refreshToken == null) return null;

    try {
      final response = await Dio(BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.timeout,
        receiveTimeout: AppConstants.timeout,
      )).post(
        '/ims/user/auth/refresh',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Cookie': 'refresh_token=$refreshToken',
          },
        ),
      );

      print('🔐 Refresh API response: ${response.data}');
      print('🔐 Refresh API headers: ${response.headers}');
      final data = response.data as Map<String, dynamic>;
      if (data['status'] == true) {
        // Token can be at root level or nested under 'data'
        final newToken = (data['token'] ?? data['data']?['token']) as String?;
        if (newToken != null) {
          await _storage.write('auth_token', newToken);

          // Update refresh token if a new one is set
          final cookies = response.headers['set-cookie'];
          if (cookies != null) {
            for (final cookie in cookies) {
              if (cookie.contains('refresh_token=')) {
                final match =
                RegExp(r'refresh_token=([^;]+)').firstMatch(cookie);
                if (match != null) {
                  await _storage.write('refresh_token', match.group(1));
                }
              }
            }
          }

          return newToken;
        }
      }
      return null;
    } catch (e) {
      if (e is DioException) {
        print('🔐 Refresh API error: ${e.response?.statusCode} - ${e.response?.data}');
      } else {
        print('🔐 Refresh API error: $e');
      }
      return null;
    }
  }

  void _forceLogout() {
    _storage.remove('auth_token');
    _storage.remove('refresh_token');
    _storage.remove('user_data');
    _storage.remove('login_response');
    Get.deleteAll(force: true);

    // Navigate to login using GoRouter
    RouteConfig.router.go(AppRoutes.login);
  }

  Future<Map<String, dynamic>> get(
      String endpoint, {
        Map<String, dynamic>? queryParameters,
        Map<String, String>? headers,
      }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> post(
      String endpoint, {
        Map<String, dynamic>? body,
        Map<String, dynamic>? queryParameters,
        Map<String, String>? headers,
      }) async {
    try {
      // Ensure endpoint starts with / if baseUrl doesn't end with /
      final normalizedEndpoint = endpoint.startsWith('/')
          ? endpoint
          : '/$endpoint';

      // Log the full URL for debugging
      final fullUrl = '${AppConstants.baseUrl}$normalizedEndpoint';
      print('🌐 API Request: POST $fullUrl');
      print('📦 Request Body: $body');

      final response = await _dio.post(
        normalizedEndpoint,
        data: body,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      // Enhanced error logging
      print('❌ API Error: ${e.message}');
      print('📡 Status Code: ${e.response?.statusCode}');
      print('📄 Response Data: ${e.response?.data}');
      print('🔗 Request URL: ${e.requestOptions.uri}');
      throw _handleDioError(e);
    }
  }

  Future<List<int>> postBytes(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final normalizedEndpoint = endpoint.startsWith('/')
          ? endpoint
          : '/$endpoint';
      final response = await _dio.post<List<int>>(
        normalizedEndpoint,
        data: body,
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data ?? <int>[];
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response> postWithResponse(
      String endpoint, {
        Map<String, dynamic>? body,
        Map<String, dynamic>? queryParameters,
        Map<String, String>? headers,
      }) async {
    try {
      final normalizedEndpoint =
      endpoint.startsWith('/') ? endpoint : '/$endpoint';

      final response = await _dio.post(
        normalizedEndpoint,
        data: body,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Map<String, dynamic> _handleResponse(Response response) {
    if (response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      if (response.data == null || response.data.toString().isEmpty) {
        return {'success': true};
      }
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      }
      return {'success': true, 'data': response.data};
    } else {
      throw ApiException(
        message: 'An error occurred',
        statusCode: response.statusCode ?? 0,
      );
    }
  }

  ApiException _handleDioError(DioException error) {
    final statusCode = error.response?.statusCode ?? 0;
    String message = 'An error occurred';

    if (error.response?.data != null) {
      if (error.response!.data is Map<String, dynamic>) {
        message = error.response!.data['message'] ??
            error.response!.data['error'] ??
            error.message ??
            'An error occurred';
      } else if (error.response!.data is String) {
        message = error.response!.data as String;
      }
    } else {
      message = error.message ?? 'Network error occurred';
    }

    return ApiException(message: message, statusCode: statusCode);
  }

  Future<Map<String, dynamic>> postFormData(
      String endpoint, {
        required FormData formData,
        Map<String, dynamic>? queryParameters,
        Map<String, String>? headers,
      }) async {
    try {
      final normalizedEndpoint =
      endpoint.startsWith('/') ? endpoint : '/$endpoint';

      final fullUrl = '${AppConstants.baseUrl}$normalizedEndpoint';
      print('🌐 API Request: POST (multipart) $fullUrl');

      final response = await _dio.post(
        normalizedEndpoint,
        data: formData,
        queryParameters: queryParameters,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
            ...?headers,
          },
        ),
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      print('❌ API Error: ${e.message}');
      print('📡 Status Code: ${e.response?.statusCode}');
      print('📄 Response Data: ${e.response?.data}');
      print('🔗 Request URL: ${e.requestOptions.uri}');
      throw _handleDioError(e);
    }
  }

}

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException({required this.message, required this.statusCode});

  @override
  String toString() => message;
}

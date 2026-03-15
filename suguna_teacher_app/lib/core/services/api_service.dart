import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:suguna_teachers_app/core/constants/app_constants.dart';

class ApiService {
  late Dio _dio;
  final GetStorage _storage = GetStorage();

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

    // Add interceptor to include auth token in headers (except for login)
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Don't add auth token for login endpoint
          final isLoginEndpoint = options.path.contains('/ims/user/login');
          if (!isLoginEndpoint) {
            final token = _storage.read<String>('auth_token');
            if (token != null) {
              options.headers['x-access-token'] = token;
            }
          }
          handler.next(options);
        },
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true, error: true),
    );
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

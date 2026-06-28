import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:suguna_teachers_app/core/constants/api_constants.dart';
import 'package:suguna_teachers_app/core/constants/app_constants.dart';
import 'package:suguna_teachers_app/core/services/api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final GetStorage _storage = GetStorage();

  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userDataKey = 'user_data';
  static const String _loginResponseKey = 'login_response';

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.postWithResponse(
        ApiConstants.login,
        body: {'email': email, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;

      if (data['status'] == true && data['data'] != null) {
        final userData = data['data'] as Map<String, dynamic>;
        final token = userData['token'] as String?;

        if (token != null && (userData['roleLevel'] == 'L4' || userData['roleLevel'] == 'L1')) {
          await _storage.write(_tokenKey, token);
          await _storage.write(_userDataKey, userData);
          await _storage.write(_loginResponseKey, data);
        }

        // Extract refresh_token from Set-Cookie header
        final cookies = response.headers['set-cookie'];
        if (cookies != null) {
          for (final cookie in cookies) {
            if (cookie.contains('refresh_token=')) {
              final match = RegExp(r'refresh_token=([^;]+)').firstMatch(cookie);
              if (match != null) {
                await _storage.write(_refreshTokenKey, match.group(1));
              }
            }
          }
        }

        return data;
      } else {
        throw Exception(data['message'] ?? 'Login failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  String? getToken() {
    return _storage.read<String>(_tokenKey);
  }

  String? getRefreshToken() {
    return _storage.read<String>(_refreshTokenKey);
  }

  Map<String, dynamic>? getUserData() {
    return _storage.read<Map<String, dynamic>>(_userDataKey);
  }

  Map<String, dynamic>? getLoginResponse() {
    return _storage.read<Map<String, dynamic>>(_loginResponseKey);
  }

  bool isAuthenticated() {
    return getToken() != null;
  }

  /// Refresh the access token using the stored refresh token.
  /// Returns the new access token or null if refresh fails.
  Future<String?> refreshAccessToken() async {
    final refreshToken = getRefreshToken();
    if (refreshToken == null) return null;

    try {
      final dio = Dio(BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.timeout,
        receiveTimeout: AppConstants.timeout,
      ));

      final response = await dio.post(
        '/ims/user/auth/refresh',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Cookie': 'refresh_token=$refreshToken',
          },
        ),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['status'] == true) {
        final newToken = (data['token'] ?? data['data']?['token']) as String?;
        if (newToken != null) {
          await _storage.write(_tokenKey, newToken);

          // Update refresh token if a new one is provided
          final cookies = response.headers['set-cookie'];
          if (cookies != null) {
            for (final cookie in cookies) {
              if (cookie.contains('refresh_token=')) {
                final match =
                    RegExp(r'refresh_token=([^;]+)').firstMatch(cookie);
                if (match != null) {
                  await _storage.write(_refreshTokenKey, match.group(1));
                }
              }
            }
          }

          return newToken;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateToken(String token) async {
    await _storage.write(_tokenKey, token);
  }

  Future<void> logout() async {
    await _storage.remove(_tokenKey);
    await _storage.remove(_refreshTokenKey);
    await _storage.remove(_userDataKey);
    await _storage.remove(_loginResponseKey);
  }
}

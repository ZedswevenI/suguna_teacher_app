import 'package:get_storage/get_storage.dart';
import 'package:suguna_teachers_app/core/constants/api_constants.dart';
import 'package:suguna_teachers_app/core/services/api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final GetStorage _storage = GetStorage();

  static const String _tokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';
  static const String _loginResponseKey = 'login_response';

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.login,
        body: {'email': email, 'password': password},
      );

      if (response['status'] == true && response['data'] != null) {
        final userData = response['data'] as Map<String, dynamic>;
        final token = userData['token'] as String?;

        if (token != null) {
          // Store token, user data, and full login response
          await _storage.write(_tokenKey, token);
          await _storage.write(_userDataKey, userData);
          await _storage.write(_loginResponseKey, response);
        }

        return response;
      } else {
        throw Exception(response['message'] ?? 'Login failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  String? getToken() {
    return _storage.read<String>(_tokenKey);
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

  Future<void> logout() async {
    await _storage.remove(_tokenKey);
    await _storage.remove(_userDataKey);
    await _storage.remove(_loginResponseKey);
  }
}

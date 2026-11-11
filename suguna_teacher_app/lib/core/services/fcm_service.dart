import 'package:flutter/foundation.dart';
import 'api_service.dart';

class FcmService {
  final ApiService _apiService = ApiService();

  Future<void> registerToken({
    required String entiId,
    required String userId,
    required String fcmToken,
  }) async {
    try {
      final device = defaultTargetPlatform == TargetPlatform.android ? 'android' : 'ios';
      await _apiService.post(
        '/teacher/fcm/register',
        body: {
          'entiId': entiId,
          'userId': userId,
          'token': fcmToken,
          'device': device,
        },
      );
    } catch (_) {
      // Non-critical — token registration failure must not block login
    }
  }

  Future<void> removeToken({
    required String entiId,
    required String userId,
    required String fcmToken,
  }) async {
    try {
      await _apiService.post(
        '/user/logout',
        body: {
          'entiId': entiId,
          'userId': userId,
          'fcmToken': fcmToken,
        },
      );
    } catch (_) {
      // Non-critical — token removal failure must not block logout
    }
  }
}

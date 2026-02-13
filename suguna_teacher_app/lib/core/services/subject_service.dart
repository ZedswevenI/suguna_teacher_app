import 'package:suguna_teachers_app/core/constants/api_constants.dart';
import 'package:suguna_teachers_app/core/services/api_service.dart';

class SubjectService {
  final ApiService _apiService = ApiService();

  /// List all subjects
  ///
  /// [entiId] - Entity/Tenant ID
  /// [list] - List type (default: 'full')
  /// Returns list of subjects
  Future<Map<String, dynamic>> listSubjects({
    required String entiId,
    String list = 'full',
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.listSubjects,
        body: {'entiId': entiId},
        queryParameters: {'list': list},
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}

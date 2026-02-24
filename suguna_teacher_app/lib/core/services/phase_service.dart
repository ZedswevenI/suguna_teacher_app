
import '../constants/api_constants.dart';
import 'api_service.dart';

class PhaseService {
  final ApiService _apiService = ApiService();

  /// Get enabled topics for a batch
  ///
  /// [entiId] - Entity/Tenant ID
  /// [batchId] - Batch ID
  /// [classNo] - Class number (query parameter)
  /// [subjectId] - Subject ID (query parameter)
  /// Returns list of enabled topics with their status
  Future<Map<String, dynamic>> getPhasePLan({
    required String entiId,
    required String batchId,
    required int classNo,
    required String subjectId,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.phasePlan,
        body: {'entiId': entiId},
        queryParameters: {
          'classNo': classNo.toString(),
          'subjectId': subjectId,
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

}
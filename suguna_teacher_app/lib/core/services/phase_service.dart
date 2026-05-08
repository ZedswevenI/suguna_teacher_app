import '../constants/api_constants.dart';
import 'api_service.dart';

class PhaseService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getPhaseAllotmentReport({
    required String entiId,
    required String batchCode,
    required String subjectId,
    required int classNo,
  }) async {
    try {
      return await _apiService.post(
        ApiConstants.phaseAllotmentReport,
        body: {
          'entiId': entiId,
          'batchCode': batchCode,
          'subjectId': subjectId,
          'classNo': classNo,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getPhasePLan({
    required String entiId,
    required String batchId,
    required int classNo,
    required String programId,
    required String subjectId,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.phasePlan,
        body: {
          'entiId': entiId,
          'classNo': classNo.toString(),
          'subjectId': subjectId,
          'programId' : programId
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}

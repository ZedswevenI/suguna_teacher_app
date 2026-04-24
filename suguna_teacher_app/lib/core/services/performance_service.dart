import '../constants/api_constants.dart';
import 'api_service.dart';

class PerformanceService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> studentPerformance({
    required String entiId,
    required String batchId,
    required String subjectId,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.studentPerformanceApi,
        body: {
          'entiId': entiId,
          'subjectId': subjectId,
          'batchId' : batchId,
          "academicYear": "2026-2027",
          "page": 1,
          "limit": 100,
        },
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getProfile({
    required String entiId,
    required String studentId
  }) async {
    try {
      final response = await _apiService.post('/student/getmyprofile',body: {
        'tenantId' : entiId,
        'studentNo' :  studentId
      });
      return response;
    } catch (e) {
      rethrow;
    }
  }

  String getAcademicYearDates() {
    final now = DateTime.now();

    late DateTime start;
    late DateTime end;

    if (now.month >= 6) {
      // June → Dec (current academic year)
      start = DateTime(now.year, 6, 1);
      end = DateTime(now.year + 1, 5, 31, 23, 59, 59);
    } else {
      // Jan → May (previous academic year start)
      start = DateTime(now.year - 1, 6, 1);
      end = DateTime(now.year, 5, 31, 23, 59, 59);
    }

    return "${start.year}-${end.year}";
  }
}

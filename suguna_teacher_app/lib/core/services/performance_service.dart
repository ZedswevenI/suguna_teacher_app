import 'dart:io';
import 'package:path_provider/path_provider.dart';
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

  Future<Map<String, dynamic>> getStudentMockList({
    required String entiId,
    required String studentId,
    String academicYear = '2026-2027',
    int page = 1,
    int limit = 50,
  }) async {
    return await _apiService.post(
      '/performance/student/mock-list',
      body: {
        'entiId': entiId,
        'studentId': studentId,
        'academicYear': academicYear,
        'page': page,
        'limit': limit,
      },
    );
  }

  Future<Map<String, dynamic>> getStudentSchoolList({
    required String entiId,
    required String studentId,
    String academicYear = '2026-2027',
    int page = 1,
    int limit = 50,
  }) async {
    return await _apiService.post(
      '/performance/student/school-list',
      body: {
        'entiId': entiId,
        'studentId': studentId,
        'academicYear': academicYear,
        'page': page,
        'limit': limit,
      },
    );
  }

  Future<Map<String, dynamic>> getExamResultWithQuestions({
    required String entiId,
    required String examId,
    required String admissionNo,
  }) async {
    return await _apiService.post(
      '/exam/result/my-result/with/questions',
      body: {
        'entiId': entiId,
        'examId': examId,
        'admissionNo': admissionNo,
      },
    );
  }

  Future<Map<String, dynamic>> getStudentPerformancePreview({
    required String entiId,
    required String studentId,
    required String admissionNo,
    String academicYear = '2026-2027',
    String reportType = 'z7i',
    List<String>? examIds,
  }) async {
    return await _apiService.post(
      '/communication/student-performance/preview',
      body: {
        'entiId': entiId,
        'studentId': studentId,
        'admissionNo': admissionNo,
        'academicYear': academicYear,
        'reportType': reportType,
        if (examIds != null && examIds.isNotEmpty) 'examIds': examIds,
      },
    );
  }

  Future<String> downloadStudentPerformanceReportPdf({
    required String entiId,
    required String studentId,
    required String admissionNo,
    String academicYear = '2026-2027',
    String reportType = 'z7i',
    List<String>? examIds,
  }) async {
    final bytes = await _apiService.postBytes(
      '/communication/student-performance/report-pdf',
      body: {
        'entiId': entiId,
        'studentId': studentId,
        'admissionNo': admissionNo,
        'academicYear': academicYear,
        'reportType': reportType,
        if (examIds != null && examIds.isNotEmpty) 'examIds': examIds,
      },
    );
    if (bytes.isEmpty) {
      throw Exception('Empty PDF response');
    }
    final dir = await getTemporaryDirectory();
    final safeAdm = admissionNo.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final safeExam = (examIds != null && examIds.isNotEmpty)
        ? examIds.first.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')
        : 'all';
    final file = File('${dir.path}/perf_${safeAdm}_$safeExam.pdf');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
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

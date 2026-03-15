import 'package:suguna_teachers_app/core/constants/api_constants.dart';
import 'package:suguna_teachers_app/core/services/api_service.dart';

class AttendanceService {
  final ApiService _apiService = ApiService();

  /// Get staff schedule for a specific date
  ///
  /// [tenantId] - Tenant ID
  /// [facultyId] - Faculty ID
  /// [date] - Date timestamp in milliseconds
  /// Returns list of schedule items for the staff member
  Future<Map<String, dynamic>> getStaffSchedule({
    required String tenantId,
    required String facultyId,
    required int date,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.getStaffSchedule,
        body: {
          'tenantId': tenantId,
          'facultyId': facultyId,
          'date': date,
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get student list for marking attendance
  ///
  /// [tenantId] - Tenant ID
  /// [batchCode] - Batch code
  /// [date] - Date timestamp in milliseconds
  /// [periodNo] - Period number
  /// Returns list of students for the specified batch and period
  Future<Map<String, dynamic>> getStudentListForAttendance({
    required String tenantId,
    required String batchCode,
    required int date,
    required int periodNo,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.getStudentListForAttendance,
        body: {
          'tenantId': tenantId,
          'batchCode': batchCode,
          'date': date,
          'periodNo': periodNo,
        },
      );

      // Return the API response which contains: {status, data: [...], isEditMode, existingFeedback, existingTopicTaught}
      return response;
    } catch (e) {
      // On error, return empty response structure
      return {
        'status': false,
        'data': <Map<String, dynamic>>[],
        'isEditMode': false,
        'existingFeedback': '',
        'existingTopicTaught': '',
      };
    }
  }

  /// Mark attendance for students
  ///
  /// [tenantId] - Tenant ID
  /// [timetableId] - Timetable ID
  /// [batchCode] - Batch code
  /// [facultyId] - Faculty ID
  /// [date] - Date timestamp in milliseconds
  /// [periodNo] - Period number
  /// [subjectId] - Subject ID
  /// [topicTaught] - Topic taught during the period
  /// [feedback] - Optional feedback
  /// [students] - List of student attendance objects with studentId, admissionNo, name, and status
  /// Returns success status with attendance data
  Future<Map<String, dynamic>> markAttendance({
    required String tenantId,
    required String timetableId,
    required String batchCode,
    required String facultyId,
    required int date,
    required int periodNo,
    required String subjectId,
    required String topicTaught,
    String? feedback,
    required List<Map<String, dynamic>> students,
  }) async {
    try {
      final body = {
        'tenantId': tenantId,
        'timetableId': timetableId,
        'batchCode': batchCode,
        'facultyId': facultyId,
        'date': date,
        'periodNo': periodNo,
        'subjectId': subjectId,
        'topicTaught': topicTaught,
        'students': students,
        'feedback' : feedback
      };

      // if (feedback != null && feedback.isNotEmpty) {
      //   body['feedback'] = feedback;
      // }

      final response = await _apiService.post(
        ApiConstants.markAttendance,
        body: body,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get attendance pending list
  ///
  /// [tenantId] - Tenant ID
  /// [date] - Date timestamp in milliseconds
  /// Returns list of pending attendance items
  Future<Map<String, dynamic>> getAttendancePending({
    required String tenantId,
    required int date,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.attendancePending,
        body: {
          'tenantId': tenantId,
          'date': date,
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get absentees report
  ///
  /// [tenantId] - Tenant ID
  /// [dateFrom] - Start date timestamp in milliseconds
  /// [dateTo] - End date timestamp in milliseconds
  /// [studentId] - Optional student ID (for student-specific report)
  /// [batchCode] - Optional batch code (for batch-specific report)
  /// Returns list of absentees
  Future<Map<String, dynamic>> getAbsenteesReport({
    required String tenantId,
    required int dateFrom,
    required int dateTo,
    String? studentId,
    String? batchCode,
  }) async {
    try {
      final body = {
        'tenantId': tenantId,
        'dateFrom': dateFrom,
        'dateTo': dateTo,
      };

      if (studentId != null && studentId.isNotEmpty) {
        body['studentId'] = studentId;
      }

      if (batchCode != null && batchCode.isNotEmpty) {
        body['batchCode'] = batchCode;
      }

      final response = await _apiService.post(
        ApiConstants.attendanceAbsentees,
        body: body,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}

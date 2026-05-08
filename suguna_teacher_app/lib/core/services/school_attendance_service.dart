import 'package:suguna_teachers_app/core/constants/api_constants.dart';
import 'package:suguna_teachers_app/core/services/api_service.dart';

class SchoolAttendanceService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getBatches({
    required String tenantId,
    required String roleLevel,
    String? staffId,
  }) async {
    final body = <String, dynamic>{
      'entiId': tenantId,
      'roleLevel': roleLevel,
    };
    if (staffId != null && staffId.isNotEmpty) {
      body['staffId'] = staffId;
    }
    return _apiService.post(ApiConstants.schoolAttendanceBatches, body: body);
  }

  Future<Map<String, dynamic>> getMarkedCheck({
    required String tenantId,
    required int fromDate,
    required int toDate,
    required List<String> batchCodes,
  }) async {
    return _apiService.post(
      ApiConstants.schoolAttendanceMarkedCheck,
      body: {
        'entiId': tenantId,
        'fromDate': fromDate,
        'toDate': toDate,
        'batchCodes': batchCodes,
      },
    );
  }

  Future<Map<String, dynamic>> getHolidayList({
    required String tenantId,
    required String batchCode,
    required int fromDate,
    required int toDate,
  }) async {
    return _apiService.post(
      ApiConstants.schoolAttendanceHolidayList,
      body: {
        'entiId': tenantId,
        'batchCode': batchCode,
        'fromDate': fromDate,
        'toDate': toDate,
      },
    );
  }

  Future<Map<String, dynamic>> getStudents({
    required String tenantId,
    required String batchCode,
    required int date,
  }) async {
    return _apiService.post(
      ApiConstants.schoolAttendanceStudents,
      body: {
        'entiId': tenantId,
        'batchCode': batchCode,
        'date': date,
      },
    );
  }

  Future<Map<String, dynamic>> markAttendance({
    required String tenantId,
    required String batchCode,
    required int date,
    required String markedBy,
    required String markedByName,
    required String markedByRole,
    String? remarks,
    required List<Map<String, dynamic>> students,
  }) async {
    return _apiService.post(
      ApiConstants.schoolAttendanceMark,
      body: {
        'entiId': tenantId,
        'batchCode': batchCode,
        'date': date,
        'markedBy': markedBy,
        'markedByName': markedByName,
        'markedByRole': markedByRole,
        'remarks': remarks,
        'students': students,
      },
    );
  }
}

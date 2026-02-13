import 'package:suguna_teachers_app/core/constants/api_constants.dart';
import 'package:suguna_teachers_app/core/services/api_service.dart';

class AssignmentService {
  final ApiService _apiService = ApiService();

  /// Get enabled topics for a batch
  ///
  /// [entiId] - Entity/Tenant ID
  /// [batchId] - Batch ID
  /// [classNo] - Class number (query parameter)
  /// [subjectId] - Subject ID (query parameter)
  /// Returns list of enabled topics with their status
  Future<Map<String, dynamic>> getEnabledTopics({
    required String entiId,
    required String batchId,
    required int classNo,
    required String subjectId,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.getEnabledTopics,
        body: {'entiId': entiId, 'batchId': batchId},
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

  /// Get enabled tests by topic for a batch
  ///
  /// [entiId] - Entity/Tenant ID
  /// [batchId] - Batch ID
  /// [classNo] - Class number (query parameter)
  /// [subjectId] - Subject ID (query parameter)
  /// [topicId] - Topic ID (query parameter)
  /// Returns list of enabled tests for the specified topic
  Future<Map<String, dynamic>> getEnabledTestsByTopic({
    required String entiId,
    required String batchId,
    required int classNo,
    required String subjectId,
    required String topicId,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.getEnabledTestsByTopic,
        body: {'entiId': entiId, 'batchId': batchId},
        queryParameters: {
          'classNo': classNo.toString(),
          'subjectId': subjectId,
          'topicId': topicId,
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// List assignments for enable array
  ///
  /// [entiId] - Entity/Tenant ID
  /// [classNo] - Class number (query parameter)
  /// [subjectId] - Subject ID (query parameter)
  /// [topicId] - Topic ID (query parameter)
  /// [list] - List type (default: 'full')
  /// Returns list of assignments
  Future<Map<String, dynamic>> listAssignments({
    required String entiId,
    required int classNo,
    required String subjectId,
    required String topicId,
    String list = 'full',
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.listAssignments,
        body: {'entiId': entiId},
        queryParameters: {
          'list': list,
          'classNo': classNo.toString(),
          'subjectId': subjectId,
          'topicId': topicId,
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Enable assignments to batch
  ///
  /// [entiId] - Entity/Tenant ID
  /// [batchId] - Batch ID
  /// [classNo] - Class number
  /// [subjectId] - Subject ID
  /// [tests] - List of test objects with testId and testNo
  /// Returns success status
  Future<Map<String, dynamic>> enableAssignmentsToBatch({
    required String entiId,
    required String batchId,
    required int classNo,
    required String subjectId,
    required List<Map<String, dynamic>> tests,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.enableAssignmentsToBatch,
        body: {
          'entiId': entiId,
          'batchId': batchId,
          'classNo': classNo,
          'subjectId': subjectId,
          'tests': tests,
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Disable assignments to batch
  ///
  /// [entiId] - Entity/Tenant ID
  /// [userId] - User ID
  /// [batchId] - Batch ID
  /// [subjectId] - Subject ID
  /// [testIds] - List of test IDs to disable
  /// Returns success status
  Future<Map<String, dynamic>> disableAssignmentsToBatch({
    required String entiId,
    required String userId,
    required String batchId,
    required String subjectId,
    required List<String> testIds,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.disableAssignmentsToBatch,
        body: {
          'entiId': entiId,
          'userId': userId,
          'batchId': batchId,
          'subjectId': subjectId,
          'testIds': testIds,
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}

import 'package:suguna_teachers_app/core/constants/api_constants.dart';
import 'package:suguna_teachers_app/core/services/api_service.dart';
import '../../modules/enable_test_by_topics/controllers/enable_test_by_topics_controller.dart';

class BatchService {
  final ApiService _apiService = ApiService();

  /// List batches based on subject and class
  ///
  /// [entiId] - Entity/Tenant ID
  /// [list] - List type (default: 'full')
  /// Returns list of batches
  Future<Map<String, dynamic>> listBatches({
    required String entiId,
    String list = 'full',
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.listBatches,
        body: {'entiId': entiId},
        queryParameters: {'list': list},
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Add to LibraryService (or ImsService)

  // Future<List<TopicModel>> fetchTopics({
  //   required String subjectId,
  //   required int classNo,
  // }) async {
  //   try {
  //     final response = await _apiService.get(
  //       '/ims/topic/list?subjectId=$subjectId&classNo=$classNo',
  //     );
  //     if (response['status'] == true) {
  //       return (response['data'] as List)
  //           .map((e) => TopicModel.fromJson(e))
  //           .toList();
  //     }
  //     throw Exception(response['message'] ?? 'Failed to fetch topics');
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
  //
  // Future<List<SubTopicModel>> fetchSubTopics({
  //   required String topicId,
  // }) async {
  //   try {
  //     final response = await _apiService.get(
  //       '/ims/subtopic/list?topicId=$topicId',
  //     );
  //     if (response['status'] == true) {
  //       return (response['data'] as List)
  //           .map((e) => SubTopicModel.fromJson(e))
  //           .toList();
  //     }
  //     throw Exception(response['message'] ?? 'Failed to fetch subtopics');
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
}

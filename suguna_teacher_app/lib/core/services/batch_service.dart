import 'package:suguna_teachers_app/core/constants/api_constants.dart';
import 'package:suguna_teachers_app/core/services/api_service.dart';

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
}

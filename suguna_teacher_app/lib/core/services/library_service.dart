import 'dart:io';
import 'package:dio/dio.dart';
import 'package:suguna_teachers_app/core/services/api_service.dart';
import 'package:suguna_teachers_app/core/services/service_locator.dart';

import '../models/attandace_model.dart';

class LibraryService {
  final ApiService _api = ApiService();

  // ── Step 1: Upload PDF file ──────────────────────────────────────────────
  /// POST institute/library/upload
  /// body: tenantId (field) + file (multipart)
  /// returns the uploaded file URL string
  Future<String> uploadFile({
    required String tenantId,
    required File file,
  }) async {
    final formData = FormData.fromMap({
      'tenantId': tenantId,
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
    });

    final response = await _api.postFormData(
      'institue/library/upload',
      formData: formData,
    );

    // Try common response shapes: { data: { url } } or { url }
    final url = response['data']?['attachmentUrl'] ?? response['attachmentUrl'];
    if (url == null || (url as String).isEmpty) {
      throw Exception('Upload response did not contain a file URL');
    }
    return url;
  }

  // ── Step 2: Create library entry ─────────────────────────────────────────
  /// POST institute/library/create
  Future<void> createLibraryEntry({
    required String tenantId,
    required String title,
    required String description,
    required int classNo,
    required String subjectId,
    required String topicId,
    required List<String> batchIds,
    required List<String> studentIds, // pass [] if no students selected
    required int availableFrom,       // epoch ms
    required int availableUntil,      // epoch ms
    required String attachmentUrl,
    String status = 'Active',
  }) async {
    await _api.post(
      'institue/library/create',
      body: {
        'tenantId': tenantId,
        'title': title,
        'description': description,
        'classNo': classNo,
        'subjectId': subjectId,
        'topicId': topicId,
        'batchIds': batchIds,
        'studentIds': studentIds,
        'availableFrom': availableFrom,
        'availableUntil': availableUntil,
        'attachmentUrl': [
          {'url': attachmentUrl}
        ],
        'status': status,
      },
    );
  }

  // ── Fetch students by batchCode ──────────────────────────────────────────
  /// GET /student/list?page=1&limit=100&batchCode=xxx
  Future<List<StudentModel>> fetchStudents({
    required String batchCode,
    required String tenantId,

    int page = 1,
    int limit = 150,
  }) async {
    final response = await _api.post(
      '/student/list',
      queryParameters: {
        'page': page,
        'limit': limit,
        'batchCode': batchCode,
      },
      body: {
        "tenantId": tenantId
      }
    );

    final List<dynamic> data = response['data'] ?? [];
    return data
        .map((e) => StudentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

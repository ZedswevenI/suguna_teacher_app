import 'dart:convert';

import '../constants/api_constants.dart';
import '../models/task_model.dart';
import 'api_service.dart';
class TaskListResponse {
  final List<Task> tasks;
  final int page;
  final int count;

  TaskListResponse({
    required this.tasks,
    required this.page,
    required this.count,
  });
}
class TaskService {
  final ApiService _apiService = ApiService();


  Future<TaskListResponse> getTasks({
    required String tenantId,
    required String staffId,
    required int page,
    int limit = 10,
  }) async {
    try {
      final response = await _apiService.post(
          'teacher/task/list?page=$page&limit=$limit',
          body: {
            'entiId': tenantId,
            'staffId': staffId,
          }
      );
      if (response['status'] == true) {
        final tasks = (response['data'] as List)
            .map((e) => Task.fromJson(e))
            .toList();
        return TaskListResponse(
          tasks: tasks,
          page: response['page'],
          count: response['count'],
        );
      } else {
        throw Exception(response['message'] ?? 'Failed to fetch tasks');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Task> markInProgress({
    required String tenantId,
    required String taskId,
  }) async {
    try {
      final response = await _apiService.post(
        'teacher/task/mark-in-progress',
        body: {
          'tenantId': tenantId,
          'taskId': taskId,
        },
      );
      if (response['status'] == true) {
        return Task.fromJson(response['data']);
      }
      throw Exception(response['message'] ?? 'Failed to mark in progress');
    } catch (e) {
      rethrow;
    }
  }

  Future<Task> updateStatus({
    required String tenantId,
    required String taskId,
    required String userId,
    required String status,
    String? remarks,
  }) async {
    try {
      final response = await _apiService.post(
        'teacher/task/update-status',
        body: {
          'tenantId': tenantId,
          'taskId': taskId,
          'userId': userId,
          'status': status,
          if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
        },
      );
      if (response['status'] == true) {
        return Task.fromJson(response['data']);
      }
      throw Exception(response['message'] ?? 'Failed to update status');
    } catch (e) {
      rethrow;
    }
  }



  Future<String> downloadUrl({
    required String url
  }) async {
    try {
      final signedResponse = await _apiService.post(
        'assignment/question/image/download',
        body:{
          "url": url,
        },
      );
      if (signedResponse['status'] != true) Exception(signedResponse['message'] ?? 'Failed to update status') ;
      return signedResponse['url'];
    } catch (e) {
      rethrow;
    }
  }
}
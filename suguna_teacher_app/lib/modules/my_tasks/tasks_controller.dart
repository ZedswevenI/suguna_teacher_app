// tasks_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/models/task_model.dart';
import '../../core/services/TaskService.dart';
import '../../core/services/auth_service.dart';
import '../components/app_snackbar.dart';
// tasks_controller.dart

class TasksController extends GetxController {
  final TaskService _taskService = TaskService();
  final AuthService _authService = AuthService();

  final RxList<Task> tasks = <Task>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isFetchingMore = false.obs;
  final RxBool hasMore = true.obs;
  final RxString errorMessage = ''.obs;

  // Track loading state per taskId for button loaders
  final RxSet<String> loadingTaskIds = <String>{}.obs;

  int _currentPage = 1;
  static const int _limit = 10;

  String? get tenantId => _authService.getUserData()?['tenantId'] as String?;
  String? get userId => _authService.getUserData()?['staffId'] as String?;

  @override
  void onInit() {
    super.onInit();
    fetchTasks();
  }

  Future<void> fetchTasks({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      hasMore.value = true;
      tasks.clear();
    }
    if (!hasMore.value || isFetchingMore.value || isLoading.value) return;

    try {
      _currentPage == 1
          ? isLoading.value = true
          : isFetchingMore.value = true;

      errorMessage.value = '';

      final response = await _taskService.getTasks(
        tenantId: tenantId ?? '',
        staffId: userId ?? '',
        page: _currentPage,
        limit: _limit,
      );

      tasks.addAll(response.tasks);
      hasMore.value = response.tasks.length >= _limit;
      if (hasMore.value) _currentPage++;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      isFetchingMore.value = false;
    }
  }

  Future<void> refresh() => fetchTasks(refresh: true);

  // ── Mark In Progress ───────────────────────────────────────────────────────
  Future<void> markInProgress(String taskId) async {
    if (loadingTaskIds.contains(taskId)) return;

    try {
      loadingTaskIds.add(taskId);

      final updatedTask = await _taskService.markInProgress(
        tenantId: tenantId ?? '',
        taskId: taskId,
      );

      _replaceTask(taskId, updatedTask);
    } catch (e) {
      AppSnackbar.show(e.toString(),type: SnackType.error);

    } finally {
      loadingTaskIds.remove(taskId);
    }
  }

  Future<String> getUrl(String url) async {
    try {
      final updatedTask = await _taskService.downloadUrl(url: url);
      return updatedTask;
    } catch (e) {
  return "";
    } finally {
      return "";
    }
  }

  // ── Update Status (Complete / Delayed with remarks) ───────────────────────
  Future<void> updateStatus({
    required String taskId,
    required String status,
    String? remarks,
  }) async {
    if (loadingTaskIds.contains(taskId)) return;

    try {
      loadingTaskIds.add(taskId);

      final updatedTask = await _taskService.updateStatus(
        tenantId: tenantId ?? '',
        taskId: taskId,
        userId: userId ?? '',
        status: status,
        remarks: remarks,
      );

      _replaceTask(taskId, updatedTask);
      Get.back(); // close bottom sheet if open
      AppSnackbar.show('Task updated successfully');
    } catch (e) {
      AppSnackbar.show(e.toString(),type: SnackType.error);
    } finally {
      loadingTaskIds.remove(taskId);
    }
  }

  // Replace the updated task in-place without refetching
  void _replaceTask(String taskId, Task updatedTask) {
    final index = tasks.indexWhere((t) => t.taskId == taskId);
    if (index != -1) {
      tasks[index] = updatedTask;
      tasks.refresh();
    }
  }
}
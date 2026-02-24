import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/batch_service.dart';
import 'package:suguna_teachers_app/core/services/subject_service.dart';
import 'package:suguna_teachers_app/core/services/assignment_service.dart';
import 'package:suguna_teachers_app/main.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/models/assignment_models.dart';
import '../../components/app_snackbar.dart';
import '../../components/confirmation_dialogue.dart';
import '../views/assignment_topic_view.dart';

class AssignmentControlController extends GetxController {
  final SubjectService _subjectService = SubjectService();
  final BatchService _batchService = BatchService();
  final AssignmentService _assignmentService = AssignmentService();
  final AuthService _authService = AuthService();

  static AssignmentControlController get to => Get.find();

  var isLoading = false.obs;
  var isLoadingSubjects = false.obs;
  var isLoadingBatches = false.obs;
  var isLoadingTopics = false.obs;


  // Dropdown Lists
  var subjects = <SubjectModel>[].obs;
  var batches = <BatchModel>[].obs;
  var filteredBatch = <BatchModel>[].obs;
  var topics = <TopicModel>[].obs;
  TopicModel? selectedTopic;
  var topicsWithTests = <String>{}.obs; // Track which topics have tests

  // Selected Values
  var selectedSubject = Rxn<SubjectModel>();
  var selectedBatch = Rxn<BatchModel>();
  final selectedClass = RxnString();
  final classes = <String>[].obs;   // Example: ["10", "11", "12"]


  // Assignment Items
  var assignmentItems = <AssignmentItem>[].obs;

  String? get tenantId {
    final userData = _authService.getUserData();
    return userData?['tenantId'] as String?;
  }

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    await Future.wait([loadSubjects(), loadBatches()]);
  }

  void onClassSelected(String? value) {
    selectedClass.value = value;
  }

  Future<void> loadSubjects() async {
    classes.value = ["6", "7", "8","9", "10", "11", "12", "13"];

    final entiId = tenantId;
    if (entiId == null) {
      Get.snackbar(
        'Error',
        'Tenant ID not found. Please login again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoadingSubjects.value = true;
      final response = await _subjectService.listSubjects(entiId: entiId);

      if (response['status'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'] as List<dynamic>;
        subjects.value = data
            .map((json) => SubjectModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      AppSnackbar.show( 'Failed to load subjects: ${e.toString()}', type: SnackType.error);
    } finally {
      isLoadingSubjects.value = false;
    }
  }

  Future<void> loadBatches() async {
    final entiId = tenantId;
    if (entiId == null) {
      Get.snackbar(
        'Error',
        'Tenant ID not found. Please login again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoadingBatches.value = true;
      final response = await _batchService.listBatches(entiId: entiId);

      if (response['status'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'] as List<dynamic>;
        batches.value = data
            .map((json) => BatchModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      AppSnackbar.show( 'Failed to load batches: ${e.toString()}', type: SnackType.error);
    } finally {
      isLoadingBatches.value = false;
    }
  }

  void onSubjectSelected(SubjectModel? subject) {
    selectedSubject.value = subject;
    if (subject != null) {
      // Clear selected batch and topics when subject changes
      selectedBatch.value = null;
      topics.clear();
      assignmentItems.clear();
      filteredBatch.value = batches.where((batch) {
        return batch.classNo.toString() == selectedClass.value.toString();
      }).toList();
    } else {
      selectedBatch.value = null;
      topics.clear();
      assignmentItems.clear();
    }
  }

  void onBatchSelected(BatchModel? batch) {
    selectedBatch.value = batch;
    if (batch == null) {
      // Clear topics if batch is deselected
      topics.clear();
      assignmentItems.clear();
    }
  }

  String? validateForm() {
    if (selectedSubject.value == null) {
      return 'Please select a subject';
    }
    if (selectedBatch.value == null) {
      return 'Please select a batch';
    }
    return null;
  }

  void submit() {
    final validationError = validateForm();
    if (validationError != null) {
      Get.snackbar(
        'Validation Error',
        validationError,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.errorContainer,
        colorText: Get.theme.colorScheme.onErrorContainer,
      );

      return;
    }
    RouteConfig.router.push(AppRoutes.assignmentTopics);
    // Load topics when submit is clicked
    loadTopics();
  }

  Future<void> loadTopics() async {
    final entiId = tenantId;
    final subject = selectedSubject.value;
    final batch = selectedBatch.value;

    if (entiId == null || subject == null || batch == null) {
      return;
    }
    // Prevent duplicate API calls if already loading
    if (isLoadingTopics.value) {
      return;
    }

    try {
      isLoadingTopics.value = true;
      final response = await _assignmentService.getEnabledTopics(
        entiId: entiId,
        batchId: batch.batchId,
        classNo: int.parse(selectedClass.value ?? '0'),
        subjectId: subject.id,
      );

      if (response['status'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'] as List<dynamic>;
        topics.value = data
            .map((json) => TopicModel.fromJson(json as Map<String, dynamic>))
            .toList();

        // Check which topics have tests (enabledTestCount > 0)
        topicsWithTests.clear();
        topicsWithTests.addAll(
          topics
              .where((topic) => topic.enabledTestCount > 0)
              .map((topic) => topic.topicId),
        );
      }
    } catch (e) {
      AppSnackbar.show( 'Failed to load topics: ${e.toString()}', type: SnackType.error);
    } finally {
      isLoadingTopics.value = false;
    }
  }

  Future<void> _checkTopicsForTests(TopicModel topic) async {
    final entiId = tenantId;
    final subject = selectedSubject.value;
    final batch = selectedBatch.value;

    if (entiId == null || subject == null || batch == null) {
      return;
    }

    try {
      final response = await _assignmentService.listAssignments(
        entiId: entiId,
        // batchId: batch.id,
        classNo: batch.classNo,
        subjectId: subject.id,
        topicId: topic.topicId,
      );

      final enableResponse = await _assignmentService.enableAssignmentsToBatch(
        url: topic.enabled
            ? ApiConstants.disableAssignmentsToBatch
            : ApiConstants.enableAssignmentsToBatch,
        data:  topic.enabled ? disablePayload(
          response: response,
          batchId: selectedBatch.value?.batchId ?? '',
        ) : buildTestsPayload(
          response: response,
          batchId: selectedBatch.value?.batchId ?? '',
        ),
      );
      if (enableResponse['status'] == true &&
          enableResponse['status'] != null) {
        isLoadingTopics.value = false;
        loadTopics();
        AppSnackbar.show( enableResponse['message'], type: SnackType.success);
      }
    } catch (e) {
      AppSnackbar.show( 'Failed to enable topics: ${e.toString()}', type: SnackType.error);

      // Silently fail for individual topic checks
    }
  }

  Map<String, dynamic> disablePayload({
    required Map<String, dynamic> response,
    required String batchId,
  }) {
    final List<dynamic> dataList = response['data'] ?? [];

    if (dataList.isEmpty) {
      return {};
    }

    final firstItem = dataList.first;

    return {
      "entiId": firstItem['tenantId'],
      "batchId": batchId,
      "subjectId": firstItem['subjectId']?['_id'],
      "classNo": firstItem['classNo'],
      "testIds": dataList.map((item) {
        return item['testId'];
      }).toList(),
    };
  }

  Map<String, dynamic> buildTestsPayload({
    required Map<String, dynamic> response,
    required String batchId,
  }) {
    final List<dynamic> dataList = response['data'] ?? [];

    if (dataList.isEmpty) {
      return {};
    }

    final firstItem = dataList.first;

    return {
      "entiId": firstItem['tenantId'],
      "batchId": batchId,
      "subjectId": firstItem['subjectId']?['_id'],
      "classNo": firstItem['classNo'],
      "tests": dataList.map((item) {
        return {"testId": item['testId'], "testNo": item['testNo']};
      }).toList(),
    };
  }

  bool topicHasTests(String topicId) {
    return topicsWithTests.contains(topicId);
  }

  void toggleCompletion(TopicModel item) {
    if (item.enabled) {
      showDisableConfirmationDialog(
        onConfirm: () {
          _checkTopicsForTests(item);
        },
      );
    } else {
      showCommonDialog(
        title: "Enable assignment",
        message:
            "Are you sure you want enable this ${item.topicName} topic assignments?",
        confirmText: "Yes",
        cancelText: "Cancel",
        onConfirm: () {
          _checkTopicsForTests(item);
        },
      );
    }
  }

  void refreshAssignments() {
    // Refresh assignments if needed
  }

  void navigateToEnableTestByTopics(TopicModel topic) {
    if (!topic.enabled) {
      AppSnackbar.show( 'Topic is not enabled to view assignment', type: SnackType.error);
      return;
    }

    final subject = selectedSubject.value!;
    final batch = selectedBatch.value!;

    // Store the data to pass to the next page
    // Get.put({
    //   'subjectId': subject.id,
    //   'batchId': batch.id,
    //   'topicId': topic.topicId,
    //   'classNo': batch.classNo,
    // }, tag: 'enableTestByTopicsData');

    // Navigate to enable test by topics page using GoRouter
    try {
      selectedTopic = topic;
      RouteConfig.router.push(AppRoutes.enableTestByTopics);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to navigate: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

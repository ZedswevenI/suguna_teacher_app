import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/batch_service.dart';
import 'package:suguna_teachers_app/core/services/subject_service.dart';
import 'package:suguna_teachers_app/core/services/assignment_service.dart';

class SubjectModel {
  final String id;
  final String subjectCode;
  final String subjectName;
  final String category;

  SubjectModel({
    required this.id,
    required this.subjectCode,
    required this.subjectName,
    required this.category,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['_id'] ?? '',
      subjectCode: json['subjectCode'] ?? '',
      subjectName: json['subjectName'] ?? '',
      category: json['category'] ?? '',
    );
  }
}

class BatchModel {
  final String id;
  final String batchName;
  final String batchCode;
  final int classNo;
  final String programName;
  final String centerName;

  BatchModel({
    required this.id,
    required this.batchName,
    required this.batchCode,
    required this.classNo,
    required this.programName,
    required this.centerName,
  });

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    return BatchModel(
      id: json['_id'] ?? json['batchId'] ?? '',
      batchName: json['batchName'] ?? '',
      batchCode: json['batchCode'] ?? '',
      classNo: json['classNo'] ?? 0,
      programName: json['programName'] ?? '',
      centerName: json['centerName'] ?? '',
    );
  }
}

class TopicModel {
  final String topicId;
  final String topicName;
  final String topicCode;
  final bool enabled;
  final int enabledTestCount;

  TopicModel({
    required this.topicId,
    required this.topicName,
    required this.topicCode,
    required this.enabled,
    required this.enabledTestCount,
  });

  factory TopicModel.fromJson(Map<String, dynamic> json) {
    return TopicModel(
      topicId: json['topicId'] ?? '',
      topicName: json['topicName'] ?? '',
      topicCode: json['topicCode'] ?? '',
      enabled: json['enabled'] ?? false,
      enabledTestCount: json['enabledTestCount'] ?? 0,
    );
  }
}

class TopicsListController extends GetxController {
  final SubjectService _subjectService = SubjectService();
  final BatchService _batchService = BatchService();
  final AssignmentService _assignmentService = AssignmentService();
  final AuthService _authService = AuthService();



  var isLoading = false.obs;
  var isLoadingSubjects = false.obs;
  var isLoadingBatches = false.obs;
  var isLoadingTopics = false.obs;

  // Dropdown Lists
  var subjects = <SubjectModel>[].obs;
  var batches = <BatchModel>[].obs;
  var topics = <TopicModel>[].obs;
  var topicsWithTests = <String>{}.obs; // Track which topics have tests

  // Selected Values
  var selectedSubject = Rxn<SubjectModel>();
  var selectedBatch = Rxn<BatchModel>();

  String? get tenantId {
    final userData = _authService.getUserData();
    return userData?['tenantId'] as String?;
  }

  @override
  void onInit() {
    super.onInit();
    _checkTopicsForTests();
  }

  Future<void> loadSubjects() async {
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
      Get.snackbar(
        'Error',
        'Failed to load subjects: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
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
      Get.snackbar(
        'Error',
        'Failed to load batches: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingBatches.value = false;
    }
  }

  void onSubjectSelected(SubjectModel? subject) {
    selectedSubject.value = subject;
    if (subject != null) {
      // Load batches when subject is selected
      loadBatches();
      // Clear selected batch and topics when subject changes
      selectedBatch.value = null;
      topics.clear();
    } else {
      selectedBatch.value = null;
      topics.clear();
    }
  }

  void onBatchSelected(BatchModel? batch) {
    selectedBatch.value = batch;
    if (batch != null && selectedSubject.value != null) {
      // Load topics when batch is selected
      loadTopics();
    } else {
      topics.clear();
    }
  }

  Future<void> loadTopics() async {
    final entiId = tenantId;
    final subject = selectedSubject.value;
    final batch = selectedBatch.value;

    if (entiId == null || subject == null || batch == null) {
      return;
    }

    try {
      isLoadingTopics.value = true;
      final response = await _assignmentService.getEnabledTopics(
        entiId: entiId,
        batchId: batch.id,
        classNo: batch.classNo,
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

        // Also check topics that might have tests by calling API for each topic
        _checkTopicsForTests();
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load topics: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingTopics.value = false;
    }
  }

  Future<void> _checkTopicsForTests() async {
    final entiId = tenantId;
    final subject = selectedSubject.value;
    final batch = selectedBatch.value;

    if (entiId == null || subject == null || batch == null) {
      return;
    }

    // Check each topic to see if it has tests
    for (final topic in topics) {
      try {
        final response = await _assignmentService.getEnabledTestsByTopic(
          entiId: entiId,
          batchId: batch.id,
          classNo: batch.classNo,
          subjectId: subject.id,
          topicId: topic.topicId,
        );

        if (response['status'] == true && response['data'] != null) {
          final List<dynamic> testData = response['data'] as List<dynamic>;
          if (testData.isNotEmpty) {
            topicsWithTests.add(topic.topicId);
          }
        }
      } catch (e) {
        // Silently fail for individual topic checks
      }
    }
  }

  bool topicHasTests(String topicId) {
    return topicsWithTests.contains(topicId);
  }

  void navigateToEnableTestByTopics(TopicModel topic) {
    if (selectedSubject.value == null || selectedBatch.value == null) {
      Get.snackbar(
        'Error',
        'Please select subject and batch',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final subject = selectedSubject.value!;
    final batch = selectedBatch.value!;

    // Store the data to pass to the next page
    Get.put({
      'subjectId': subject.id,
      'batchId': batch.id,
      'topicId': topic.topicId,
      'classNo': batch.classNo,
    }, tag: 'enableTestByTopicsData');
    // Navigate to enable test by topics page using GoRouter
    try {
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

import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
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

class TestModel {
  final String testId;
  final String testName;
  final String testCode;
  final bool enabled;
  final String? description;
  final int? testNo;

  TestModel({
    required this.testId,
    required this.testName,
    required this.testCode,
    required this.enabled,
    this.description,
    this.testNo,
  });

  factory TestModel.fromJson(Map<String, dynamic> json) {
    return TestModel(
      testId: json['testId'] ?? json['_id'] ?? '',
      testName: json['testName'] ?? '',
      testCode: json['testCode'] ?? '',
      enabled: json['enabled'] ?? false,
      description: json['description'] as String?,
      testNo: json['testNo'] as int?,
    );
  }

  TestModel copyWith({
    String? testId,
    String? testName,
    String? testCode,
    bool? enabled,
    String? description,
    int? testNo,
  }) {
    return TestModel(
      testId: testId ?? this.testId,
      testName: testName ?? this.testName,
      testCode: testCode ?? this.testCode,
      enabled: enabled ?? this.enabled,
      description: description ?? this.description,
      testNo: testNo ?? this.testNo,
    );
  }
}

class EnableTestByTopicsController extends GetxController {
  final AssignmentService _assignmentService = AssignmentService();
  final AuthService _authService = AuthService();

  var isLoadingTests = false.obs;
  var tests = <TestModel>[].obs;
  var togglingTestIds = <String>{}.obs; // Track which tests are being toggled

  // IDs from previous page
  String? subjectId;
  String? batchId;
  String? topicId;
  int? classNo;

  String? get tenantId {
    final userData = _authService.getUserData();
    return userData?['tenantId'] as String?;
  }

  String? get userId {
    final userData = _authService.getUserData();
    return userData?['userId'] as String?;
  }

  @override
  void onInit() {
    super.onInit();
    // Check if data was passed from previous page
    if (Get.isRegistered(tag: 'enableTestByTopicsData')) {
      final data = Get.find<Map<String, dynamic>>(
        tag: 'enableTestByTopicsData',
      );
      subjectId = data['subjectId'] as String?;
      batchId = data['batchId'] as String?;
      topicId = data['topicId'] as String?;
      classNo = data['classNo'] as int?;

      // Remove the temporary data
      Get.delete<Map<String, dynamic>>(tag: 'enableTestByTopicsData');

      // Load tests automatically
      if (subjectId != null &&
          batchId != null &&
          topicId != null &&
          classNo != null) {
        loadTests();
      }
    }
  }

  Future<void> loadTests() async {
    final entiId = tenantId;

    if (entiId == null ||
        subjectId == null ||
        batchId == null ||
        topicId == null ||
        classNo == null) {
      Get.snackbar(
        'Error',
        'Missing required data. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Prevent duplicate API calls if already loading
    if (isLoadingTests.value) {
      return;
    }

    try {
      isLoadingTests.value = true;
      final response = await _assignmentService.getEnabledTestsByTopic(
        entiId: entiId,
        batchId: batchId!,
        classNo: classNo!,
        subjectId: subjectId!,
        topicId: topicId!,
      );

      if (response['status'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'] as List<dynamic>;
        tests.value = data
            .map((json) => TestModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load tests: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingTests.value = false;
    }
  }

  Future<void> toggleTest(TestModel test) async {
    final entiId = tenantId;
    final userIdValue = userId;

    if (entiId == null ||
        subjectId == null ||
        batchId == null ||
        classNo == null ||
        userIdValue == null) {
      Get.snackbar(
        'Error',
        'Missing required data. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Prevent duplicate API calls if already toggling this test
    if (togglingTestIds.contains(test.testId)) {
      return;
    }

    try {
      togglingTestIds.add(test.testId);
      final newEnabledState = !test.enabled;

      if (newEnabledState) {
        // Enable test - call enableAssignmentsToBatch
        final testsList = [
          {'testId': test.testId, 'testNo': test.testNo ?? 0},
        ];

        final response = await _assignmentService.enableAssignmentsToBatch(
          entiId: entiId,
          batchId: batchId!,
          classNo: classNo!,
          subjectId: subjectId!,
          tests: testsList,
        );

        if (response['status'] == true) {
          // Update test state in the list
          final index = tests.indexWhere((t) => t.testId == test.testId);
          if (index != -1) {
            tests[index] = test.copyWith(enabled: true);
          }
          Get.snackbar(
            'Success',
            'Test enabled successfully',
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          Get.snackbar(
            'Error',
            response['message'] ?? 'Failed to enable test',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } else {
        // Disable test - call disableAssignmentsToBatch
        final response = await _assignmentService.disableAssignmentsToBatch(
          entiId: entiId,
          userId: userIdValue,
          batchId: batchId!,
          subjectId: subjectId!,
          testIds: [test.testId],
        );

        if (response['status'] == true) {
          // Update test state in the list
          final index = tests.indexWhere((t) => t.testId == test.testId);
          if (index != -1) {
            tests[index] = test.copyWith(enabled: false);
          }
          Get.snackbar(
            'Success',
            'Test disabled successfully',
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          Get.snackbar(
            'Error',
            response['message'] ?? 'Failed to disable test',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to toggle test: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      togglingTestIds.remove(test.testId);
    }
  }
}

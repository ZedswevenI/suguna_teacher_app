import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/assignment_service.dart';
import 'package:suguna_teachers_app/modules/assignment_control/controllers/assignment_control_controller.dart';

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
  final String topicId;
  final String topicName;
  final String? topicCode;

  final String subTopicId;
  final String subTopicName;
  final String? subTopicCode;

  final String categoryId;
  final String examCategory;
  final String examCategoryCode;

  final String subCategoryId;
  final String examSubCategory;
  final String examSubCategoryCode;

  final String testId;
  final int testNo;
  final String testCode;

  TestModel({
    required this.topicId,
    required this.topicName,
    this.topicCode,
    required this.subTopicId,
    required this.subTopicName,
    this.subTopicCode,
    required this.categoryId,
    required this.examCategory,
    required this.examCategoryCode,
    required this.subCategoryId,
    required this.examSubCategory,
    required this.examSubCategoryCode,
    required this.testId,
    required this.testNo,
    required this.testCode,
  });

  factory TestModel.fromJson(Map<String, dynamic> json) {
    return TestModel(
      topicId: json['topicId'] ?? '',
      topicName: json['topicName'] ?? '',
      topicCode: json['topicCode'],

      subTopicId: json['subTopicId'] ?? '',
      subTopicName: json['subTopicName'] ?? '',
      subTopicCode: json['subTopicCode'],

      categoryId: json['categoryId'] ?? '',
      examCategory: json['examCategory'] ?? '',
      examCategoryCode: json['examCategoryCode'] ?? '',

      subCategoryId: json['subCategoryId'] ?? '',
      examSubCategory: json['examSubCategory'] ?? '',
      examSubCategoryCode: json['examSubCategoryCode'] ?? '',

      testId: json['testId'] ?? '',
      testNo: int.tryParse(json['testNo']?.toString() ?? '0') ?? 0,
      testCode: json['testCode'] ?? '',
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

    // final data = Get.find<Map<String, dynamic>>(
    //   tag: 'enableTestByTopicsData',
    // );
    // print("Came hrer ${data}");

    // Check if data was passed from previous page
    // if (Get.isRegistered(tag: 'enableTestByTopicsData')) {
    //   final data = Get.find<Map<String, dynamic>>(
    //     tag: 'enableTestByTopicsData',
    //   );
    //   subjectId = data['subjectId'] as String?;
    //   batchId = data['batchId'] as String?;
    //   topicId = data['topicId'] as String?;
    //   classNo = data['classNo'] as int?;
    //
    //   // Remove the temporary data
    //   Get.delete<Map<String, dynamic>>(tag: 'enableTestByTopicsData');
    //
    //   // Load tests automatically
    //   if (subjectId != null &&
    //       batchId != null &&
    //       topicId != null &&
    //       classNo != null) {
    //
    //   }
    // }
    loadTests();
  }

  Future<void> loadTests() async {
    final entiId = tenantId;

    // if (entiId == null ||
    //     subjectId == null ||
    //     batchId == null ||
    //     topicId == null ||
    //     classNo == null) {
    //   Get.snackbar(
    //     'Error',
    //     'Missing required data. Please try again.',
    //     snackPosition: SnackPosition.BOTTOM,
    //   );
    //   return;
    // }

    // Prevent duplicate API calls if already loading
    if (isLoadingTests.value) {
      return;
    }

    try {
      isLoadingTests.value = true;
      final response = await _assignmentService.getEnabledTestsByTopic(
        entiId: tenantId ?? '',
        batchId: AssignmentControlController.to.selectedBatch.value?.batchId ?? '',
        classNo: int.parse(AssignmentControlController.to.selectedClass.value ?? '0'),
        subjectId: AssignmentControlController.to.selectedSubject.value?.id ?? '',
        topicId: AssignmentControlController.to.selectedTopic?.topicId ?? '',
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
}

import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/batch_service.dart';
import 'package:suguna_teachers_app/core/services/subject_service.dart';
import 'package:suguna_teachers_app/core/services/assignment_service.dart';

class AssignmentItem {
  final int phase;
  final String chapter;
  final String topicGroup;
  final bool isCompleted;

  AssignmentItem({
    required this.phase,
    required this.chapter,
    required this.topicGroup,
    this.isCompleted = false,
  });
}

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

class AssignmentControlController extends GetxController {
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

  // Selected Values
  var selectedSubject = Rxn<SubjectModel>();
  var selectedBatch = Rxn<BatchModel>();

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
      // Clear selected batch and topics when subject changes
      selectedBatch.value = null;
      topics.clear();
      assignmentItems.clear();
    } else {
      // Clear everything if subject is deselected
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
        batchId: batch.id,
        classNo: batch.classNo,
        subjectId: subject.id,
      );

      if (response['status'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'] as List<dynamic>;
        topics.value = data
            .map((json) => TopicModel.fromJson(json as Map<String, dynamic>))
            .toList();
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

  Future<void> loadAssignments() async {
    try {
      isLoading.value = true;
      // TODO: Load assignments from API
      await Future.delayed(
        const Duration(milliseconds: 500),
      ); // Simulate API call

      // Sample data based on the design
      assignmentItems.value = [
        // Phase 1
        AssignmentItem(
          phase: 1,
          chapter: 'Euclid Geometry(9)',
          topicGroup: 'Euclid Geometry',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 1,
          chapter: 'Lines And Angles(9)',
          topicGroup: 'Lines And Angles',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 1,
          chapter: 'NISL(9)',
          topicGroup: 'Irrational Numbers And Indices',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 1,
          chapter: 'NISL(9)',
          topicGroup: 'Logarithm',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 1,
          chapter: 'NISL(9)',
          topicGroup: 'Review Of Numbers',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 1,
          chapter: 'NISL(9)',
          topicGroup: 'Surds',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 1,
          chapter: 'Polynomials(9)',
          topicGroup: 'Polynomials',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 1,
          chapter: 'Polynomials(9)',
          topicGroup: 'Theorems Related To Polynomials',
          isCompleted: true,
        ),
        // Phase 2
        AssignmentItem(
          phase: 2,
          chapter: 'Co-Ordinate Geometry-1(9)',
          topicGroup: 'Co-Ordinate Geometry',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 2,
          chapter: 'Heron\'s Formula(9)',
          topicGroup: 'Heron\'s Formula',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 2,
          chapter: 'LETV-1(9)',
          topicGroup: 'INTRODUCTION TO LINEAR EQUATIONS IN',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 2,
          chapter: 'LETV-1(9)',
          topicGroup: 'Introduction To Linear Equations In Two',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 2,
          chapter: 'LETV-1(9)',
          topicGroup: 'Solution Of Linear Equations In Two',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 2,
          chapter: 'Triangles(9)',
          topicGroup: 'Inequalities Of Triangles',
          isCompleted: true,
        ),
        AssignmentItem(
          phase: 2,
          chapter: 'Triangles(9)',
          topicGroup: 'Properties Of Triangles',
          isCompleted: true,
        ),
      ];

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to load assignments: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void toggleCompletion(AssignmentItem item) {
    final index = assignmentItems.indexWhere(
      (element) =>
          element.phase == item.phase &&
          element.chapter == item.chapter &&
          element.topicGroup == item.topicGroup,
    );
    if (index != -1) {
      assignmentItems[index] = AssignmentItem(
        phase: item.phase,
        chapter: item.chapter,
        topicGroup: item.topicGroup,
        isCompleted: !item.isCompleted,
      );
    }
  }

  void refreshAssignments() {
    loadAssignments();
  }
}

import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/batch_service.dart';
import 'package:suguna_teachers_app/core/services/assignment_service.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/models/assignment_models.dart';
import '../../components/app_snackbar.dart';
import '../../components/confirmation_dialogue.dart';

class AssignmentControlController extends GetxController {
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
    final tenantIdValue = tenantId;
    final userData = _authService.getUserData();
    final staffId = userData?['staffId'] as String?;

    if (tenantIdValue == null || staffId == null) {
      AppSnackbar.show('User data not found. Please login again.', type: SnackType.error);
      return;
    }

    try {
      isLoading.value = true;
      isLoadingSubjects.value = true;
      isLoadingBatches.value = true;

      final response = await _batchService.getStaffMaps(
        tenantId: tenantIdValue,
        staffId: staffId,
      );

      if (response['status'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;

        // Load Classes
        if (data['classes'] != null) {
          final List<dynamic> classList = data['classes'] as List<dynamic>;
          classes.value = classList.map((e) => e['classNo'].toString()).toSet().toList();
          classes.sort((a, b) => int.parse(a).compareTo(int.parse(b)));
        }

        // Load all batches assigned to teacher
        if (data['batches'] != null) {
          final List<dynamic> batchList = data['batches'] as List<dynamic>;
          batches.value = batchList.map((json) {
            return BatchModel(
              id: json['batchId'] ?? '',
              batchName: json['batchName'] ?? '',
              batchCode: json['batchCode'] ?? '',
              programId: json['programId'] ?? '',
              classNo: json['classNo'] ?? 0,
              batchId: json['batchId'] ?? '',
              programName: json['programName'] ?? '',
              centerName: json['centerName'] ?? '',
              staffMap: (json['subjects'] as List<dynamic>? ?? []).map((s) => StaffMap(
                subjectId: s['subjectId'],
                subjectName: s['subjectName'],
                staffId: staffId,
              )).toList(),
            );
          }).toList();
        }

        // Load all subjects assigned to teacher
        if (data['subjects'] != null) {
          final List<dynamic> subjectList = data['subjects'] as List<dynamic>;
          subjects.value = subjectList.map((json) => SubjectModel(
            id: json['subjectId'] ?? '',
            subjectCode: '',
            subjectName: json['subjectName'] ?? '',
            category: '',
          )).toList();
        }
      }
    } catch (e) {
      AppSnackbar.show('Failed to load data: ${e.toString()}', type: SnackType.error);
    } finally {
      isLoading.value = false;
      isLoadingSubjects.value = false;
      isLoadingBatches.value = false;
    }
  }

  void onClassSelected(String? value) {
    selectedClass.value = value;
    selectedSubject.value = null;
    selectedBatch.value = null;
    filteredBatch.clear();
    topics.clear();

    if (value != null) {
      final classInt = int.tryParse(value);
      final subjectsInClass = <SubjectModel>[];
      final seenSubjectIds = <String>{};

      for (var batch in batches) {
        if (batch.classNo == classInt) {
          for (var sm in batch.staffMap ?? []) {
            if (sm.subjectId != null && !seenSubjectIds.contains(sm.subjectId)) {
              seenSubjectIds.add(sm.subjectId!);
              subjectsInClass.add(SubjectModel(
                id: sm.subjectId!,
                subjectCode: '',
                subjectName: sm.subjectName ?? 'Unknown Subject',
                category: '',
              ));
            }
          }
        }
      }
      subjects.value = subjectsInClass;
    } else {
      loadData();
    }
  }

  void onSubjectSelected(SubjectModel? subject) {
    selectedSubject.value = subject;
    selectedBatch.value = null;
    topics.clear();

    if (subject != null && selectedClass.value != null) {
      final classInt = int.tryParse(selectedClass.value!);
      filteredBatch.value = batches.where((batch) {
        final matchesClass = batch.classNo == classInt;
        final matchesSubject = (batch.staffMap ?? []).any((sm) => sm.subjectId == subject.id);
        return matchesClass && matchesSubject;
      }).toList();
    } else {
      filteredBatch.clear();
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

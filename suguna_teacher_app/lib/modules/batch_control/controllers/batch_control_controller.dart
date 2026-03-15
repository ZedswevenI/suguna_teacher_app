import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/batch_service.dart';
import 'package:suguna_teachers_app/modules/assignment_control/controllers/assignment_control_controller.dart';

import '../../../core/models/assignment_models.dart';
import '../../components/app_snackbar.dart';

class BatchControlController extends GetxController {
  final BatchService _batchService = BatchService();
  final AuthService _authService = AuthService();

  var isLoading = false.obs;
  var isLoadingSubjects = false.obs;
  var isLoadingBatches = false.obs;


  static BatchControlController get to => Get.find();

  // Action options
  final actionOptions = [
    'Student Performance Report',
    'Batch Performance Report',
    'Assignment Control',
    'Phase Plan',
    'My Library',
  ].obs;

  var selectedAction = Rxn<String>();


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
            // Adapt the new API response to BatchModel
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

        // Load all subjects assigned to teacher (initially)
        if (data['subjects'] != null) {
          final List<dynamic> subjectList = data['subjects'] as List<dynamic>;
          subjects.value = subjectList.map((json) => SubjectModel(
            id: json['subjectId'] ?? '',
            subjectCode: '', // Not provided in this endpoint
            subjectName: json['subjectName'] ?? '',
            category: '', // Not provided in this endpoint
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
    assignmentItems.clear();

    if (value != null) {
      // Filter subjects to only those taught by teacher in the selected class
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
      // Re-populate with all teacher subjects if class is deselected
      // However, usually we keep subjects filtered until class is selected.
      // For now, let's just clear it or reload all.
      loadData(); // Or just clear
    }
  }

  void onSubjectSelected(SubjectModel? subject) {
    selectedSubject.value = subject;
    selectedBatch.value = null;
    assignmentItems.clear();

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
      // Validation error will be handled in the widget
      return;
    }

    // Navigate based on selected action
    final action = selectedAction.value!;

    switch (action) {
      case 'Student Performance Report':
        RouteConfig.router.push(AppRoutes.studentPerformanceReport);
        break;
      case 'Batch Performance Report':
        RouteConfig.router.push(AppRoutes.batchPerformanceReport);
        break;
      case 'Assignment Control':
        // Prepare AssignmentControlController state
        try {
          final assignmentController = Get.find<AssignmentControlController>();
          assignmentController.selectedClass.value = selectedClass.value;
          assignmentController.selectedSubject.value = selectedSubject.value;
          assignmentController.selectedBatch.value = selectedBatch.value;
          assignmentController.batches.value = batches;
          assignmentController.filteredBatch.value = filteredBatch;

          // Navigate directly to topics and load them
          RouteConfig.router.push(AppRoutes.assignmentTopics);
          assignmentController.loadTopics();
        } catch (e) {
          // If not found, we might need to navigate to assignmentControl first or put the controller
          RouteConfig.router.push(AppRoutes.assignmentControl);
        }
        break;
      case 'Phase Plan':
        RouteConfig.router.push(AppRoutes.phasePlan);
        break;
      case 'My Library':
        RouteConfig.router.push(AppRoutes.myLibrary);
        break;
    }
  }

  void resetForm() {
    selectedAction.value = null;
    selectedBatch.value = null;
    selectedSubject.value = null;
  }
}

import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/batch_service.dart';
import 'package:suguna_teachers_app/core/services/subject_service.dart';

import '../../../core/models/assignment_models.dart';
import '../../components/app_snackbar.dart';

class BatchControlController extends GetxController {
  final SubjectService _subjectService = SubjectService();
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
        RouteConfig.router.push(AppRoutes.assignmentControl);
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

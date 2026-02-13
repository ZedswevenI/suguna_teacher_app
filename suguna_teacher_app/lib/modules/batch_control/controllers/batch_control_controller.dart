import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/batch_service.dart';
import 'package:suguna_teachers_app/core/services/subject_service.dart';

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

  // Batch code options - loaded from API
  var batchCodeOptions = <String>[].obs;

  var selectedBatchCode = Rxn<String>();

  // Subject options - loaded from API
  var subjectOptions = <String>[].obs;

  var selectedSubject = Rxn<String>();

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
        subjectOptions.value = data
            .map((json) => json['subjectName'] as String?)
            .whereType<String>()
            .where((name) => name.isNotEmpty)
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
        batchCodeOptions.value = data
            .map((json) => json['batchCode'] as String?)
            .whereType<String>()
            .where((code) => code.isNotEmpty)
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

  void selectAction(String? action) {
    selectedAction.value = action;
  }

  void selectBatchCode(String? batchCode) {
    selectedBatchCode.value = batchCode;
  }

  void selectSubject(String? subject) {
    selectedSubject.value = subject;
  }

  String? validateForm() {
    if (selectedAction.value == null) {
      return 'Please select an action';
    }

    if (selectedBatchCode.value == null) {
      return 'Please select a batch code';
    }

    if (selectedSubject.value == null) {
      return 'Please select a subject';
    }

    return null; // Validation passed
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
        RouteConfig.router.go(AppRoutes.studentPerformanceReport);
        break;
      case 'Batch Performance Report':
        RouteConfig.router.go(AppRoutes.batchPerformanceReport);
        break;
      case 'Assignment Control':
        RouteConfig.router.push(AppRoutes.assignmentControl);
        break;
      case 'Phase Plan':
        RouteConfig.router.go(AppRoutes.phasePlan);
        break;
      case 'My Library':
        RouteConfig.router.go(AppRoutes.myLibrary);
        break;
    }
  }

  void resetForm() {
    selectedAction.value = null;
    selectedBatchCode.value = null;
    selectedSubject.value = null;
  }
}

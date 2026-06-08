import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get_storage/get_storage.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/batch_service.dart';
import 'package:suguna_teachers_app/core/services/service_locator.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';
import 'package:suguna_teachers_app/modules/batch_control/controllers/batch_control_controller.dart';
import '../../../core/models/assignment_models.dart';
import '../../../core/models/attandace_model.dart';
import '../../../core/models/library_material_model.dart';
import '../../../core/services/library_service.dart';

class MyLibraryController extends GetxController {
  static MyLibraryController get to => Get.find();

  // ─── Services ────────────────────────────────────────────────────────────
  final BatchService _batchService = BatchService();
  final AuthService _authService = AuthService();
  final LibraryService _libraryService = LibraryService();

  // ─── Loading states ───────────────────────────────────────────────────────
  var isLoading = false.obs;
  var isUploadingFile = false.obs;
  var isLoadingStudents = false.obs;

  // ─── Form controllers ─────────────────────────────────────────────────────
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final fileNameController = TextEditingController();
  final topicController = TextEditingController();

  // ─── Observables: form values ─────────────────────────────────────────────
  var title = ''.obs;
  var description = ''.obs;
  var fileName = ''.obs;
  var topicId = ''.obs;

  // Pre-filled from BatchControlController
  var selectedBatchIds = <String>[].obs;
  var availableFrom = Rxn<DateTime>();
  var availableUntil = Rxn<DateTime>();

  // ─── File ─────────────────────────────────────────────────────────────────
  var selectedFile = Rxn<File>();
  var uploadedFileUrl = ''.obs; // result after upload

  // ─── Students ─────────────────────────────────────────────────────────────
  var students = <StudentModel>[].obs;
  var selectedStudentIds = <String>[].obs;

  // ─── Batches (for multi-select) ───────────────────────────────────────────
  var availableBatches = <BatchModel>[].obs; // BatchModel from batchService

  // ─── Library list ─────────────────────────────────────────────────────────
  var libraryItems = <LibraryMaterialModel>[].obs;
  var isLoadingList = false.obs;
  var listPage = 1;
  var listTotalPages = 1;
  var hasMorePages = false.obs;

  // ─── Derived from BatchControlController ──────────────────────────────────
  String get tenantId => _authService.getUserData()?['tenantId'] ?? '';

  String get staffId => _authService.getUserData()?['staffId'] ?? '';

  String get subjectId =>
      BatchControlController.to.selectedSubject.value?.id ?? '';

  int get classNo =>
      BatchControlController.to.selectedBatch.value?.classNo ?? 0;

  String get batchCode =>
      BatchControlController.to.selectedBatch.value?.batchCode ?? '';

  // ─── Lifecycle ────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _prefillBatch();
    loadStudentsForSelectedBatches();
    fetchLibraryList();
  }

  @override
  void onReady() {
    // TODO: implement onReady
    super.onReady();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    fileNameController.dispose();
    topicController.dispose();
    super.onClose();
  }

  // ─── Library list ─────────────────────────────────────────────────────────
  Future<void> fetchLibraryList({bool refresh = false}) async {
    if (refresh) {
      listPage = 1;
      libraryItems.clear();
    }
    try {
      isLoadingList.value = true;
      final response = await _libraryService.fetchLibraryList(
        tenantId: tenantId,
        page: listPage,
        staffId : staffId
      );
      if (response['status'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'] as List<dynamic>;
        final items = data
            .map((e) => LibraryMaterialModel.fromJson(e as Map<String, dynamic>))
            .toList();
        if (refresh) {
          libraryItems.value = items;
        } else {
          libraryItems.addAll(items);
        }
        listTotalPages = response['pages'] ?? 1;
        hasMorePages.value = listPage < listTotalPages;
      }
    } catch (e) {
      AppSnackbar.show('Failed to load library: $e', type: SnackType.error);
    } finally {
      isLoadingList.value = false;
    }
  }

  Future<void> loadNextPage() async {
    if (!hasMorePages.value || isLoadingList.value) return;
    listPage++;
    await fetchLibraryList();
  }

  // ─── Pre-fill from current batch selection ────────────────────────────────
  void _prefillBatch() {
    final code = batchCode;
    if (code.isNotEmpty && !selectedBatchIds.contains(code)) {
      selectedBatchIds.add(code);
    }
  }

  // ─── Load batches ─────────────────────────────────────────────────────────
  Future<void> _loadBatches() async {
    try {

      final response = await _batchService.listBatches(entiId: tenantId);
      if (response['status'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'] as List<dynamic>;
        availableBatches.value = data
            .map((json) => BatchModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('Failed to load batches: $e');
    }
  }

  // ─── Batch multi-select toggle ────────────────────────────────────────────
  void toggleBatch(String code) {
    selectedBatchIds.clear();
    selectedBatchIds.value = [code];
    // if (selectedBatchIds.contains(code)) {
    //   selectedBatchIds.remove(code);
    // } else {
    //   selectedBatchIds.add(code);
    // }
    // Reload students whenever batch selection changes
    // _loadStudentsForSelectedBatches();
  }

  bool isBatchSelected(String code) => selectedBatchIds.contains(code);

  // ─── Load students for selected batches ───────────────────────────────────
  Future<void> loadStudentsForSelectedBatches() async {
    // if (selectedBatchIds.isEmpty) {
    //   students.clear();
    //   selectedStudentIds.clear();
    //   return;
    // }

    try {
      isLoadingStudents.value = true;
      final List<StudentModel> allStudents = [];
      selectedBatchIds.value  = [batchCode];
      final result =
      await _libraryService.fetchStudents(batchCode: batchCode,tenantId: tenantId);
      allStudents.addAll(result);

      // for (final code in selectedBatchIds) {
      //   final result =
      //   await _libraryService.fetchStudents(batchCode: code,tenantId: tenantId);
      //   allStudents.addAll(result);
      // }
      // Preserve previous selections
      // for (final s in allStudents) {
      //   if (selectedStudentIds.contains(s.studentId)) {
      //     s.isSelected = true;
      //   }
      // }
      students.value = allStudents;
    } catch (e) {
      AppSnackbar.show('Failed to load students: $e', type: SnackType.error);
    } finally {
      isLoadingStudents.value = false;
    }
  }

  // ─── Student multi-select toggle ──────────────────────────────────────────
  void toggleStudent(StudentModel student) {
    student.isSelected = !student.isSelected;
    if (student.isSelected) {
      selectedStudentIds.add(student.studentId);
    } else {
      selectedStudentIds.remove(student.studentId);
    }
    students.refresh();
  }

  void selectAllStudents() {
    for (final s in students) {
      s.isSelected = true;
    }
    selectedStudentIds.value = students.map((s) => s.studentId).toList();
    students.refresh();
  }

  void clearAllStudents() {
    for (final s in students) {
      s.isSelected = false;
    }
    selectedStudentIds.clear();
    students.refresh();
  }

  // ─── Date pickers ─────────────────────────────────────────────────────────
  Future<void> pickAvailableFrom(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: availableFrom.value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) availableFrom.value = picked;
  }

  Future<void> pickAvailableUntil(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: availableUntil.value ??
          (availableFrom.value ?? DateTime.now())
              .add(const Duration(days: 7)),
      firstDate: availableFrom.value ?? DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) availableUntil.value = picked;
  }

  // ─── File picker ──────────────────────────────────────────────────────────
  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      selectedFile.value = file;
      uploadedFileUrl.value = '';
      final nameWithoutExt =
      result.files.single.name.replaceAll('.pdf', '');
      fileNameController.text = nameWithoutExt;
      fileName.value = nameWithoutExt;
    }
  }

  // ─── Form field updaters ──────────────────────────────────────────────────
  void updateTitle(String v) => title.value = v;
  void updateDescription(String v) => description.value = v;
  void updateFileName(String v) => fileName.value = v;
  void updateTopicId(String v) => topicId.value = v;

  // ─── Validation ───────────────────────────────────────────────────────────
  String? _validate() {
    if (title.value.trim().isEmpty) return 'Title is required';
    if (title.value.length > 160) return 'Title must be ≤ 160 characters';
    if (description.value.trim().isEmpty) return 'Description is required';
    if (description.value.length > 500)
      return 'Description must be ≤ 500 characters';
    // if (topicId.value.trim().isEmpty) return 'Topic ID is required';
    if (selectedBatchIds.isEmpty) return 'Select at least one batch';
    if (availableFrom.value == null) return 'Available From date is required';
    if (availableUntil.value == null) return 'Available Until date is required';
    if (availableUntil.value!.isBefore(availableFrom.value!))
      return 'Available Until must be after Available From';
    // if (selectedFile.value == null) return 'Please select a PDF file';
    return null;
  }

  // ─── Main upload + create flow ────────────────────────────────────────────
  Future<void> uploadReadingMaterial() async {
    final error = _validate();
    if (error != null) {
      AppSnackbar.show(error, type: SnackType.error);
      return;
    }

    try {
      isLoading.value = true;

      // Step 1: Upload the PDF
      isUploadingFile.value = true;
      final url = await _libraryService.uploadFile(
        tenantId: tenantId,
        file: selectedFile.value!,
      );
      uploadedFileUrl.value = url;
      isUploadingFile.value = false;

      // Step 2: Create the library entry
      await _libraryService.createLibraryEntry(
        tenantId: tenantId,
        title: title.value.trim(),
        description: description.value.trim(),
        classNo: classNo,
        subjectId: subjectId,
        topicId: topicId.value.trim(),
        batchIds: List<String>.from(selectedBatchIds),
        studentIds: List<String>.from(selectedStudentIds), // empty [] if none
        availableFrom:
        availableFrom.value!.millisecondsSinceEpoch,
        availableUntil:
        availableUntil.value!.millisecondsSinceEpoch,
        attachmentUrl: url,
      );

      _resetForm();
      fetchLibraryList(refresh: true);
      AppSnackbar.show(
        'Reading material uploaded successfully!',
        type: SnackType.success,
      );
    } catch (e) {
      isUploadingFile.value = false;
      AppSnackbar.show(
        'Upload failed: ${e.toString()}',
        type: SnackType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Reset ────────────────────────────────────────────────────────────────
  void _resetForm() {
    titleController.clear();
    descriptionController.clear();
    fileNameController.clear();
    topicController.clear();
    title.value = '';
    description.value = '';
    fileName.value = '';
    topicId.value = '';
    selectedFile.value = null;
    uploadedFileUrl.value = '';
    availableFrom.value = null;
    availableUntil.value = null;
    selectedStudentIds.clear();
    for (final s in students) {
      s.isSelected = false;
    }
    students.refresh();
    _prefillBatch();
  }
}
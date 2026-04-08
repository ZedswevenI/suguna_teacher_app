import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/attendance_service.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';
import 'package:suguna_teachers_app/modules/timetable/controllers/timetable_controller.dart';

import '../../../core/models/attandace_model.dart';


class AttendanceController extends GetxController {
  final AttendanceService _attendanceService = AttendanceService();
  final AuthService _authService = AuthService();



  var isLoading = false.obs;

  // Information from timetable
  var tenantId = ''.obs;
  var batchCode = ''.obs;
  var date = TimetableController.to.selectedDate;
  var periodNo = 0.obs;
  var timetableId = ''.obs;
  var subjectId = ''.obs;
  var facultyId = ''.obs;

  // Student attendance data
  var studentAttendanceItems = <StudentModel>[].obs;

  // Edit mode and existing data from API
  var isEditMode = false.obs;
  var existingFeedback = ''.obs;
  var existingTopicTaught = ''.obs;

  // Search query
  var searchQuery = ''.obs;

  // Check all state
  var isAllChecked = false.obs;

  String? get tenantIdValue {
    final userData = _authService.getUserData();
    return userData?['tenantId'] as String?;
  }

  @override
  void onInit() {
    super.onInit();
    Future.microtask(() => _loadDataFromTimetable());
  }

  void _loadDataFromTimetable() {
    if (!Get.isRegistered<Map<String, dynamic>>(tag: 'attendanceData')) {
      tenantId.value = tenantIdValue ?? '';
      return;
    }

    final data = Get.find<Map<String, dynamic>>(tag: 'attendanceData');
    tenantId.value = data['tenantId'] as String? ?? tenantIdValue ?? '';
    batchCode.value = data['batchCode'] as String? ?? '';
    periodNo.value = data['periodNo'] as int? ?? 0;
    timetableId.value = data['timetableId'] as String? ?? '';
    subjectId.value = data['subjectId'] as String? ?? '';
    facultyId.value = data['facultyId'] as String? ?? '';

    final dateTimestamp = data['date'] as int? ?? DateTime.now().millisecondsSinceEpoch;
    date.value = DateTime.fromMillisecondsSinceEpoch(dateTimestamp);

    // Remove the temporary data
    Get.delete<Map<String, dynamic>>(tag: 'attendanceData');
    loadAttendance();
  }

  Future<void> loadAttendance() async {
    try {
      isLoading.value = true;

      final dateTimestamp = DateTime.utc(
        date.value.year,
        date.value.month,
        date.value.day,
        0, 0, 0,
      ).millisecondsSinceEpoch;

      final response = await _attendanceService.getStudentListForAttendance(
        tenantId: tenantId.value,
        batchCode: batchCode.value,
        date: dateTimestamp,
        periodNo: periodNo.value,
      );

      studentAttendanceItems.clear();

      if (response['status'] == true && response['data'] != null) {
        final List<dynamic> dataList = response['data'] as List<dynamic>;
        final students = dataList.map((item) {
          final json = item as Map<String, dynamic>;
          final status = (json['status'] as String?)?.toUpperCase() ?? '';
          return StudentModel(
            studentId: json['studentId'] ?? '',
            admissionNo: json['admissionNo'] ?? '',
            name: json['name'] ?? '',
            batchCode: batchCode.value,
            isPresent: status == 'PRESENT',
          );
        }).toList();

        studentAttendanceItems.addAll(students);
      }

      isEditMode.value = response['isEditMode'] as bool? ?? false;
      existingFeedback.value = response['existingFeedback'] as String? ?? '';
      existingTopicTaught.value = response['existingTopicTaught'] as String? ?? '';

      updateCheckAllState();
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;

      studentAttendanceItems.clear();
      isEditMode.value = false;
      existingFeedback.value = '';
      existingTopicTaught.value = '';

      AppSnackbar.show(
        'Failed to load attendance: ${e.toString()}',
        type: SnackType.error,
      );
    }
  }

  void toggleStudentAttendance(int index) {
    if (index >= 0 && index < studentAttendanceItems.length) {
      studentAttendanceItems[index].isPresent =
      !studentAttendanceItems[index].isPresent;

      studentAttendanceItems.refresh(); // 🔥 important

      updateCheckAllState();
    }
  }

  void toggleAllAttendance() {
    final newValue = !isAllChecked.value;
    isAllChecked.value = newValue;

    // Only toggle filtered items if search is active
    final itemsToToggle = searchQuery.value.isEmpty
        ? studentAttendanceItems
        : filteredStudentItems;

    for (var item in itemsToToggle) {
      item.isPresent = newValue;
    }
  }

  void updateCheckAllState() {
    final filteredList = filteredStudentItems;
    if (filteredList.isEmpty) {
      isAllChecked.value = false;
      return;
    }

    isAllChecked.value = filteredList.every((item) => item.isPresent);
  }

  List<StudentModel> get filteredStudentItems {
    if (searchQuery.value.isEmpty) {
      return studentAttendanceItems;
    }

    final query = searchQuery.value.toLowerCase();
    return studentAttendanceItems.where((item) {
      return item.name.toLowerCase().contains(query) ||
          item.admissionNo.toLowerCase().contains(query);
    }).toList();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  int get presentCount {
    return studentAttendanceItems.where((item) => item.isPresent).length;
  }

  int get totalCount {
    return studentAttendanceItems.length;
  }

  Future<void> submitAttendance() async {
    try {
      isLoading.value = true;

      // Validate required fields
      final authTenantId = tenantIdValue;
      final finalTenantId = tenantId.value.isEmpty 
          ? (authTenantId ?? '')
          : tenantId.value;

      if (finalTenantId.isEmpty || 
          batchCode.value.isEmpty || 
          timetableId.value.isEmpty ||
          subjectId.value.isEmpty ||
          facultyId.value.isEmpty) {
        AppSnackbar.show(
          'Missing required data. Please try again.',
          type: SnackType.error,
        );
        isLoading.value = false;
        return;
      }

      // Convert student attendance items to API format
      final students = studentAttendanceItems
          .map((item) => item.toJson())
          .toList();

      // Prepare date timestamp
      final dateTimestamp =DateTime.utc(
        date.value.year,
        date.value.month,
        date.value.day,
        0,
        0,
        0,
      ).millisecondsSinceEpoch;
      // Use existingTopicTaught if available, otherwise use empty string
      final topicTaught = existingTopicTaught.value.isNotEmpty 
          ? existingTopicTaught.value 
          : '';

      // Call markAttendance API
      final response = await _attendanceService.markAttendance(
        tenantId: finalTenantId,
        timetableId: timetableId.value,
        batchCode: batchCode.value,
        facultyId: facultyId.value,
        date: dateTimestamp,
        periodNo: periodNo.value,
        subjectId: subjectId.value,
        topicTaught: topicTaught,
        feedback: existingFeedback.value.isNotEmpty
            ? existingFeedback.value
            : null,
        students: students,
      );

      isLoading.value = false;

      if (response['status'] == true) {
        AppSnackbar.show(
          'Attendance submitted successfully',
          type: SnackType.success,
        );
        // Refresh timetable so the schedule shows updated attendance status
        if (Get.isRegistered<TimetableController>()) {
          TimetableController.to.loadSchedule();
        }
        // Navigate back to timetable
        RouteConfig.router.pop();
      } else {
        AppSnackbar.show(
          response['message'] ?? 'Failed to submit attendance',
          type: SnackType.error,
        );
      }
    } catch (e) {
      isLoading.value = false;
      AppSnackbar.show(
        'Failed to submit attendance: ${e.toString()}',
        type: SnackType.error,
      );
    }
  }

  void refreshAttendance() {
    loadAttendance();
  }
}

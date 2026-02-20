import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/services/attendance_service.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';

class StudentAttendanceItem {
  final String studentId;
  final String admissionNo;
  final String name;
  bool isPresent;
  String? remarks;

  StudentAttendanceItem({
    required this.studentId,
    required this.admissionNo,
    required this.name,
    this.isPresent = false,
    this.remarks,
  });

  factory StudentAttendanceItem.fromJson(Map<String, dynamic> json) {
    // Parse status: PRESENT, ABSENT, LATE, etc.
    final status = (json['status'] as String?)?.toUpperCase() ?? '';
    final isPresent = status == 'PRESENT';
    
    return StudentAttendanceItem(
      studentId: json['studentId'] ?? '',
      admissionNo: json['admissionNo'] ?? '',
      name: json['name'] ?? '',
      isPresent: isPresent,
      remarks: json['remarks'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'admissionNo': admissionNo,
      'name': name,
      'status': isPresent ? 'PRESENT' : 'ABSENT',
      'remarks': remarks,
    };
  }
}

class StudentListResponse {
  final bool status;
  final List<StudentAttendanceItem> students;
  final bool isEditMode;
  final String existingFeedback;
  final String existingTopicTaught;

  StudentListResponse({
    required this.status,
    required this.students,
    required this.isEditMode,
    required this.existingFeedback,
    required this.existingTopicTaught,
  });

  factory StudentListResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> dataList = json['data'] as List<dynamic>? ?? [];
    final students = dataList
        .map((item) => StudentAttendanceItem.fromJson(item as Map<String, dynamic>))
        .toList();

    return StudentListResponse(
      status: json['status'] as bool? ?? false,
      students: students,
      isEditMode: json['isEditMode'] as bool? ?? false,
      existingFeedback: json['existingFeedback'] as String? ?? '',
      existingTopicTaught: json['existingTopicTaught'] as String? ?? '',
    );
  }
}

class AttendanceController extends GetxController {
  final AttendanceService _attendanceService = AttendanceService();
  final AuthService _authService = AuthService();

  var isLoading = false.obs;

  // Information from timetable
  var tenantId = ''.obs;
  var batchCode = ''.obs;
  var date = DateTime.now().obs;
  var periodNo = 0.obs;
  var timetableId = ''.obs;
  var subjectId = ''.obs;
  var facultyId = ''.obs;

  // Student attendance data
  var studentAttendanceItems = <StudentAttendanceItem>[].obs;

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
    _loadDataFromTimetable();
    loadAttendance();
  }

  void _loadDataFromTimetable() {
    // Get data passed from timetable page
    try {
      final data = Get.find<Map<String, dynamic>>(tag: 'attendanceData');
      if (data.isNotEmpty) {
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
        return;
      }
    } catch (e) {
      // Data not found, use fallback
      // This is expected if navigating directly to attendance page
    }
    
    // Fallback: use auth service tenantId
    tenantId.value = tenantIdValue ?? '';
  }

  Future<void> loadAttendance() async {
    try {
      isLoading.value = true;
      
      // Hardcoded JSON array data for UI testing
      final hardcodedData = [
        {
          "studentId": "fda872e2-223d-4f44-af57-28eaa5920f4c",
          "admissionNo": "1254642670003",
          "name": "12th Student",
          "status": "PRESENT",
          "remarks": null
        },
        {
          "studentId": "87b76d1b-d711-458a-91c7-d737022aab69",
          "admissionNo": "1254642670002",
          "name": "12th Student 2",
          "status": "PRESENT",
          "remarks": null
        },
        {
          "studentId": "3765ad0a-cec7-486c-af11-53c7769543fc",
          "admissionNo": "1254642670001",
          "name": "12th student 3",
          "status": "PRESENT",
          "remarks": null
        }
      ];

      // Convert hardcoded data to StudentAttendanceItem objects
      final students = hardcodedData
          .map((item) => StudentAttendanceItem.fromJson(item as Map<String, dynamic>))
          .toList();

      // Load students array with their default status values
      studentAttendanceItems.value = students;
      
      // Set default values for edit mode and existing data
      isEditMode.value = false;
      existingFeedback.value = '';
      existingTopicTaught.value = '';

      updateCheckAllState();
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      
      // Clear the list on error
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

  List<StudentAttendanceItem> get filteredStudentItems {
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
      final dateTimestamp = date.value.millisecondsSinceEpoch;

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

      // Check if API call was successful
      if (response['status'] == true) {
        AppSnackbar.show(
          'Attendance submitted successfully',
          type: SnackType.success,
        );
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

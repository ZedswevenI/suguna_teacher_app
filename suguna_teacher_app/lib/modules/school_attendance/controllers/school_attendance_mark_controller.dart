import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/models/school_attendance_models.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/school_attendance_service.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';
import 'package:suguna_teachers_app/modules/school_attendance/controllers/school_attendance_list_controller.dart';

class SchoolAttendanceMarkController extends GetxController {
  final SchoolAttendanceService _service = SchoolAttendanceService();
  final AuthService _authService = AuthService();

  final String batchCode;
  final String batchName;
  final String batchId;
  final String section;
  final String classNo;
  final int date;
  final String dateLabel;

  SchoolAttendanceMarkController({
    required this.batchCode,
    required this.batchName,
    required this.batchId,
    required this.section,
    required this.classNo,
    required this.date,
    required this.dateLabel,
  });

  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final isEditMode = false.obs;
  final attendanceId = ''.obs;
  final classRemarks = ''.obs;
  final students = <SchoolStudent>[].obs;
  final searchQuery = ''.obs;
  final selectAll = false.obs;

  String get tenantId =>
      (_authService.getUserData()?['tenantId'] as String?) ?? '';
  String get roleLevel =>
      (_authService.getUserData()?['roleLevel'] as String?) ?? '';
  String get userId =>
      (_authService.getUserData()?['userId'] as String?) ?? '';
  String get userName =>
      (_authService.getUserData()?['name'] as String?) ?? '';

  bool get isReadOnly {
    final today = DateTime.now().toUtc();
    final todayMs =
        DateTime.utc(today.year, today.month, today.day).millisecondsSinceEpoch;
    if (roleLevel == 'L4' || roleLevel == 'L5') return date < todayMs;
    return false;
  }

  int get presentCount =>
      students.where((s) => s.status == SchoolAttendanceStatus.present).length;
  int get absentCount =>
      students.where((s) => s.status == SchoolAttendanceStatus.absent).length;
  int get lateCount =>
      students.where((s) => s.status == SchoolAttendanceStatus.late).length;
  int get notMarkedCount => students
      .where((s) => s.status == SchoolAttendanceStatus.notMarked)
      .length;

  List<SchoolStudent> get filteredStudents {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return students;
    return students
        .where((s) =>
            s.name.toLowerCase().contains(q) ||
            s.admissionNo.toLowerCase().contains(q))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadStudents();
  }

  Future<void> loadStudents() async {
    if (tenantId.isEmpty) {
      AppSnackbar.show('Missing tenant context', type: SnackType.error);
      return;
    }
    try {
      isLoading.value = true;
      final res = await _service.getStudents(
        tenantId: tenantId,
        batchCode: batchCode,
        date: date,
      );
      isEditMode.value = res['isEditMode'] == true;
      attendanceId.value = (res['attendanceId'] ?? '').toString();
      classRemarks.value = (res['existingRemarks'] ?? '').toString();
      final list = (res['data'] as List<dynamic>? ?? [])
          .map((e) => SchoolStudent.fromJson(e as Map<String, dynamic>))
          .toList();
      // For a fresh day (no prior submission) the API returns students with a
      // default PRESENT status; force NOT_MARKED so the teacher has to make an
      // explicit decision for each student.
      if (!isEditMode.value) {
        for (final s in list) {
          s.status = SchoolAttendanceStatus.notMarked;
        }
      }
      students.assignAll(list);
      _recalcSelectAll();
    } catch (e) {
      students.clear();
      AppSnackbar.show('Failed to load students: $e', type: SnackType.error);
    } finally {
      isLoading.value = false;
    }
  }

  void cycleStatus(SchoolStudent student) {
    if (isReadOnly) return;
    switch (student.status) {
      case SchoolAttendanceStatus.notMarked:
        student.status = SchoolAttendanceStatus.present;
        break;
      case SchoolAttendanceStatus.present:
        student.status = SchoolAttendanceStatus.absent;
        break;
      case SchoolAttendanceStatus.absent:
        student.status = SchoolAttendanceStatus.present;
        break;
      case SchoolAttendanceStatus.late:
        student.status = SchoolAttendanceStatus.absent;
        break;
    }
    students.refresh();
    _recalcSelectAll();
  }

  void setStatus(SchoolStudent student, SchoolAttendanceStatus status) {
    if (isReadOnly) return;
    student.status = status;
    students.refresh();
    _recalcSelectAll();
  }

  void toggleSelectAll() {
    if (isReadOnly) return;
    final newValue = !selectAll.value;
    for (final s in students) {
      if (s.status != SchoolAttendanceStatus.late) {
        s.status = newValue
            ? SchoolAttendanceStatus.present
            : SchoolAttendanceStatus.absent;
      }
    }
    selectAll.value = newValue;
    students.refresh();
  }

  void _recalcSelectAll() {
    final nonLate = students
        .where((s) => s.status != SchoolAttendanceStatus.late)
        .toList();
    selectAll.value = nonLate.isNotEmpty &&
        nonLate.every((s) => s.status == SchoolAttendanceStatus.present);
  }

  void updateRemarks(SchoolStudent student, String value) {
    student.remarks = value;
  }

  void updateClassRemarks(String value) {
    classRemarks.value = value;
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  Future<void> submit() async {
    if (notMarkedCount > 0) {
      AppSnackbar.show(
        '$notMarkedCount student(s) not marked yet.',
        type: SnackType.error,
      );
      return;
    }
    try {
      isSubmitting.value = true;
      final payload = students
          .where((s) => s.status != SchoolAttendanceStatus.notMarked)
          .map((s) => s.toSubmitJson())
          .toList();

      final res = await _service.markAttendance(
        tenantId: tenantId,
        batchCode: batchCode,
        date: date,
        markedBy: userId,
        markedByName: userName,
        markedByRole: roleLevel,
        remarks: classRemarks.value.trim().isEmpty
            ? null
            : classRemarks.value.trim(),
        students: payload,
      );

      if (res['status'] == true) {
        AppSnackbar.show('Attendance submitted successfully');
        if (Get.isRegistered<SchoolAttendanceListController>()) {
          await Get.find<SchoolAttendanceListController>().loadBatches();
        }
        RouteConfig.router.pop();
      } else {
        AppSnackbar.show(
          (res['message'] ?? 'Failed to submit attendance').toString(),
          type: SnackType.error,
        );
      }
    } catch (e) {
      AppSnackbar.show('Failed to submit: $e', type: SnackType.error);
    } finally {
      isSubmitting.value = false;
    }
  }
}

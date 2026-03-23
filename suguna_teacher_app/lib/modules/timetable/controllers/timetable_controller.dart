import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/services/attendance_service.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/batch_service.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';

class TimetableController extends GetxController {
  final AttendanceService _attendanceService = AttendanceService();
  final AuthService _authService = AuthService();
  final BatchService _batchService = BatchService();

  RxBool isLoading = false.obs;
  RxBool hasBatches = true.obs;
  Rx<DateTime> selectedDate = DateTime.now().obs;
  RxList<ScheduleModel> schedules = <ScheduleModel>[].obs;

  static TimetableController get to => Get.find();

  String? tenantId = "";

  String? facultyId = "";

  RxList<DateTime> weekDates = <DateTime>[].obs;

  void generateWeekDates() {
    final today = DateTime.now();

    weekDates.value = List.generate(
      7 - today.weekday + 1,
          (i) => today.add(Duration(days: i)),
    );
  }


  @override
  void onInit() {
    super.onInit();
    generateWeekDates();
    tenantId = _authService.getUserData()?['tenantId'] as String?;
    facultyId = _authService.getUserData()?['staffId'] ?? '';

    _checkBatchesAndLoad();
    ever(selectedDate, (_) => loadSchedule());
  }

  Future<void> _checkBatchesAndLoad() async {
    try {
      isLoading.value = true;
      final staffId = _authService.getUserData()?['staffId'] as String?;
      if (tenantId != null && staffId != null) {
        final response = await _batchService.getStaffMaps(
          tenantId: tenantId!,
          staffId: staffId,
        );
        if (response['status'] == true && response['data'] != null) {
          final data = response['data'] as Map<String, dynamic>;
          final batches = data['batches'] as List<dynamic>? ?? [];
          hasBatches.value = batches.isNotEmpty;
        } else {
          hasBatches.value = false;
        }
      }
    } catch (_) {
      hasBatches.value = false;
    } finally {
      isLoading.value = false;
    }

    if (hasBatches.value) {
      loadSchedule();
    }
  }


  Future<void> loadSchedule() async {
    final tenantIdValue = tenantId;
    final facultyIdValue = facultyId;

    if (tenantIdValue == null || facultyIdValue == null) {
      AppSnackbar.show(
        'Unable to load schedule. Please login again.',
        type: SnackType.error,
      );
      return;
    }

    // Prevent duplicate API calls if already loading
    if (isLoading.value) {
      return;
    }

    try {
      isLoading.value = true;

      // Convert selectedDate.value date to milliseconds timestamp
      // final dateTimestamp = selectedDate.valueDate.value.millisecondsSinceEpoch;


      final response = await _attendanceService.getStaffSchedule(
        tenantId: tenantIdValue,
        facultyId: facultyIdValue,
        date: DateTime.utc(
          selectedDate.value.year,
          selectedDate.value.month,
          selectedDate.value.day,
          0,
          0,
        0,
        ).millisecondsSinceEpoch,
      );

      
      if (response['status'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'] as List<dynamic>;
        schedules.value = data
            .map((json) => ScheduleModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        schedules.clear();
      }
    } catch (e) {
      AppSnackbar.show(
        'Failed to load schedule: ${e.toString()}',
        type: SnackType.error,
      );
      schedules.clear();
    } finally {
      isLoading.value = false;
    }
  }
}

/// ---------------- MODEL ----------------
class ScheduleAttendance {
  final bool isMarked;
  final String? attendanceId;
  final int? totalCount;
  final int? presentCount;
  final int? absentCount;
  final int? lateCount;

  ScheduleAttendance({
    required this.isMarked,
    this.attendanceId,
    this.totalCount,
    this.presentCount,
    this.absentCount,
    this.lateCount,
  });

  factory ScheduleAttendance.fromJson(Map<String, dynamic> json) {
    return ScheduleAttendance(
      isMarked: json['isMarked'] ?? false,
      attendanceId: json['attendanceId'],
      totalCount: json['totalCount'],
      presentCount: json['presentCount'],
      absentCount: json['absentCount'],
      lateCount: json['lateCount'],
    );
  }
}

class ScheduleModel {
  final String batchCode;
  final String timetableId;
  final int periodNo;
  final TimeModel time;
  final String facultyId;
  final String facultyName;
  final String subjectId;
  final String? subjectCode;
  final String? subjectName;
  final String? topic;
  final String? venue;
  final bool isCancelled;
  final String? cancelReason;
  final String? rearrangedTo;
  final String? replacementFacultyId;
  final String? replacementSubjectId;
  final String? notes;
  final String id;
  final ScheduleAttendance attendance;

  ScheduleModel({
    required this.batchCode,
    required this.timetableId,
    required this.periodNo,
    required this.time,
    required this.facultyId,
    required this.facultyName,
    required this.subjectId,
    this.subjectCode,
    this.subjectName,
    this.topic,
    this.venue,
    required this.isCancelled,
    this.cancelReason,
    this.rearrangedTo,
    this.replacementFacultyId,
    this.replacementSubjectId,
    this.notes,
    required this.id,
    required this.attendance,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      batchCode: json['batchCode'] ?? '',
      timetableId: json['timetableId'] ?? '',
      periodNo: json['periodNo'] ?? 0,
      time: TimeModel.fromJson(json['time'] as Map<String, dynamic>? ?? {}),
      facultyId: json['facultyId'] ?? '',
      facultyName: json['facultyName'] ?? '',
      subjectId: json['subjectId'] ?? '',
      subjectCode: json['subjectCode'],
      subjectName: json['subjectName'],
      topic: json['topic'],
      venue: json['venue'],
      isCancelled: json['isCancelled'] ?? false,
      cancelReason: json['cancelReason'],
      rearrangedTo: json['rearrangedTo'],
      replacementFacultyId: json['replacementFacultyId'],
      replacementSubjectId: json['replacementSubjectId'],
      notes: json['notes'],
      id: json['_id'] ?? '',
      attendance: ScheduleAttendance.fromJson(
        json['attendance'] as Map<String, dynamic>? ?? {'isMarked': false},
      ),
    );
  }

  String get timing {
    return '${time.startLabel} - ${time.endLabel}';
  }

  String get description {
    if (topic != null && topic!.isNotEmpty) {
      return '${subjectName ?? subjectCode ?? 'Subject'} - $topic';
    }
    return subjectName ?? subjectCode ?? 'Subject';
  }
}

class TimeModel {
  final int startMin;
  final int endMin;
  final String startLabel;
  final String endLabel;

  TimeModel({
    required this.startMin,
    required this.endMin,
    required this.startLabel,
    required this.endLabel,
  });

  factory TimeModel.fromJson(Map<String, dynamic> json) {
    return TimeModel(
      startMin: json['startMin'] ?? 0,
      endMin: json['endMin'] ?? 0,
      startLabel: json['startLabel'] ?? '',
      endLabel: json['endLabel'] ?? '',
    );
  }
}

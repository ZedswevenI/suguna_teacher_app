import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/services/api_service.dart';
import '../../core/services/auth_service.dart';

// Converts a time string to 12-hour "hh:mm a" format.
// Accepts both 24-hour ("14:00", "14:00:00") and already-formatted ("02:00 PM") inputs.
String formatTimeTo12Hour(String? raw) {
  if (raw == null) return '';
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';

  if (RegExp(r'(AM|PM)$', caseSensitive: false).hasMatch(trimmed)) {
    return trimmed.toUpperCase();
  }

  final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(trimmed);
  if (match == null) return trimmed;

  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  return DateFormat('hh:mm a').format(DateTime(2000, 1, 1, hour, minute));
}

class InvigilationItem {
  final String id;
  final String examName;
  final int examDate;
  final String examDateFormatted;
  final String examDay;
  final String session;
  final String examStartTime;
  final String examEndTime;
  final String slot1StartTime;
  final String slot1EndTime;
  final String slot2StartTime;
  final String slot2EndTime;
  final int roomCount;
  // The room and slot assigned to the logged-in staff (null if not assigned)
  final String? myRoomNo;
  final String? mySlot; // "SLOT1" or "SLOT2"

  InvigilationItem({
    required this.id,
    required this.examName,
    required this.examDate,
    required this.examDateFormatted,
    required this.examDay,
    required this.session,
    required this.examStartTime,
    required this.examEndTime,
    required this.slot1StartTime,
    required this.slot1EndTime,
    required this.slot2StartTime,
    required this.slot2EndTime,
    required this.roomCount,
    this.myRoomNo,
    this.mySlot,
  });

  factory InvigilationItem.fromJson(Map<String, dynamic> json, String staffId) {
    final slot1Start = formatTimeTo12Hour(json['slot1StartTime']);
    final slot1End = formatTimeTo12Hour(json['slot1EndTime']);
    final slot2Start = formatTimeTo12Hour(json['slot2StartTime']);
    final slot2End = formatTimeTo12Hour(json['slot2EndTime']);

    // assignedRooms is already pre-filtered by the API for the logged-in staff
    String? myRoomNo;
    String? mySlot;

    final assignedRooms = json['assignedRooms'] as List<dynamic>? ?? [];
    if (assignedRooms.isNotEmpty) {
      final first = assignedRooms.first as Map<String, dynamic>;
      myRoomNo = first['roomNo'];
      mySlot = first['slot'];
    }

    return InvigilationItem(
      id: json['_id'] ?? '',
      examName: json['examName'] ?? '',
      examDate: (json['examDate'] as num?)?.toInt() ?? 0,
      examDateFormatted: json['examDateFormatted'] ?? '',
      examDay: json['examDay'] ?? '',
      session: json['session'] ?? '',
      examStartTime: formatTimeTo12Hour(json['examStartTime']),
      examEndTime: formatTimeTo12Hour(json['examEndTime']),
      slot1StartTime: slot1Start,
      slot1EndTime: slot1End,
      slot2StartTime: slot2Start,
      slot2EndTime: slot2End,
      roomCount: (json['roomCount'] as num?)?.toInt() ?? 0,
      myRoomNo: myRoomNo,
      mySlot: mySlot,
    );
  }

  String get status {
    final start = _parseTimeOfDay(examStartTime);
    final end = _parseTimeOfDay(examEndTime);
    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;

    if (start == null || end == null) return 'Upcoming';
    if (nowMinutes >= end) return 'Completed';
    if (nowMinutes >= start) return 'Ongoing';
    return 'Upcoming';
  }

  static int? _parseTimeOfDay(String time) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$', caseSensitive: false)
        .firstMatch(time.trim());
    if (match == null) return null;

    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final period = match.group(3)!.toUpperCase();

    if (period == 'PM' && hour != 12) hour += 12;
    if (period == 'AM' && hour == 12) hour = 0;

    return hour * 60 + minute;
  }
}

class InvigilationGroup {
  final String dateLabel; // e.g. "08 Jun 2025 • Sunday"
  final int examDate;
  final List<InvigilationItem> items;

  InvigilationGroup({
    required this.dateLabel,
    required this.examDate,
    required this.items,
  });
}

class DashboardController extends GetxController {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Next class
  final RxnString nextClassSubject = RxnString();
  final RxnString nextClassStartTime = RxnString();
  final RxnString nextClassEndTime = RxnString();
  final RxnString nextClassBatchCode = RxnString();
  final RxnString nextClassMode = RxnString();
  final RxnString nextClassVenue = RxnString();
  final RxBool allDone = false.obs;
  final RxBool hasNextClass = false.obs;

  // Counts
  final RxInt attendanceNotTaken = 0.obs;
  final RxInt totalPeriodsToday = 0.obs;
  final RxInt pendingTasks = 0.obs;

  // Invigilation
  final RxBool hasInvigilation = false.obs;
  final RxList<InvigilationItem> invigilationToday = <InvigilationItem>[].obs;
  final RxList<InvigilationGroup> invigilationGroups = <InvigilationGroup>[].obs;

  String? get _tenantId => _authService.getUserData()?['tenantId'] as String?;
  String? get _staffId => _authService.getUserData()?['staffId'] as String?;

  // Count of invigilations whose examDate falls on today (local date)
  int get todayInvigilationCount {
    final now = DateTime.now();
    return invigilationToday.where((item) {
      final d = DateTime.fromMillisecondsSinceEpoch(item.examDate);
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }).length;
  }

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
    fetchInvigilation();
  }

  Future<void> fetchDashboard() async {
    if (_tenantId == null || _staffId == null) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.post(
        '/teacher/dashboard',
        body: {
          'tenantId': _tenantId,
          'staffId': _staffId,
        },
      );

      if (response['status'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        _applyDashboardData(data);
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchInvigilation() async {
    final tenantId = _tenantId;
    final staffId = _staffId;
    if (tenantId == null || staffId == null) return;

    try {
      final response = await _apiService.post(
        '/invigi/upcoming',
        body: {
          'entiId': tenantId,
          'staffId': staffId,
        },
      );

      if (response['status'] == true) {
        final raw = response['data'];
        final List<dynamic> list = raw is List ? raw : [];

        final items = list
            .map((e) => InvigilationItem.fromJson(e as Map<String, dynamic>, staffId))
            .toList();

        // Sort by examDate ascending
        items.sort((a, b) => a.examDate.compareTo(b.examDate));

        invigilationToday.value = items;
        hasInvigilation.value = items.isNotEmpty;

        // Group by date
        final Map<int, List<InvigilationItem>> grouped = {};
        for (final item in items) {
          grouped.putIfAbsent(item.examDate, () => []).add(item);
        }

        invigilationGroups.value = grouped.entries.map((e) {
          final first = e.value.first;
          return InvigilationGroup(
            dateLabel: '${first.examDateFormatted} • ${first.examDay}',
            examDate: e.key,
            items: e.value,
          );
        }).toList();
      }
    } catch (_) {
      // Invigilation is non-critical; silently ignore errors
    }
  }

  void _applyDashboardData(Map<String, dynamic> data) {
    attendanceNotTaken.value = data['attendanceNotTaken'] ?? 0;
    totalPeriodsToday.value = data['totalPeriodsToday'] ?? 0;
    pendingTasks.value = data['pendingTasks'] ?? 0;

    final nextClass = data['nextClass'] as Map<String, dynamic>?;
    if (nextClass != null && nextClass['allDone'] != true) {
      hasNextClass.value = true;
      nextClassSubject.value = nextClass['subjectName'];
      nextClassStartTime.value = formatTimeTo12Hour(nextClass['startTime']);
      nextClassEndTime.value = formatTimeTo12Hour(nextClass['endTime']);
      nextClassBatchCode.value = nextClass['batchCode'];
      nextClassMode.value = nextClass['mode'];
      nextClassVenue.value = nextClass['venue'];
      allDone.value = false;
    } else {
      hasNextClass.value = false;
      allDone.value = nextClass?['allDone'] == true;
    }
  }

  Future<void> refreshDashboard() async {
    await Future.wait([fetchDashboard(), fetchInvigilation()]);
  }
}

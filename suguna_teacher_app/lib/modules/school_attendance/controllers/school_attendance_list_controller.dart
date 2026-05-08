import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/models/school_attendance_models.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/school_attendance_service.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';

class WeekDate {
  final int value;
  final String label;
  final bool isToday;
  final bool isFuture;

  WeekDate({
    required this.value,
    required this.label,
    required this.isToday,
    required this.isFuture,
  });
}

class SchoolAttendanceListController extends GetxController {
  static const _msPerDay = 86400000;

  static const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final SchoolAttendanceService _service = SchoolAttendanceService();
  final AuthService _authService = AuthService();

  final isLoading = false.obs;
  final batches = <SchoolBatch>[].obs;
  final markedSet = <String>{}.obs;
  final holidayBatchSet = <String>{}.obs;
  final dates = <WeekDate>[].obs;
  final holidayByDate = <int, SchoolHolidayInfo>{}.obs;
  final selectedDate = 0.obs;
  final selectedDateLabel = ''.obs;
  final currentWeekMonday = 0.obs;

  String get tenantId =>
      (_authService.getUserData()?['tenantId'] as String?) ?? '';
  String get staffId =>
      (_authService.getUserData()?['staffId'] as String?) ?? '';
  String get roleLevel =>
      (_authService.getUserData()?['roleLevel'] as String?) ?? '';
  String get userId =>
      (_authService.getUserData()?['userId'] as String?) ?? '';
  String get userName =>
      (_authService.getUserData()?['name'] as String?) ?? '';

  bool get isTeacher => roleLevel == 'L4' || roleLevel == 'L5';
  bool get isPastDate => selectedDate.value < _todayUtcMs();
  bool get isFutureDate => selectedDate.value > _todayUtcMs();

  @override
  void onInit() {
    super.onInit();
    _buildWeekDates(_todayUtcMs());
    final today = dates.firstWhere(
      (d) => d.value == _todayUtcMs(),
      orElse: () => dates.first,
    );
    selectDate(today);
  }

  int _todayUtcMs() {
    final now = DateTime.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch;
  }

  int _mondayOfWeek(int anyMs) {
    final d = DateTime.fromMillisecondsSinceEpoch(anyMs, isUtc: true);
    final weekday = d.weekday; // Mon = 1, Sun = 7
    final diff = 1 - weekday;
    return DateTime.utc(d.year, d.month, d.day + diff).millisecondsSinceEpoch;
  }

  void _buildWeekDates(int anyMs) {
    final monday = _mondayOfWeek(anyMs);
    currentWeekMonday.value = monday;
    final today = _todayUtcMs();
    final list = <WeekDate>[];
    for (var i = 0; i < 7; i++) {
      final ms = monday + i * _msPerDay;
      final d = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
      list.add(
        WeekDate(
          value: ms,
          label: '${_dayLabels[i]} ${d.day} ${_monthLabels[d.month - 1]}',
          isToday: ms == today,
          isFuture: ms > today,
        ),
      );
    }
    dates.assignAll(list);
  }

  void prevWeek() {
    _buildWeekDates(currentWeekMonday.value - 7 * _msPerDay);
    selectDate(dates.first);
  }

  void nextWeek() {
    _buildWeekDates(currentWeekMonday.value + 7 * _msPerDay);
    selectDate(dates.first);
  }

  void selectDate(WeekDate d) {
    selectedDate.value = d.value;
    selectedDateLabel.value = d.label;
    loadBatches();
  }

  Future<void> loadBatches() async {
    if (tenantId.isEmpty || roleLevel.isEmpty) {
      AppSnackbar.show('Missing user context', type: SnackType.error);
      return;
    }

    try {
      isLoading.value = true;
      final res = await _service.getBatches(
        tenantId: tenantId,
        roleLevel: roleLevel,
        staffId: isTeacher ? staffId : null,
      );

      final list = (res['data'] as List<dynamic>? ?? [])
          .map((e) => SchoolBatch.fromJson(e as Map<String, dynamic>))
          .toList();
      batches.assignAll(list);

      await Future.wait([_loadMarkedCheck(), _loadWeekHolidays()]);
    } catch (e) {
      batches.clear();
      markedSet.clear();
      holidayBatchSet.clear();
      AppSnackbar.show(
        'Failed to load batches: $e',
        type: SnackType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadMarkedCheck() async {
    markedSet.clear();
    holidayBatchSet.clear();
    if (batches.isEmpty || selectedDate.value == 0) return;
    try {
      final res = await _service.getMarkedCheck(
        tenantId: tenantId,
        fromDate: selectedDate.value,
        toDate: selectedDate.value,
        batchCodes: batches.map((b) => b.batchCode).toList(),
      );
      final marked = (res['markedBatchCodes'] as List<dynamic>? ?? [])
          .map((e) => e.toString());
      final holidays = (res['holidayBatchCodes'] as List<dynamic>? ?? [])
          .map((e) => e.toString());
      markedSet.addAll(marked);
      holidayBatchSet.addAll(holidays);
    } catch (_) {
      // silent — UI will simply show no chips
    }
  }

  Future<void> _loadWeekHolidays() async {
    holidayByDate.clear();
    if (batches.isEmpty || dates.isEmpty) return;
    try {
      final res = await _service.getHolidayList(
        tenantId: tenantId,
        batchCode: batches.first.batchCode,
        fromDate: dates.first.value,
        toDate: dates.last.value,
      );
      final list = (res['data'] as List<dynamic>? ?? [])
          .map((e) => SchoolHolidayInfo.fromJson(e as Map<String, dynamic>));
      for (final h in list) {
        holidayByDate[h.date] = h;
      }
    } catch (_) {
      // silent
    }
  }

  bool isMarked(String batchCode) => markedSet.contains(batchCode);
  bool isHoliday(String batchCode) => holidayBatchSet.contains(batchCode);
  bool isDateHoliday(int dateMs) => holidayByDate.containsKey(dateMs);
  String dateHolidayName(int dateMs) => holidayByDate[dateMs]?.name ?? '';

  bool canMarkBatch(SchoolBatch b) {
    if (isHoliday(b.batchCode)) return false;
    if (isTeacher) return !isPastDate && !isFutureDate;
    return !isFutureDate;
  }
}

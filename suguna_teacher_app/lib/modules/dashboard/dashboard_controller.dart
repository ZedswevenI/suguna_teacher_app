import 'package:get/get.dart';
import '../../core/services/api_service.dart';
import '../../core/services/auth_service.dart';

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

  String? get _tenantId => _authService.getUserData()?['tenantId'] as String?;
  String? get _staffId => _authService.getUserData()?['staffId'] as String?;

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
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

        // Parse counts
        attendanceNotTaken.value = data['attendanceNotTaken'] ?? 0;
        totalPeriodsToday.value = data['totalPeriodsToday'] ?? 0;
        pendingTasks.value = data['pendingTasks'] ?? 0;

        // Parse next class
        final nextClass = data['nextClass'] as Map<String, dynamic>?;
        if (nextClass != null && nextClass['allDone'] != true) {
          hasNextClass.value = true;
          nextClassSubject.value = nextClass['subjectName'];
          nextClassStartTime.value = nextClass['startTime'];
          nextClassEndTime.value = nextClass['endTime'];
          nextClassBatchCode.value = nextClass['batchCode'];
          nextClassMode.value = nextClass['mode'];
          nextClassVenue.value = nextClass['venue'];
          allDone.value = false;
        } else {
          hasNextClass.value = false;
          allDone.value = nextClass?['allDone'] == true;
        }
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshDashboard() => fetchDashboard();
}

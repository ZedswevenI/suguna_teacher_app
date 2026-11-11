import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/fcm_service.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';
import 'package:suguna_teachers_app/services/notification_service.dart';

import '../../batch_control/controllers/batch_control_controller.dart';

enum HomeViewType {
  timetable,
  batchControl,
  performance,
  batchPerformance,
  assignmentControl,
  dashboard,
  myLibrary,
  phasePlan,
}

class HomeController extends GetxController {
  var isLoading = false.obs;
  final AuthService _authService = AuthService();

  static HomeController get to => Get.find();

  var currentView = HomeViewType.dashboard.obs;

  void showTimetable() {
    currentView.value = HomeViewType.timetable;
  }

  void showDashboard() {
    currentView.value = HomeViewType.dashboard;
  }

  void showPerformance() {
    BatchControlController.to.selectedAction.value =
        "Student Performance Report";
    currentView.value = HomeViewType.performance;
  }

  void showBatchPerformance() {
    BatchControlController.to.selectedAction.value = "Batch Performance Report";
    currentView.value = HomeViewType.batchPerformance;
  }

  void showAssignmentControl() {
    BatchControlController.to.selectedAction.value = "Assignment Control";
    currentView.value = HomeViewType.assignmentControl;
  }

  void showPhasePlan() {
    BatchControlController.to.selectedAction.value = "Phase Plan";
    currentView.value = HomeViewType.phasePlan;
  }

  void showMyLibrary() {
    BatchControlController.to.selectedAction.value = "My Library";
    currentView.value = HomeViewType.myLibrary;
  }

  void showBatchControl() {
    currentView.value = HomeViewType.batchControl;
  }

  void logout() async {
    // Remove FCM token from server before clearing local storage
    final userData = _authService.getUserData();
    final fcmToken = await NotificationService.instance.getToken();
    if (userData != null && fcmToken != null) {
      final entiId = userData['tenantId'] as String? ?? '';
      final userId = (userData['userId'] ?? userData['staffId']) as String? ?? '';
      if (entiId.isNotEmpty && userId.isNotEmpty) {
        await FcmService().removeToken(entiId: entiId, userId: userId, fcmToken: fcmToken);
      }
    }

    await _authService.logout();

    // Delete all GetX controller instances so fresh ones are created on next login
    Get.deleteAll(force: true);

    // Navigate to login using GoRouter
    RouteConfig.router.go(AppRoutes.login);

    AppSnackbar.show("You have been logged out successfully");
  }
}

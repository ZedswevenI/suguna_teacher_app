import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';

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

  var currentView = HomeViewType.timetable.obs; // Default to timetable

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
    // Clear storage using AuthService
    await _authService.logout();

    // Navigate to login using GoRouter
    RouteConfig.router.go(AppRoutes.login);

    Get.snackbar(
      'Logout',
      'You have been logged out successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

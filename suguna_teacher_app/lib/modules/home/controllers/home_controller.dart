import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:suguna_teachers_app/modules/batch_control/widgets/batch_control_content.dart';

import '../../batch_control/controllers/batch_control_controller.dart';

enum HomeViewType { timetable, batchControl,performance ,batchPerformance,assignmentControl,dashboard,myLibrary,phasePlan}

class HomeController extends GetxController {
  var isLoading = false.obs;
  final GetStorage _storage = GetStorage();

  static HomeController get to => Get.find();

  var currentView = HomeViewType.timetable.obs; // Default to timetable

  void showTimetable() {
    currentView.value = HomeViewType.timetable;
  }

  void showDashboard() {
    currentView.value = HomeViewType.dashboard;
  }

  void showPerformance() {
    BatchControlController.to.selectedAction.value = "Student Performance Report";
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

  void logout() {
    // Clear storage
    _storage.remove('auth_token');
    _storage.remove('user_data');

    // Navigate to login (you can add login route later)
    // For now, just clear and stay on home
    Get.snackbar(
      'Logout',
      'You have been logged out successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

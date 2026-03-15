import 'package:get/get.dart';
import 'package:suguna_teachers_app/modules/student_performance_report/controllers/student_performance_report_controller.dart';
import '../../../core/resources/app_strings.dart';
import '../../../core/services/api_service.dart';

class StudentProfileController extends GetxController {

  var isLoading = false.obs;
  var profileData = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfileData();
  }

  Future<void> loadProfileData() async {
    profileData.value = StudentPerformanceReportController.to.profileData;
  }
}

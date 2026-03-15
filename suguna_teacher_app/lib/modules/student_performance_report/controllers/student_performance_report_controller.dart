import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/services/performance_service.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/auth_service.dart';
import '../../batch_control/controllers/batch_control_controller.dart';
import '../../components/app_snackbar.dart';

class StudentPerformanceItem {
  final String enrolmentNumber;
  final String studentName;
  final double asgnScore;
  final double testScore;
  final double netScore;
  final String? cgpa;

  StudentPerformanceItem({
    required this.enrolmentNumber,
    required this.studentName,
    required this.asgnScore,
    required this.testScore,
    required this.netScore,
    this.cgpa,
  });

  // Determine if net score is high (orange) or low (pink/red)
  bool get isHighNetScore => netScore >= 2.0;
}

class StudentPerformanceReportController extends GetxController {
  var isLoading = false.obs;
  var profileData = <String, dynamic>{}.obs;


  // Report header information
  var batchCode = BatchControlController.to.selectedBatch.value!.batchName.obs;
  var subject = BatchControlController.to.selectedSubject.value!.subjectName.obs;

  PerformanceService performanceService = PerformanceService();
  final AuthService _authService = AuthService();

  static StudentPerformanceReportController get to => Get.find();


  // Student performance data
  var studentPerformanceItems = <StudentPerformanceItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadStudentReports();
  }


  String? get tenantId {
    final userData = _authService.getUserData();
    return userData?['tenantId'] as String?;
  }

  Future<void> loadStudentReports() async {
    try {
      isLoading.value = true;
      // TODO: Load student performance reports from API
      final response = await performanceService.studentPerformance(
        entiId: tenantId ?? '',
        batchId:  BatchControlController.to.selectedBatch.value?.id ?? '',
        subjectId: BatchControlController.to.selectedSubject.value?.id ?? '',
      );

      if(response['status']) {
        final List students = response['data'] ?? [];

        studentPerformanceItems.value = students.map<StudentPerformanceItem>((s) {
          final performance = s['performance'];
          final assignment = performance?['assignment'];

          final double asgnScore =
          (assignment?['cgpa'] ?? 0).toDouble();

          return StudentPerformanceItem(
            enrolmentNumber: s['admissionNo'] ?? '',
            studentName: s['studentName'] ?? '',
            asgnScore: asgnScore,
            testScore: 0, // temporary
            netScore: asgnScore, // or calculate later
          );

        }).toList();
      }
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to load student performance reports: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> loadProfileData(String studentNumber) async {
    isLoading.value = true;
    try {
      final response = await performanceService.getProfile(
          entiId: tenantId ?? '', studentId: studentNumber);
      // Extract data from response
      // Adjust based on your API response structure
      if (response['status'] == true && response['data'] != null) {
        profileData.value = response['data'] as Map<String, dynamic>;
        profileData.value = {
          'name': response['data']['student']['name'],
          'enrolmentNo': response['data']['admissionNo'],
          'programName': response['data']['programName'],
          'batchCode': response['data']['batchCode'],
          'studyCentre': response['data']['centerName'],
          'goal': 'NEET',
          'preparationMode': 'Online',
        };
      } else {

      }
    } on ApiException catch (e) {
      AppSnackbar.show(e.message, type: SnackType.error);
    } finally {
      isLoading.value = false;
    }
  }

  void refreshReports() {
    loadStudentReports();
  }
}

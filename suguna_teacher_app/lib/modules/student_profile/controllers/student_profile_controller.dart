import 'package:get/get.dart';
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
    profileData.value = {
      'name': 'AARADHYA SANVI',
      'enrolmentNo': '7051622460001',
      'programName':
      'UDAYA - Two Year Classroom Program for NTSE-Regular Week Contact Classes',
      'batchCode': 'MDUTW46H01',
      'studyCentre': '(61) Chennai (Kilpauk)',
    };
  }
}

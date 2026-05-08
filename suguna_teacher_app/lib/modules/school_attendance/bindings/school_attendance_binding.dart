import 'package:get/get.dart';
import 'package:suguna_teachers_app/modules/school_attendance/controllers/school_attendance_list_controller.dart';

class SchoolAttendanceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SchoolAttendanceListController());
  }
}

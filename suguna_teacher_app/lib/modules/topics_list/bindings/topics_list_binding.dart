import 'package:get/get.dart';
import 'package:suguna_teachers_app/modules/topics_list/controllers/topics_list_controller.dart';

class TopicsListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TopicsListController(),fenix: true);
  }
}

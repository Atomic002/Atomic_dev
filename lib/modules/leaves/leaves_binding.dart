import 'package:get/get.dart';
import 'leaves_controller.dart';

class LeavesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LeavesController());
  }
}
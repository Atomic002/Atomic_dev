import 'package:get/get.dart';
import 'time_tracking_controller.dart';

class TimeTrackingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TimeTrackingController());
  }
}
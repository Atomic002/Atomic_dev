import 'package:get/get.dart';
import 'daily_plan_controller.dart';

class DailyPlanBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DailyPlanController());
  }
}

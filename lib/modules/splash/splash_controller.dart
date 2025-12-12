import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../../services/supabase_service.dart';

class SplashController extends GetxController {
  final SupabaseService _supabaseService = Get.find();

  @override
  void onInit() {
    super.onInit();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    try {
      // Wait for 2 seconds to show splash screen
      await Future.delayed(Duration(seconds: 2));

      // Get current user
      final user = _supabaseService.currentUser;

      print('Current user: ${user?.id}'); // Debug log

      if (user != null) {
        // User is logged in, check if profile is complete
        try {
          final profile = await _supabaseService.client
              .from('profiles')
              .select()
              .eq('id', user.id)
              .maybeSingle();

          if (profile != null) {
            // Profile exists, go to dashboard
            Get.offAllNamed(AppRoutes.DASHBOARD);
          } else {
            // Profile doesn't exist, go to login
            Get.offAllNamed(AppRoutes.LOGIN);
          }
        } catch (e) {
          print('Error checking profile: $e');
          // If error checking profile, go to dashboard anyway
          Get.offAllNamed(AppRoutes.DASHBOARD);
        }
      } else {
        // Not logged in, go to login
        Get.offAllNamed(AppRoutes.LOGIN);
      }
    } catch (e) {
      print('Error in _checkAuth: $e');
      // If any error occurs, go to login page
      Get.offAllNamed(AppRoutes.LOGIN);
    }
  }
}

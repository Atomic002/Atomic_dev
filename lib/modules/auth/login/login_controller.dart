import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/supabase_service.dart';
import '../../../routes/app_routes.dart';

class LoginController extends GetxController {
  final SupabaseService _supabaseService = Get.find();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final isPasswordVisible = false.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Xatolik',
        'Iltimos, barcha maydonlarni to\'ldiring',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      final response = await _supabaseService.signIn(email, password);

      if (response.user != null) {
        Get.offAllNamed(AppRoutes.DASHBOARD);
        Get.snackbar(
          'Muvaffaqiyat',
          'Tizimga xush kelibsiz!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Xatolik',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void forgotPassword() {
    Get.defaultDialog(
      title: 'Parolni tiklash',
      middleText: 'Email manzilingizni kiriting',
      textConfirm: 'Yuborish',
      textCancel: 'Bekor qilish',
      onConfirm: () async {
        final email = emailController.text.trim();
        if (email.isNotEmpty) {
          try {
            await _supabaseService.resetPassword(email);
            Get.back();
            Get.snackbar(
              'Muvaffaqiyat',
              'Parolni tiklash havolasi emailga yuborildi',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
          } catch (e) {
            Get.snackbar(
              'Xatolik',
              e.toString(),
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        }
      },
    );
  }

  void goToRegister() {
    Get.toNamed(AppRoutes.REGISTER);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

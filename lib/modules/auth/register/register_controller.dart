import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/supabase_service.dart';
import '../../../routes/app_routes.dart';

class RegisterController extends GetxController {
  final SupabaseService _supabaseService = Get.find();

  final companyNameController = TextEditingController();
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isLoading = false.obs;
  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  Future<void> register() async {
    final companyName = companyNameController.text.trim();
    final fullName = fullNameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    // Validation
    if (companyName.isEmpty ||
        fullName.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      Get.snackbar(
        'Xatolik',
        'Iltimos, barcha maydonlarni to\'ldiring',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar(
        'Xatolik',
        'Iltimos, to\'g\'ri email kiriting',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (password.length < 6) {
      Get.snackbar(
        'Xatolik',
        'Parol kamida 6 ta belgidan iborat bo\'lishi kerak',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (password != confirmPassword) {
      Get.snackbar(
        'Xatolik',
        'Parollar mos kelmaydi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Register user
      final response = await _supabaseService.signUp(
        email,
        password,
        data: {'full_name': fullName},
      );

      print('Sign up response: ${response.user?.id}'); // Debug log

      if (response.user != null) {
        final userId = response.user!.id;

        // Create company in database
        final companyData = await _supabaseService.client
            .from('companies')
            .insert({
              'name': companyName,
              'timezone': 'Asia/Tashkent',
              'currency': 'UZS',
              'work_day_hours': 8,
              'daily_report_required': true,
            })
            .select()
            .single();

        print('Company created: ${companyData['id']}'); // Debug log

        // Create company_user relationship (admin role)
        await _supabaseService.client.from('company_users').insert({
          'company_id': companyData['id'],
          'user_id': userId,
          'role': 'admin',
        });

        print('Company user created'); // Debug log

        // Update profile with full name
        await _supabaseService.client.from('profiles').upsert({
          'id': userId,
          'full_name': fullName,
          'email': email,
        });

        print('Profile updated'); // Debug log

        // Navigate to dashboard
        Get.offAllNamed(AppRoutes.DASHBOARD);

        Get.snackbar(
          'Muvaffaqiyat',
          'Kompaniya muvaffaqiyatli yaratildi!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );
      } else {
        throw Exception('Foydalanuvchi yaratilmadi');
      }
    } catch (e) {
      print('Registration error: $e'); // Debug log

      String errorMessage = 'Ro\'yxatdan o\'tishda xatolik yuz berdi';

      if (e.toString().contains('already registered')) {
        errorMessage = 'Bu email allaqachon ro\'yxatdan o\'tgan';
      } else if (e.toString().contains('Invalid email')) {
        errorMessage = 'Email formati noto\'g\'ri';
      } else if (e.toString().contains('Password')) {
        errorMessage = 'Parol juda oddiy yoki qisqa';
      }

      Get.snackbar(
        'Xatolik',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void goToLogin() {
    Get.offNamed(AppRoutes.LOGIN);
  }

  @override
  void onClose() {
    companyNameController.dispose();
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}

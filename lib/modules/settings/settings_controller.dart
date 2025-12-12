import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../routes/app_routes.dart';

class SettingsController extends GetxController {
  final SupabaseService _supabaseService = Get.find();

  final isOwnerOrAdmin = false.obs;
  final companyName = ''.obs;
  final employeeCount = 0.obs;
  
  final notificationsEnabled = true.obs;
  final darkModeEnabled = false.obs;
  final selectedLanguage = 'O\'zbekcha'.obs;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
    checkPermissions();
  }

  Future<void> loadSettings() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      // Load company info
      final companyData = await _supabaseService.client
          .from('company_users')
          .select('companies(name)')
          .eq('user_id', user.id)
          .single();

      companyName.value = companyData['companies']?['name'] ?? '';

      // Count employees
      final employees = await _supabaseService.client
          .from('company_users')
          .select('user_id')
          .eq('company_id', companyData['companies']['id'])
          .eq('status', 'active');

      employeeCount.value = employees.length;
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  Future<void> checkPermissions() async {
    // Check if user is owner or admin
    // For now set to false (will be role-based)
    isOwnerOrAdmin.value = false;
  }

  void editCompanyInfo() {
    Get.snackbar('Info', 'Edit company info coming soon...');
  }

  void manageEmployees() {
    Get.snackbar('Info', 'Manage employees coming soon...');
  }

  void manageRoles() {
    Get.snackbar('Info', 'Manage roles coming soon...');
  }

  void manageDepartments() {
    Get.snackbar('Info', 'Manage departments coming soon...');
  }

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
    // TODO: Save to local storage
  }

  void toggleDarkMode(bool value) {
    darkModeEnabled.value = value;
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    // TODO: Save to local storage
  }

  void changeLanguage() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tilni tanlang',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            ListTile(
              title: Text('O\'zbekcha'),
              trailing: selectedLanguage.value == 'O\'zbekcha'
                  ? Icon(Icons.check, color: Color(0xFF2563EB))
                  : null,
              onTap: () {
                selectedLanguage.value = 'O\'zbekcha';
                Get.back();
              },
            ),
            ListTile(
              title: Text('Русский'),
              trailing: selectedLanguage.value == 'Русский'
                  ? Icon(Icons.check, color: Color(0xFF2563EB))
                  : null,
              onTap: () {
                selectedLanguage.value = 'Русский';
                Get.back();
              },
            ),
            ListTile(
              title: Text('English'),
              trailing: selectedLanguage.value == 'English'
                  ? Icon(Icons.check, color: Color(0xFF2563EB))
                  : null,
              onTap: () {
                selectedLanguage.value = 'English';
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }

  void editProfile() {
    Get.toNamed(AppRoutes.PROFILE);
  }

  void changePassword() {
    Get.dialog(
      AlertDialog(
        title: Text('Parolni o\'zgartirish'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Joriy parol',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: 'Yangi parol',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: 'Yangi parolni tasdiqlang',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement password change
              Get.back();
            },
            child: Text('O\'zgartirish'),
          ),
        ],
      ),
    );
  }

  Future<void> logout() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Chiqish'),
        content: Text('Tizimdan chiqmoqchimisiz?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Yo\'q'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Ha, chiqish'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _supabaseService.signOut();
      Get.offAllNamed(AppRoutes.LOGIN);
    }
  }

  void showPrivacyPolicy() {
    Get.dialog(
      AlertDialog(
        title: Text('Maxfiylik siyosati'),
        content: SingleChildScrollView(
          child: Text(
            'Bu yerda maxfiylik siyosati matni bo\'ladi...\n\n'
            'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Yopish'),
          ),
        ],
      ),
    );
  }

  void showHelp() {
    Get.dialog(
      AlertDialog(
        title: Text('Yordam'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Savol yoki muammolar bo\'lsa:'),
            SizedBox(height: 12),
            Text('📧 Email: support@atmic.uz'),
            SizedBox(height: 8),
            Text('📱 Telegram: @atmic_support'),
            SizedBox(height: 8),
            Text('☎️ Tel: +998 90 123 45 67'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Yopish'),
          ),
        ],
      ),
    );
  }
}

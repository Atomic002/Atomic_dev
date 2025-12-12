import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_service.dart';
import '../../routes/app_routes.dart';

class ProfileController extends GetxController {
  final SupabaseService _supabaseService = Get.find();
  final ImagePicker _picker = ImagePicker();

  final isLoading = true.obs;
  
  // Profile data
  final fullName = ''.obs;
  final email = ''.obs;
  final phone = ''.obs;
  final bio = ''.obs;
  final avatarUrl = ''.obs;
  final position = ''.obs;
  final department = ''.obs;
  final team = ''.obs;
  final hireDate = ''.obs;
  
  // Skills
  final skills = <Map<String, dynamic>>[].obs;
  
  // Social links
  final telegram = ''.obs;
  final github = ''.obs;
  final linkedin = ''.obs;
  
  // Stats
  final totalWorkTime = '0s'.obs;
  final totalTasks = '0'.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
    loadStats();
  }

  Future<void> loadProfile() async {
    try {
      isLoading.value = true;
      final user = _supabaseService.currentUser;
      if (user == null) return;

      email.value = user.email ?? '';

      final data = await _supabaseService.client
          .from('profiles')
          .select('''
            *,
            positions(name),
            departments(name),
            teams(name)
          ''')
          .eq('user_id', user.id)
          .single();

      fullName.value = data['full_name'] ?? '';
      phone.value = data['phone'] ?? '';
      bio.value = data['bio'] ?? '';
      avatarUrl.value = data['avatar_url'] ?? '';
      position.value = data['positions']?['name'] ?? 'Pozitsiya';
      department.value = data['departments']?['name'] ?? 'Bo\'lim';
      team.value = data['teams']?['name'] ?? 'Jamoa';

      // Skills
      if (data['skills'] != null) {
        skills.value = List<Map<String, dynamic>>.from(data['skills']);
      }

      // Social links
      if (data['social_links'] != null) {
        final socialLinks = data['social_links'] as Map<String, dynamic>;
        telegram.value = socialLinks['telegram'] ?? '';
        github.value = socialLinks['github'] ?? '';
        linkedin.value = socialLinks['linkedin'] ?? '';
      }

      // Hire date
      final companyUser = await _supabaseService.client
          .from('company_users')
          .select('hire_date')
          .eq('user_id', user.id)
          .single();
      
      if (companyUser['hire_date'] != null) {
        final date = DateTime.parse(companyUser['hire_date']);
        hireDate.value = '${date.day}.${date.month}.${date.year}';
      }
    } catch (e) {
      print('Error loading profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStats() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      // Total work time
      final sessions = await _supabaseService.client
          .from('work_sessions')
          .select('duration_minutes')
          .eq('user_id', user.id)
          .eq('status', 'completed');

      int totalMinutes = 0;
      for (var s in sessions) {
        totalMinutes += (s['duration_minutes'] ?? 0) as int;
      }
      totalWorkTime.value = '${totalMinutes ~/ 60}s';

      // Total tasks
      final tasks = await _supabaseService.client
          .from('tasks')
          .select('id')
          .eq('assignee_id', user.id)
          .eq('status', 'done');
      
      totalTasks.value = tasks.length.toString();
    } catch (e) {
      print('Error loading stats: $e');
    }
  }

  Future<void> changeAvatar() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image == null) return;

      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final bytes = await image.readAsBytes();
      final fileName = 'avatar_${_supabaseService.currentUser!.id}.jpg';

      // Upload to Supabase Storage
      await _supabaseService.client.storage
          .from('avatars')
          .uploadBinary(fileName, bytes, fileOptions: FileOptions(upsert: true));

      final url = _supabaseService.client.storage
          .from('avatars')
          .getPublicUrl(fileName);

      // Update profile
      await _supabaseService.client
          .from('profiles')
          .update({'avatar_url': url})
          .eq('user_id', _supabaseService.currentUser!.id);

      avatarUrl.value = url;
      Get.back();

      Get.snackbar(
        'Muvaffaqiyat',
        'Avatar yangilandi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.back();
      Get.snackbar(
        'Xatolik',
        'Avatar yuklab bo\'lmadi: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void editProfile() {
    // TODO: Navigate to edit profile page
    Get.snackbar('Info', 'Edit profile coming soon...');
  }

  void addSkill() {
    Get.dialog(
      AlertDialog(
        title: Text('Ko\'nikma qo\'shish'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Nomi',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),
            // Level selector would go here
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Save skill
              Get.back();
            },
            child: Text('Qo\'shish'),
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
}
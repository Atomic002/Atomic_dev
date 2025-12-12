import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../routes/app_routes.dart';

class DashboardController extends GetxController {
  final SupabaseService _supabaseService = Get.find();

  // User data
  final companyName = 'Atmic Dev Hub'.obs;
  final userName = ''.obs;
  final userPosition = ''.obs;
  final userAvatar = ''.obs;

  // Session data
  final hasActiveSession = false.obs;
  final sessionProject = ''.obs;
  final sessionDuration = '00:00:00'.obs;
  String? activeSessionId;
  DateTime? sessionStartTime;
  Timer? _sessionTimer;

  // Stats
  final todayWorkTime = '0s'.obs;
  final todayCompletedTasks = '0'.obs;

  // Tasks & Activities
  final todayTasks = <Map<String, dynamic>>[].obs;
  final recentActivities = <Map<String, dynamic>>[].obs;

  // Navigation
  final currentNavIndex = 0.obs;

  // Loading
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
    loadDashboardData();
    checkActiveSession();
  }

  @override
  void onClose() {
    _sessionTimer?.cancel();
    super.onClose();
  }

  Future<void> loadUserData() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      // Load profile
      final profileData = await _supabaseService.client
          .from('profiles')
          .select('full_name, avatar_url, positions(name)')
          .eq('user_id', user.id)
          .single();

      userName.value = profileData['full_name'] ?? 'User';
      userAvatar.value = profileData['avatar_url'] ?? '';
      userPosition.value = profileData['positions']?['name'] ?? 'Employee';

      // Load company
      final companyData = await _supabaseService.client
          .from('company_users')
          .select('companies(name)')
          .eq('user_id', user.id)
          .single();

      companyName.value = companyData['companies']?['name'] ?? 'Company';
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  Future<void> loadDashboardData() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      final today = DateTime.now().toIso8601String().split('T')[0];

      // Load today's work time
      final sessionsData = await _supabaseService.client
          .from('work_sessions')
          .select('duration_minutes')
          .eq('user_id', user.id)
          .gte('start_time', today)
          .eq('status', 'completed');

      int totalMinutes = 0;
      for (var session in sessionsData) {
        totalMinutes += (session['duration_minutes'] ?? 0) as int;
      }

      final hours = totalMinutes ~/ 60;
      final minutes = totalMinutes % 60;
      todayWorkTime.value = '${hours}s ${minutes}d';

      // Load today's tasks
      final tasksData = await _supabaseService.client
          .from('tasks')
          .select('*, projects(name)')
          .eq('assignee_id', user.id)
          .lte('due_date', DateTime.now().add(Duration(days: 1)).toIso8601String())
          .limit(5);

      todayTasks.value = List<Map<String, dynamic>>.from(tasksData);

      final completedCount = tasksData.where((t) => t['status'] == 'done').length;
      todayCompletedTasks.value = completedCount.toString();

      // Load recent activities (mock data for now)
      recentActivities.value = [
        {'title': 'Login qilindi', 'time': '2 daqiqa oldin'},
        {'title': 'Task completed: Fix bug', 'time': '1 soat oldin'},
        {'title': 'Session tugatildi', 'time': '3 soat oldin'},
      ];
    } catch (e) {
      print('Error loading dashboard data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkActiveSession() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      final sessionData = await _supabaseService.client
          .from('work_sessions')
          .select('*, projects(name)')
          .eq('user_id', user.id)
          .eq('status', 'active')
          .maybeSingle();

      if (sessionData != null) {
        hasActiveSession.value = true;
        activeSessionId = sessionData['id'];
        sessionProject.value = sessionData['projects']?['name'] ?? 'Loyiha';
        sessionStartTime = DateTime.parse(sessionData['start_time']);
        _startSessionTimer();
      }
    } catch (e) {
      print('Error checking active session: $e');
    }
  }

  void _startSessionTimer() {
    _sessionTimer?.cancel();
    _updateSessionDuration();
    _sessionTimer = Timer.periodic(Duration(seconds: 1), (_) {
      _updateSessionDuration();
    });
  }

  void _updateSessionDuration() {
    if (sessionStartTime == null) return;
    
    final duration = DateTime.now().difference(sessionStartTime!);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    sessionDuration.value = 
        '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> startSession() async {
    Get.toNamed(AppRoutes.TIME_TRACKING);
  }

  Future<void> stopSession() async {
    // Show dialog to get session notes
    await Get.dialog(
      AlertDialog(
        title: Text('Sessiyani tugatish'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Izoh (nima qildingiz?)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              onChanged: (value) {
                // Save to temp variable
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _completeSession();
              Get.back();
            },
            child: Text('Tugatish'),
          ),
        ],
      ),
    );
  }

  Future<void> _completeSession() async {
    if (activeSessionId == null) return;

    try {
      await _supabaseService.client
          .from('work_sessions')
          .update({
            'end_time': DateTime.now().toIso8601String(),
            'status': 'completed',
          })
          .eq('id', activeSessionId!);

      hasActiveSession.value = false;
      activeSessionId = null;
      sessionStartTime = null;
      _sessionTimer?.cancel();
      
      await refreshData();
      
      Get.snackbar(
        'Muvaffaqiyat',
        'Sessiya tugatildi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Xatolik',
        'Sessiyani tugatishda xatolik: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> refreshData() async {
    await loadDashboardData();
    await checkActiveSession();
  }

  void onNavTap(int index) {
    currentNavIndex.value = index;
    switch (index) {
      case 0:
        // Already on dashboard
        break;
      case 1:
        Get.toNamed(AppRoutes.TIME_TRACKING);
        break;
      case 2:
        Get.toNamed(AppRoutes.TASKS);
        break;
      case 3:
        Get.toNamed(AppRoutes.DAILY_PLAN);
        break;
      case 4:
        Get.toNamed(AppRoutes.PROFILE);
        break;
    }
  }

  void openNotifications() {
    // TODO: Implement notifications
  }

  void openSettings() {
    Get.toNamed(AppRoutes.SETTINGS);
  }

  void viewAllTasks() {
    Get.toNamed(AppRoutes.TASKS);
  }
}

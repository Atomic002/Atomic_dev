import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/supabase_service.dart';

class TimeTrackingController extends GetxController {
  final SupabaseService _supabaseService = Get.find();

  final isLoading = true.obs;
  final hasActiveSession = false.obs;
  
  // Session data
  final sessionProject = ''.obs;
  final sessionDuration = '00:00:00'.obs;
  final sessionStartTime = ''.obs;
  String? activeSessionId;
  DateTime? sessionStart;
  Timer? _timer;

  // Form data
  final selectedProject = ''.obs;
  final selectedTask = ''.obs;
  final projects = <Map<String, dynamic>>[].obs;
  final projectTasks = <Map<String, dynamic>>[].obs;

  // Stats
  final todayTotalTime = '0s'.obs;
  final todaySessions = '0'.obs;
  final weekTotalTime = '0s'.obs;
  final weekWorkDays = '0'.obs;

  // Recent sessions
  final recentSessions = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> loadData() async {
    await Future.wait([
      checkActiveSession(),
      loadProjects(),
      loadStats(),
      loadRecentSessions(),
    ]);
    isLoading.value = false;
  }

  Future<void> checkActiveSession() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      final data = await _supabaseService.client
          .from('work_sessions')
          .select('*, projects(name)')
          .eq('user_id', user.id)
          .eq('status', 'active')
          .maybeSingle();

      if (data != null) {
        hasActiveSession.value = true;
        activeSessionId = data['id'];
        sessionProject.value = data['projects']?['name'] ?? 'Loyiha';
        sessionStart = DateTime.parse(data['start_time']);
        sessionStartTime.value = DateFormat('HH:mm').format(sessionStart!);
        _startTimer();
      }
    } catch (e) {
      print('Error checking session: $e');
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _updateDuration();
    _timer = Timer.periodic(Duration(seconds: 1), (_) => _updateDuration());
  }

  void _updateDuration() {
    if (sessionStart == null) return;
    final duration = DateTime.now().difference(sessionStart!);
    final h = duration.inHours;
    final m = duration.inMinutes % 60;
    final s = duration.inSeconds % 60;
    sessionDuration.value = '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  Future<void> loadProjects() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      final data = await _supabaseService.client
          .from('projects')
          .select('id, name')
          .eq('status', 'active')
          .order('name');

      projects.value = List<Map<String, dynamic>>.from(data);
    } catch (e) {
      print('Error loading projects: $e');
    }
  }

  Future<void> loadStats() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      // Today stats
      final today = DateTime.now().toIso8601String().split('T')[0];
      final todayData = await _supabaseService.client
          .from('work_sessions')
          .select('duration_minutes')
          .eq('user_id', user.id)
          .gte('start_time', today)
          .eq('status', 'completed');

      int todayMinutes = 0;
      for (var s in todayData) {
        todayMinutes += (s['duration_minutes'] ?? 0) as int;
      }
      todayTotalTime.value = '${todayMinutes ~/ 60}s ${todayMinutes % 60}d';
      todaySessions.value = todayData.length.toString();

      // Week stats
      final weekAgo = DateTime.now().subtract(Duration(days: 7)).toIso8601String();
      final weekData = await _supabaseService.client
          .from('work_sessions')
          .select('duration_minutes, start_time')
          .eq('user_id', user.id)
          .gte('start_time', weekAgo)
          .eq('status', 'completed');

      int weekMinutes = 0;
      Set<String> workDays = {};
      for (var s in weekData) {
        weekMinutes += (s['duration_minutes'] ?? 0) as int;
        workDays.add((s['start_time'] as String).split('T')[0]);
      }
      weekTotalTime.value = '${weekMinutes ~/ 60}s';
      weekWorkDays.value = workDays.length.toString();
    } catch (e) {
      print('Error loading stats: $e');
    }
  }

  Future<void> loadRecentSessions() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      final data = await _supabaseService.client
          .from('work_sessions')
          .select('*, projects(name)')
          .eq('user_id', user.id)
          .eq('status', 'completed')
          .order('start_time', ascending: false)
          .limit(10);

      recentSessions.value = data.map((s) {
        final minutes = s['duration_minutes'] ?? 0;
        final date = DateTime.parse(s['start_time']);
        return {
          'project_name': s['projects']?['name'] ?? 'Loyiha',
          'duration': '${minutes ~/ 60}s ${minutes % 60}d',
          'date': DateFormat('dd.MM.yyyy').format(date),
        };
      }).toList();
    } catch (e) {
      print('Error loading recent sessions: $e');
    }
  }

  Future<void> startSession() async {
    if (selectedProject.value.isEmpty) {
      Get.snackbar(
        'Xatolik',
        'Iltimos, loyihani tanlang',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      final data = await _supabaseService.client
          .from('work_sessions')
          .insert({
            'user_id': user.id,
            'company_id': (await _supabaseService.client
                .from('company_users')
                .select('company_id')
                .eq('user_id', user.id)
                .single())['company_id'],
            'project_id': selectedProject.value,
            'task_id': selectedTask.value.isNotEmpty ? selectedTask.value : null,
            'start_time': DateTime.now().toIso8601String(),
            'status': 'active',
          })
          .select()
          .single();

      activeSessionId = data['id'];
      sessionStart = DateTime.now();
      hasActiveSession.value = true;
      _startTimer();

      Get.snackbar(
        'Muvaffaqiyat',
        'Sessiya boshlandi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      
      await checkActiveSession();
    } catch (e) {
      Get.snackbar(
        'Xatolik',
        'Sessiyani boshlaytolmadim: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> stopSession() async {
    final comment = TextEditingController();
    
    await Get.dialog(
      AlertDialog(
        title: Text('Sessiyani tugatish'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: comment,
              decoration: InputDecoration(
                labelText: 'Izoh',
                hintText: 'Nima qildingiz?',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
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
              await _completeSession(comment.text);
              Get.back();
            },
            child: Text('Tugatish'),
          ),
        ],
      ),
    );
  }

  Future<void> _completeSession(String comment) async {
    if (activeSessionId == null) return;

    try {
      await _supabaseService.client
          .from('work_sessions')
          .update({
            'end_time': DateTime.now().toIso8601String(),
            'status': 'completed',
          })
          .eq('id', activeSessionId!);

      if (comment.isNotEmpty) {
        await _supabaseService.client
            .from('session_notes')
            .insert({
              'session_id': activeSessionId,
              'comment': comment,
            });
      }

      hasActiveSession.value = false;
      activeSessionId = null;
      sessionStart = null;
      _timer?.cancel();

      await loadData();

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
        'Xatolik: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void viewHistory() {
    // TODO: Navigate to history page
  }
}

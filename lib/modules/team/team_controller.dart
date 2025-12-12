// lib/modules/team/team_controller.dart
import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

class TeamController extends GetxController {
  final SupabaseService _supabaseService = Get.find();

  final isLoading = true.obs;
  final teamMembers = <Map<String, dynamic>>[].obs;
  
  final totalMembers = 0.obs;
  final onlineMembers = 0.obs;
  final workingMembers = 0.obs;
  
  final canAddMember = false.obs;

  Timer? _refreshTimer;

  @override
  void onInit() {
    super.onInit();
    loadTeamMembers();
    checkPermissions();
    _startAutoRefresh();
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(Duration(seconds: 30), (_) {
      loadTeamMembers();
    });
  }

  Future<void> checkPermissions() async {
    // Check if user can add members
    // For now set to false (will be role-based)
    canAddMember.value = false;
  }

  Future<void> loadTeamMembers() async {
    try {
      if (teamMembers.isEmpty) {
        isLoading.value = true;
      }

      final user = _supabaseService.currentUser;
      if (user == null) return;

      // Get user's company
      final companyData = await _supabaseService.client
          .from('company_users')
          .select('company_id')
          .eq('user_id', user.id)
          .single();

      final companyId = companyData['company_id'];

      // Get all company members
      final members = await _supabaseService.client
          .from('company_users')
          .select('''
            user_id,
            status,
            profiles(full_name, avatar_url, positions(name))
          ''')
          .eq('company_id', companyId)
          .eq('status', 'active');

      // Get active work sessions
      final activeSessions = await _supabaseService.client
          .from('work_sessions')
          .select('user_id, start_time')
          .eq('company_id', companyId)
          .eq('status', 'active');

      final sessionMap = <String, DateTime>{};
      for (var session in activeSessions) {
        sessionMap[session['user_id']] = DateTime.parse(session['start_time']);
      }

      // Combine data
      teamMembers.value = members.map((m) {
        final userId = m['user_id'];
        final isWorking = sessionMap.containsKey(userId);
        String? workDuration;
        
        if (isWorking) {
          final duration = DateTime.now().difference(sessionMap[userId]!);
          final hours = duration.inHours;
          final minutes = duration.inMinutes % 60;
          workDuration = '$hours:${minutes.toString().padLeft(2, '0')}';
        }

        return {
          'user_id': userId,
          'full_name': m['profiles']?['full_name'],
          'avatar_url': m['profiles']?['avatar_url'],
          'position_name': m['profiles']?['positions']?['name'],
          'status': isWorking ? 'working' : 'online',
          'is_working': isWorking,
          'work_duration': workDuration,
        };
      }).toList();

      _updateStats();
    } catch (e) {
      print('Error loading team members: $e');
      Get.snackbar(
        'Xatolik',
        'Jamoa a\'zolarini yuklab bo\'lmadi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _updateStats() {
    totalMembers.value = teamMembers.length;
    onlineMembers.value = teamMembers.length; // All loaded members are considered online
    workingMembers.value = teamMembers.where((m) => m['is_working'] == true).length;
  }

  void search() {
    // TODO: Implement search
    Get.snackbar('Info', 'Search coming soon...');
  }

  void addMember() {
    // TODO: Add member dialog
    Get.snackbar('Info', 'Add member coming soon...');
  }

  void viewMemberProfile(String userId) {
    // TODO: Navigate to member profile
    Get.snackbar('Info', 'View profile: $userId');
  }
}


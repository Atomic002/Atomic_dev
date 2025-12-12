import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

class LeavesController extends GetxController {
  final SupabaseService _supabaseService = Get.find();

  final isLoading = true.obs;
  final leaves = <Map<String, dynamic>>[].obs;
  
  final totalDays = 24.obs;
  final usedDays = 0.obs;
  final remainingDays = 24.obs;
  
  final canApprove = false.obs;
  final filterStatus = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    loadLeaves();
    checkPermissions();
  }

  Future<void> checkPermissions() async {
    // Check if user can approve leaves
    // For now set to false (will be role-based)
    canApprove.value = false;
  }

  Future<void> loadLeaves() async {
    try {
      isLoading.value = true;
      final user = _supabaseService.currentUser;
      if (user == null) return;

      // Load user's leaves
      final data = await _supabaseService.client
          .from('leaves')
          .select('*')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      leaves.value = data.map((leave) {
        final start = DateTime.parse(leave['start_date']);
        final end = DateTime.parse(leave['end_date']);
        final duration = end.difference(start).inDays + 1;
        
        return {
          ...leave,
          'duration': duration,
        };
      }).toList();

      // Calculate used days
      final approved = leaves.where((l) => l['status'] == 'approved');
      usedDays.value = approved.fold(0, (sum, l) => sum + (l['duration'] as int));
      remainingDays.value = totalDays.value - usedDays.value;
    } catch (e) {
      print('Error loading leaves: $e');
      Get.snackbar(
        'Xatolik',
        'Tatillarni yuklab bo\'lmadi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void filterByStatus(String status) {
    filterStatus.value = status;
    // TODO: Apply filter
  }

  void requestLeave() {
    // Show request leave dialog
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
              'Tatil so\'rovi',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            // Form fields would go here
            Text('Leave request form coming soon...'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Get.back(),
              child: Text('Yopish'),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> approveLeave(String leaveId) async {
    try {
      await _supabaseService.client
          .from('leaves')
          .update({
            'status': 'approved',
            'approved_by': _supabaseService.currentUser!.id,
            'approved_at': DateTime.now().toIso8601String(),
          })
          .eq('id', leaveId);

      await loadLeaves();

      Get.snackbar(
        'Muvaffaqiyat',
        'Tatil tasdiqlandi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Xatolik',
        'Xatolik yuz berdi: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> rejectLeave(String leaveId) async {
    final reason = TextEditingController();
    
    await Get.dialog(
      AlertDialog(
        title: Text('Rad etish sababi'),
        content: TextField(
          controller: reason,
          decoration: InputDecoration(
            labelText: 'Sabab',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _supabaseService.client
                    .from('leaves')
                    .update({
                      'status': 'rejected',
                      'rejection_reason': reason.text,
                    })
                    .eq('id', leaveId);

                Get.back();
                await loadLeaves();

                Get.snackbar(
                  'Muvaffaqiyat',
                  'Tatil rad etildi',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
              } catch (e) {
                Get.snackbar(
                  'Xatolik',
                  'Xatolik yuz berdi: $e',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            child: Text('Rad etish'),
          ),
        ],
      ),
    );
  }
}
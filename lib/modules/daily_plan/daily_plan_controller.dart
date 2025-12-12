import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/supabase_service.dart';

class DailyPlanController extends GetxController {
  final SupabaseService _supabaseService = Get.find();

  final isLoading = true.obs;
  final selectedDate = DateTime.now().obs;
  final selectedDateFormatted = ''.obs;
  
  final planItems = <Map<String, dynamic>>[].obs;
  final isReportSubmitted = false.obs;
  
  final totalItems = 0.obs;
  final completedItems = 0.obs;
  final pendingItems = 0.obs;

  String? currentPlanId;
  String? currentReportId;

  @override
  void onInit() {
    super.onInit();
    _updateDateFormatted();
    loadDailyPlan();
  }

  void _updateDateFormatted() {
    try {
      selectedDateFormatted.value = DateFormat('dd MMMM yyyy', 'uz').format(selectedDate.value);
    } catch (e) {
      // Fallback if 'uz' locale not available
      selectedDateFormatted.value = DateFormat('dd MMMM yyyy').format(selectedDate.value);
    }
  }

  Future<void> loadDailyPlan() async {
    try {
      isLoading.value = true;
      final user = _supabaseService.currentUser;
      if (user == null) {
        print('No user found');
        return;
      }

      final dateStr = selectedDate.value.toIso8601String().split('T')[0];

      // Load daily plan
      final planData = await _supabaseService.client
          .from('daily_plans')
          .select('id')
          .eq('user_id', user.id)
          .eq('date', dateStr)
          .maybeSingle();

      if (planData != null) {
        currentPlanId = planData['id'];

        // Load plan items
        final itemsData = await _supabaseService.client
            .from('daily_plan_items')
            .select('*')
            .eq('plan_id', planData['id'])
            .order('order_index');

        planItems.value = List<Map<String, dynamic>>.from(itemsData);

        // Check if report submitted
        final reportData = await _supabaseService.client
            .from('daily_reports')
            .select('id')
            .eq('user_id', user.id)
            .eq('date', dateStr)
            .maybeSingle();

        isReportSubmitted.value = reportData != null;
        currentReportId = reportData?['id'];

        if (reportData != null) {
          // Load report items and merge with plan items
          final reportItems = await _supabaseService.client
              .from('daily_report_items')
              .select('*')
              .eq('report_id', reportData['id']);

          // Merge report data into plan items
          for (var i = 0; i < planItems.length; i++) {
            final planItem = planItems[i];
            final reportItem = reportItems.firstWhere(
              (r) => r['plan_item_id'] == planItem['id'],
              orElse: () => {},
            );
            
            if (reportItem.isNotEmpty) {
              planItems[i] = {
                ...planItem,
                'status': reportItem['status'],
                'actual_result': reportItem['actual_result'],
              };
            }
          }
        }
      } else {
        // No plan for this date
        currentPlanId = null;
        planItems.clear();
        isReportSubmitted.value = false;
      }

      _updateStats();
    } catch (e) {
      print('Error loading daily plan: $e');
      Get.snackbar(
        'Xatolik',
        'Kunlik rejani yuklab bo\'lmadi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _updateStats() {
    totalItems.value = planItems.length;
    completedItems.value = planItems.where((i) => i['status'] == 'done').length;
    pendingItems.value = totalItems.value - completedItems.value;
  }

  void toggleItemStatus(int index) {
    if (isReportSubmitted.value) {
      Get.snackbar(
        'Ogohlantirish',
        'Hisobot allaqachon yuborilgan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }
    
    final item = planItems[index];
    final currentStatus = item['status'] ?? 'pending';
    
    // Toggle between pending and done
    if (currentStatus == 'done') {
      planItems[index]['status'] = 'pending';
    } else {
      planItems[index]['status'] = 'done';
    }
    
    planItems.refresh();
    _updateStats();
  }

  void updateActualResult(int index, String result) {
    if (isReportSubmitted.value) return;
    
    planItems[index]['actual_result'] = result;
    planItems.refresh();
  }

  Future<void> submitDailyReport() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) {
        Get.snackbar(
          'Xatolik',
          'Foydalanuvchi topilmadi',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Validate - check if all mandatory items have results
      final mandatoryItems = planItems.where((i) => i['mandatory'] == true);
      final incompleteMandatory = <String>[];
      
      for (var item in mandatoryItems) {
        final actualResult = item['actual_result'];
        if (actualResult == null || actualResult.toString().trim().isEmpty) {
          incompleteMandatory.add(item['title'] ?? 'Noma\'lum vazifa');
        }
      }

      if (incompleteMandatory.isNotEmpty) {
        Get.dialog(
          AlertDialog(
            title: Text('Majburiy vazifalar'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quyidagi majburiy vazifalar uchun natija kiriting:'),
                SizedBox(height: 8),
                ...incompleteMandatory.map((title) => Padding(
                  padding: EdgeInsets.only(left: 8, top: 4),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: Colors.red),
                      SizedBox(width: 8),
                      Expanded(child: Text(title)),
                    ],
                  ),
                )),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      // Confirm submission
      final confirm = await Get.dialog<bool>(
        AlertDialog(
          title: Text('Hisobotni yuborish'),
          content: Text('Kunlik hisobotni yubormoqchimisiz? Yuborilgandan keyin o\'zgartirib bo\'lmaydi.'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text('Bekor qilish'),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              child: Text('Yuborish'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      isLoading.value = true;

      final dateStr = selectedDate.value.toIso8601String().split('T')[0];
      
      // Get company_id
      final companyData = await _supabaseService.client
          .from('company_users')
          .select('company_id')
          .eq('user_id', user.id)
          .single();

      // Create daily report
      final reportData = await _supabaseService.client
          .from('daily_reports')
          .insert({
            'company_id': companyData['company_id'],
            'user_id': user.id,
            'date': dateStr,
            'submitted_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      currentReportId = reportData['id'];

      // Create report items
      final reportItems = planItems.map((item) {
        return {
          'report_id': reportData['id'],
          'plan_item_id': item['id'],
          'status': item['status'] ?? 'pending',
          'actual_result': item['actual_result'] ?? '',
        };
      }).toList();

      await _supabaseService.client
          .from('daily_report_items')
          .insert(reportItems);

      isReportSubmitted.value = true;

      Get.snackbar(
        'Muvaffaqiyat',
        'Kunlik hisobot muvaffaqiyatli yuborildi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
    } catch (e) {
      print('Error submitting report: $e');
      Get.snackbar(
        'Xatolik',
        'Hisobotni yuborib bo\'lmadi. Qaytadan urinib ko\'ring.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void previousDay() {
    selectedDate.value = selectedDate.value.subtract(Duration(days: 1));
    _updateDateFormatted();
    loadDailyPlan();
  }

  void nextDay() {
    selectedDate.value = selectedDate.value.add(Duration(days: 1));
    _updateDateFormatted();
    loadDailyPlan();
  }

  void selectDate() async {
    final picked = await showDatePicker(
      context: Get.context!,
      initialDate: selectedDate.value,
      firstDate: DateTime(2024),
      lastDate: DateTime(2026),
      locale: Locale('uz', 'UZ'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF2563EB),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDate.value) {
      selectedDate.value = picked;
      _updateDateFormatted();
      loadDailyPlan();
    }
  }

  Future<void> createDailyPlan() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      isLoading.value = true;

      final dateStr = selectedDate.value.toIso8601String().split('T')[0];
      
      // Get company_id
      final companyData = await _supabaseService.client
          .from('company_users')
          .select('company_id')
          .eq('user_id', user.id)
          .single();

      // Create daily plan
      final planData = await _supabaseService.client
          .from('daily_plans')
          .insert({
            'company_id': companyData['company_id'],
            'user_id': user.id,
            'date': dateStr,
          })
          .select()
          .single();

      currentPlanId = planData['id'];

      Get.snackbar(
        'Muvaffaqiyat',
        'Kunlik reja yaratildi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Navigate to plan creation/editing
      Get.toNamed('/daily-plan/edit', arguments: {'planId': currentPlanId});
    } catch (e) {
      print('Error creating daily plan: $e');
      Get.snackbar(
        'Xatolik',
        'Rejani yaratib bo\'lmadi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> editPlanItem(int index) async {
    if (isReportSubmitted.value) {
      Get.snackbar(
        'Ogohlantirish',
        'Hisobot yuborilgan, o\'zgartirib bo\'lmaydi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    // Navigate to edit page or show dialog
    // TODO: Implement edit functionality
    Get.snackbar(
      'Info',
      'Tahrirlash imkoniyati tez orada...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  bool get canEditPlan => !isReportSubmitted.value && currentPlanId != null;
  
  bool get isToday {
    final now = DateTime.now();
    final selected = selectedDate.value;
    return now.year == selected.year && 
           now.month == selected.month && 
           now.day == selected.day;
  }

  String getCompletionPercentage() {
    if (totalItems.value == 0) return '0';
    return ((completedItems.value / totalItems.value) * 100).toStringAsFixed(0);
  }
}
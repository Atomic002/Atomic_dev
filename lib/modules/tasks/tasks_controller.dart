import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

class TasksController extends GetxController {
  final SupabaseService _supabaseService = Get.find();

  final isLoading = true.obs;
  final tasks = <Map<String, dynamic>>[].obs;
  final filteredTasks = <Map<String, dynamic>>[].obs;
  
  final selectedStatus = 'all'.obs;
  final selectedPriority = 'all'.obs;
  final selectedProject = 'all'.obs;
  
  final allTasksCount = 0.obs;
  final todoTasksCount = 0.obs;
  final inProgressTasksCount = 0.obs;
  final reviewTasksCount = 0.obs;
  
  final canCreateTask = false.obs;
  final projects = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadTasks();
    loadProjects();
    checkPermissions();
  }

  Future<void> loadTasks() async {
    try {
      isLoading.value = true;
      final user = _supabaseService.currentUser;
      if (user == null) return;

      // Load tasks assigned to user with project info
      final tasksData = await _supabaseService.client
          .from('tasks')
          .select('''
            *,
            projects:project_id (
              name
            ),
            assignee:assignee_id (
              full_name,
              avatar_url
            )
          ''')
          .eq('assignee_id', user.id)
          .order('created_at', ascending: false);

      tasks.value = tasksData.map((task) {
        return {
          ...task,
          'project_name': task['projects']?['name'] ?? 'Loyiha yo\'q',
          'assignee_avatar': task['assignee']?['avatar_url'],
          'assignee_name': task['assignee']?['full_name'] ?? 'Noma\'lum',
        };
      }).toList();

      _updateCounts();
      _applyFilters();
    } catch (e) {
      print('Error loading tasks: $e');
      Get.snackbar(
        'Xatolik',
        'Vazifalarni yuklab bo\'lmadi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadProjects() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      final projectsData = await _supabaseService.client
          .from('projects')
          .select('id, name')
          .order('name');

      projects.value = List<Map<String, dynamic>>.from(projectsData);
    } catch (e) {
      print('Error loading projects: $e');
    }
  }

  Future<void> checkPermissions() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      // Check if user has permission to create tasks
      final userData = await _supabaseService.client
          .from('company_users')
          .select('role')
          .eq('user_id', user.id)
          .single();

      final role = userData['role'] as String?;
      canCreateTask.value = role == 'admin' || role == 'manager';
    } catch (e) {
      print('Error checking permissions: $e');
      canCreateTask.value = false;
    }
  }

  void _updateCounts() {
    allTasksCount.value = tasks.length;
    todoTasksCount.value = tasks.where((t) => t['status'] == 'todo').length;
    inProgressTasksCount.value = tasks.where((t) => t['status'] == 'in_progress').length;
    reviewTasksCount.value = tasks.where((t) => t['status'] == 'review').length;
  }

  void selectStatus(String status) {
    selectedStatus.value = status;
    _applyFilters();
  }

  void _applyFilters() {
    var filtered = tasks.toList();

    // Filter by status
    if (selectedStatus.value != 'all') {
      filtered = filtered.where((t) => t['status'] == selectedStatus.value).toList();
    }

    // Filter by priority
    if (selectedPriority.value != 'all') {
      filtered = filtered.where((t) => t['priority'] == selectedPriority.value).toList();
    }

    // Filter by project
    if (selectedProject.value != 'all') {
      filtered = filtered.where((t) => t['project_id'] == selectedProject.value).toList();
    }

    filteredTasks.value = filtered;
  }

  void showFilterDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Filtrlar'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Priority filter
              Text('Muhimlik darajasi', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Obx(() => Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip('Barchasi', 'all', selectedPriority),
                  _buildFilterChip('Yuqori', 'high', selectedPriority),
                  _buildFilterChip('O\'rta', 'medium', selectedPriority),
                  _buildFilterChip('Past', 'low', selectedPriority),
                ],
              )),
              
              SizedBox(height: 16),
              
              // Project filter
              Text('Loyiha', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Obx(() => Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip('Barchasi', 'all', selectedProject),
                  ...projects.map((p) => _buildFilterChip(
                    p['name'],
                    p['id'],
                    selectedProject,
                  )),
                ],
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              selectedPriority.value = 'all';
              selectedProject.value = 'all';
              _applyFilters();
            },
            child: Text('Tozalash'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _applyFilters();
            },
            child: Text('Qo\'llash'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, RxString selectedValue) {
    final isSelected = selectedValue.value == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        selectedValue.value = value;
      },
      selectedColor: Color(0xFF2563EB).withOpacity(0.2),
      checkmarkColor: Color(0xFF2563EB),
    );
  }

  void createTask() {
    Get.toNamed('/tasks/create');
  }

  void openTaskDetail(String taskId) {
    Get.toNamed('/tasks/detail', arguments: {'taskId': taskId});
  }

  Future<void> updateTaskStatus(String taskId, String newStatus) async {
    try {
      await _supabaseService.client
          .from('tasks')
          .update({'status': newStatus})
          .eq('id', taskId);

      // Update local state
      final taskIndex = tasks.indexWhere((t) => t['id'] == taskId);
      if (taskIndex != -1) {
        tasks[taskIndex]['status'] = newStatus;
        tasks.refresh();
        _updateCounts();
        _applyFilters();
      }

      Get.snackbar(
        'Muvaffaqiyat',
        'Vazifa holati o\'zgartirildi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error updating task status: $e');
      Get.snackbar(
        'Xatolik',
        'Vazifa holatini o\'zgartirib bo\'lmadi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> updateTaskProgress(String taskId, int progress) async {
    try {
      await _supabaseService.client
          .from('tasks')
          .update({'progress_percent': progress})
          .eq('id', taskId);

      // Update local state
      final taskIndex = tasks.indexWhere((t) => t['id'] == taskId);
      if (taskIndex != -1) {
        tasks[taskIndex]['progress_percent'] = progress;
        tasks.refresh();
        _applyFilters();
      }
    } catch (e) {
      print('Error updating task progress: $e');
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      final confirm = await Get.dialog<bool>(
        AlertDialog(
          title: Text('Tasdiqlash'),
          content: Text('Vazifani o\'chirmoqchimisiz?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text('Yo\'q'),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text('Ha, o\'chirish'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      await _supabaseService.client
          .from('tasks')
          .delete()
          .eq('id', taskId);

      tasks.removeWhere((t) => t['id'] == taskId);
      _updateCounts();
      _applyFilters();

      Get.snackbar(
        'Muvaffaqiyat',
        'Vazifa o\'chirildi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error deleting task: $e');
      Get.snackbar(
        'Xatolik',
        'Vazifani o\'chirib bo\'lmadi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
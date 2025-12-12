import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'tasks_controller.dart';

class TasksPage extends GetView<TasksController> {
  const TasksPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Vazifalar'),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: controller.showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Status tabs
          _buildStatusTabs(),

          // Tasks list
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              }

              if (controller.filteredTasks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.task_outlined,
                        size: 64.sp,
                        color: Colors.grey[400],
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Vazifalar yo\'q',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (controller.selectedStatus.value != 'all' ||
                          controller.selectedPriority.value != 'all' ||
                          controller.selectedProject.value != 'all') ...[
                        SizedBox(height: 8.h),
                        TextButton(
                          onPressed: () {
                            controller.selectedStatus.value = 'all';
                            controller.selectedPriority.value = 'all';
                            controller.selectedProject.value = 'all';
                            controller.loadTasks();
                          },
                          child: Text('Filtrlarni tozalash'),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.loadTasks,
                child: ListView.separated(
                  padding: EdgeInsets.all(16.w),
                  itemCount: controller.filteredTasks.length,
                  separatorBuilder: (_, __) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final task = controller.filteredTasks[index];
                    return _buildTaskCard(task);
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: Obx(
        () => controller.canCreateTask.value
            ? FloatingActionButton.extended(
                onPressed: controller.createTask,
                icon: Icon(Icons.add),
                label: Text('Yangi vazifa'),
                backgroundColor: Color(0xFF2563EB),
              )
            : SizedBox.shrink(),
      ),
    );
  }

  Widget _buildStatusTabs() {
    return Container(
      height: 56.h,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Obx(
        () => Row(
          children: [
            _buildTabItem('Barchasi', 'all', controller.allTasksCount.value),
            _buildTabItem('Bajarish', 'todo', controller.todoTasksCount.value),
            _buildTabItem(
              'Jarayonda',
              'in_progress',
              controller.inProgressTasksCount.value,
            ),
            _buildTabItem(
              'Tekshiruv',
              'review',
              controller.reviewTasksCount.value,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(String label, String status, int count) {
    final isSelected = controller.selectedStatus.value == status;

    return Expanded(
      child: GestureDetector(
        onTap: () => controller.selectStatus(status),
        child: Container(
          margin: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Color(0xFF2563EB) : Colors.grey[600],
                ),
              ),
              if (count > 0) ...[
                SizedBox(height: 4.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: isSelected ? Color(0xFF2563EB) : Colors.grey[400],
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    count.toString(),
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task) {
    final status = task['status'] ?? 'todo';
    final priority = task['priority'] ?? 'medium';

    Color statusColor = _getStatusColor(status);
    Color priorityColor = _getPriorityColor(priority);
    IconData statusIcon = _getStatusIcon(status);

    return GestureDetector(
      onTap: () => controller.openTaskDetail(task['id']),
      onLongPress: () => _showTaskOptions(task),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[300]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(statusIcon, size: 16.sp, color: statusColor),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task['title'] ?? '',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        task['project_name'] ?? 'Loyiha',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    _getPriorityLabel(priority),
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: priorityColor,
                    ),
                  ),
                ),
              ],
            ),

            if (task['description'] != null &&
                task['description'].toString().isNotEmpty) ...[
              SizedBox(height: 12.h),
              Text(
                task['description'],
                style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            SizedBox(height: 12.h),

            // Progress bar
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4.r),
                    child: LinearProgressIndicator(
                      value: (task['progress_percent'] ?? 0) / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                      minHeight: 6.h,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  '${task['progress_percent'] ?? 0}%',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ],
            ),

            SizedBox(height: 12.h),

            // Footer
            Row(
              children: [
                if (task['due_date'] != null) ...[
                  Icon(
                    Icons.calendar_today,
                    size: 14.sp,
                    color: Colors.grey[600],
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    _formatDate(task['due_date']),
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                  ),
                  SizedBox(width: 12.w),
                ],
                Icon(Icons.access_time, size: 14.sp, color: Colors.grey[600]),
                SizedBox(width: 4.w),
                Text(
                  '${task['estimate_hours'] ?? 0}s',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                ),
                Spacer(),
                if (task['assignee_avatar'] != null)
                  CircleAvatar(
                    radius: 12.r,
                    backgroundImage: NetworkImage(task['assignee_avatar']),
                  )
                else
                  CircleAvatar(
                    radius: 12.r,
                    backgroundColor: Colors.grey[300],
                    child: Icon(
                      Icons.person,
                      size: 14.sp,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showTaskOptions(Map<String, dynamic> task) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 12.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 16.h),
            ListTile(
              leading: Icon(Icons.visibility, color: Color(0xFF2563EB)),
              title: Text('Ko\'rish'),
              onTap: () {
                Get.back();
                controller.openTaskDetail(task['id']);
              },
            ),
            ListTile(
              leading: Icon(Icons.edit, color: Colors.orange),
              title: Text('Tahrirlash'),
              onTap: () {
                Get.back();
                Get.toNamed('/tasks/edit', arguments: {'task': task});
              },
            ),
            if (controller.canCreateTask.value)
              ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('O\'chirish'),
                onTap: () {
                  Get.back();
                  controller.deleteTask(task['id']);
                },
              ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'done':
        return Colors.green;
      case 'in_progress':
        return Colors.blue;
      case 'review':
        return Colors.orange;
      case 'blocked':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'done':
        return Icons.check_circle;
      case 'in_progress':
        return Icons.play_circle_filled;
      case 'review':
        return Icons.rate_review;
      case 'blocked':
        return Icons.block;
      default:
        return Icons.circle_outlined;
    }
  }

  String _getPriorityLabel(String priority) {
    switch (priority) {
      case 'high':
        return 'Yuqori';
      case 'medium':
        return 'O\'rta';
      case 'low':
        return 'Past';
      default:
        return 'O\'rta';
    }
  }

  String _formatDate(String date) {
    try {
      final dt = DateTime.parse(date);
      return '${dt.day}.${dt.month}.${dt.year}';
    } catch (e) {
      return date;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'time_tracking_controller.dart';

class TimeTrackingPage extends GetView<TimeTrackingController> {
  const TimeTrackingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ish vaqti'),
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: controller.viewHistory,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Active session or start card
              Obx(() => controller.hasActiveSession.value
                  ? _buildActiveSessionCard()
                  : _buildStartCard()),
              SizedBox(height: 24.h),
              
              // Today's summary
              _buildTodaySummary(),
              SizedBox(height: 24.h),
              
              // This week summary
              _buildWeekSummary(),
              SizedBox(height: 24.h),
              
              // Recent sessions
              _buildRecentSessions(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildActiveSessionCard() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green[400]!, Colors.green[600]!],
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.timer, color: Colors.white, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ish davom etmoqda',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Obx(() => Text(
                      controller.sessionProject.value,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    )),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          
          // Timer
          Obx(() => Text(
            controller.sessionDuration.value,
            style: TextStyle(
              fontSize: 48.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 2,
            ),
          )),
          SizedBox(height: 8.h),
          
          Obx(() => Text(
            'Boshlangan vaqt: ${controller.sessionStartTime.value}',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white.withOpacity(0.9),
            ),
          )),
          SizedBox(height: 24.h),
          
          // Stop button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.stopSession,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.green[700],
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.stop_circle_outlined, size: 24.sp),
                  SizedBox(width: 8.w),
                  Text(
                    'Ishni tugatish',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartCard() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey[300]!, width: 2),
      ),
      child: Column(
        children: [
          Icon(
            Icons.play_circle_filled,
            size: 64.sp,
            color: Color(0xFF2563EB),
          ),
          SizedBox(height: 16.h),
          Text(
            'Ishni boshlash',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Vaqtni qayd qilish uchun sessiyani boshlang',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 24.h),
          
          // Project selector
          Obx(() => DropdownButtonFormField<String>(
            value: controller.selectedProject.value.isEmpty 
                ? null 
                : controller.selectedProject.value,
            decoration: InputDecoration(
              labelText: 'Loyiha tanlang',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              prefixIcon: Icon(Icons.folder_outlined),
            ),
            items: controller.projects.map((project) {
              return DropdownMenuItem(
                value: project['id'].toString(),
                child: Text(project['name']),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                controller.selectedProject.value = value;
              }
            },
          )),
          SizedBox(height: 16.h),
          
          // Task selector (optional)
          Obx(() => controller.projectTasks.isNotEmpty
              ? DropdownButtonFormField<String>(
                  value: controller.selectedTask.value.isEmpty 
                      ? null 
                      : controller.selectedTask.value,
                  decoration: InputDecoration(
                    labelText: 'Vazifa (ixtiyoriy)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    prefixIcon: Icon(Icons.task_outlined),
                  ),
                  items: controller.projectTasks.map((task) {
                    return DropdownMenuItem(
                      value: task['id'].toString(),
                      child: Text(task['title']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    controller.selectedTask.value = value ?? '';
                  },
                )
              : SizedBox.shrink()),
          SizedBox(height: 24.h),
          
          // Start button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.startSession,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_arrow, size: 24.sp),
                  SizedBox(width: 8.w),
                  Text(
                    'Boshlash',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodaySummary() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bugun',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.timer_outlined,
                  label: 'Jami vaqt',
                  value: controller.todayTotalTime.value,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.timeline,
                  label: 'Sessiyalar',
                  value: controller.todaySessions.value,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeekSummary() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.purple[50],
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bu hafta',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.purple[900],
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.timer_outlined,
                  label: 'Jami vaqt',
                  value: controller.weekTotalTime.value,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.calendar_today,
                  label: 'Ishlangan kunlar',
                  value: controller.weekWorkDays.value,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, size: 24.sp, color: Color(0xFF2563EB)),
        SizedBox(height: 8.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentSessions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'So\'nggi sessiyalar',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12.h),
        Obx(() {
          if (controller.recentSessions.isEmpty) {
            return Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: Text(
                  'Sessiyalar yo\'q',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: controller.recentSessions.length,
            separatorBuilder: (_, __) => SizedBox(height: 8.h),
            itemBuilder: (context, index) {
              final session = controller.recentSessions[index];
              return _buildSessionCard(session);
            },
          );
        }),
      ],
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: Colors.green[100],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.timer, color: Colors.green[700], size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session['project_name'] ?? 'Loyiha',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  session['duration'] ?? '0s',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            session['date'] ?? '',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
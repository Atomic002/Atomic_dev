import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'team_controller.dart';

class TeamPage extends GetView<TeamController> {
  const TeamPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Jamoa'),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: controller.search,
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats overview
          _buildStatsOverview(),
          
          // Team members list
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              }

              if (controller.teamMembers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 64.sp, color: Colors.grey[400]),
                      SizedBox(height: 16.h),
                      Text(
                        'Jamoa a\'zolari yo\'q',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.loadTeamMembers,
                child: ListView.separated(
                  padding: EdgeInsets.all(16.w),
                  itemCount: controller.teamMembers.length,
                  separatorBuilder: (_, __) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final member = controller.teamMembers[index];
                    return _buildMemberCard(member);
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: Obx(() => controller.canAddMember.value
          ? FloatingActionButton.extended(
              onPressed: controller.addMember,
              icon: Icon(Icons.person_add),
              label: Text('A\'zo qo\'shish'),
            )
          : SizedBox.shrink()),
    );
  }

  Widget _buildStatsOverview() {
    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Obx(() => Row(
        children: [
          Expanded(
            child: _buildStatItem(
              icon: Icons.people,
              label: 'Jami',
              value: controller.totalMembers.value.toString(),
            ),
          ),
          Container(width: 1, height: 40.h, color: Colors.white.withOpacity(0.3)),
          Expanded(
            child: _buildStatItem(
              icon: Icons.online_prediction,
              label: 'Online',
              value: controller.onlineMembers.value.toString(),
            ),
          ),
          Container(width: 1, height: 40.h, color: Colors.white.withOpacity(0.3)),
          Expanded(
            child: _buildStatItem(
              icon: Icons.work,
              label: 'Ishlayapti',
              value: controller.workingMembers.value.toString(),
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24.sp),
        SizedBox(height: 8.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final status = member['status'] ?? 'offline';
    final isWorking = member['is_working'] ?? false;
    
    Color statusColor = status == 'online' 
        ? Colors.green 
        : status == 'working'
            ? Colors.blue
            : Colors.grey;

    return GestureDetector(
      onTap: () => controller.viewMemberProfile(member['user_id']),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            // Avatar with status indicator
            Stack(
              children: [
                CircleAvatar(
                  radius: 28.r,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: member['avatar_url'] != null
                      ? NetworkImage(member['avatar_url'])
                      : null,
                  child: member['avatar_url'] == null
                      ? Icon(Icons.person, size: 28.sp, color: Colors.grey[600])
                      : null,
                ),
                if (isWorking)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 16.w,
                      height: 16.w,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: 12.w),
            
            // Member info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member['full_name'] ?? 'User',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    member['position_name'] ?? 'Pozitsiya',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (isWorking) ...[
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(Icons.timer, size: 12.sp, color: Colors.blue),
                        SizedBox(width: 4.w),
                        Text(
                          member['work_duration'] ?? '0:00',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            
            // Status badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Text(
                _getStatusLabel(status, isWorking),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusLabel(String status, bool isWorking) {
    if (isWorking) return 'Ishlayapti';
    if (status == 'online') return 'Online';
    return 'Offline';
  }
}
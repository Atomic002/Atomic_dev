import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'settings_controller.dart';

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sozlamalar'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Company settings
            if (controller.isOwnerOrAdmin.value) ...[
              _buildSectionTitle('Kompaniya'),
              _buildCompanySettings(),
              SizedBox(height: 24.h),
            ],
            
            // App settings
            _buildSectionTitle('Ilova'),
            _buildAppSettings(),
            SizedBox(height: 24.h),
            
            // Account settings
            _buildSectionTitle('Akkaunt'),
            _buildAccountSettings(),
            SizedBox(height: 24.h),
            
            // About
            _buildSectionTitle('Ma\'lumot'),
            _buildAbout(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCompanySettings() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          _buildSettingTile(
            icon: Icons.business,
            title: 'Kompaniya ma\'lumotlari',
            subtitle: controller.companyName.value,
            onTap: controller.editCompanyInfo,
          ),
          Divider(height: 1),
          _buildSettingTile(
            icon: Icons.people,
            title: 'Xodimlar',
            subtitle: '${controller.employeeCount.value} xodim',
            onTap: controller.manageEmployees,
          ),
          Divider(height: 1),
          _buildSettingTile(
            icon: Icons.security,
            title: 'Rollar va ruxsatlar',
            onTap: controller.manageRoles,
          ),
          Divider(height: 1),
          _buildSettingTile(
            icon: Icons.business_center,
            title: 'Bo\'limlar va jamoalar',
            onTap: controller.manageDepartments,
          ),
        ],
      ),
    );
  }

  Widget _buildAppSettings() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Obx(() => _buildSettingTile(
            icon: Icons.notifications,
            title: 'Bildirishnomalar',
            trailing: Switch(
              value: controller.notificationsEnabled.value,
              onChanged: controller.toggleNotifications,
            ),
          )),
          Divider(height: 1),
          _buildSettingTile(
            icon: Icons.language,
            title: 'Til',
            subtitle: controller.selectedLanguage.value,
            onTap: controller.changeLanguage,
          ),
          Divider(height: 1),
          Obx(() => _buildSettingTile(
            icon: Icons.dark_mode,
            title: 'Tungi rejim',
            trailing: Switch(
              value: controller.darkModeEnabled.value,
              onChanged: controller.toggleDarkMode,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildAccountSettings() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          _buildSettingTile(
            icon: Icons.person,
            title: 'Profil sozlamalari',
            onTap: controller.editProfile,
          ),
          Divider(height: 1),
          _buildSettingTile(
            icon: Icons.lock,
            title: 'Parolni o\'zgartirish',
            onTap: controller.changePassword,
          ),
          Divider(height: 1),
          _buildSettingTile(
            icon: Icons.logout,
            title: 'Chiqish',
            titleColor: Colors.red,
            onTap: controller.logout,
          ),
        ],
      ),
    );
  }

  Widget _buildAbout() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          _buildSettingTile(
            icon: Icons.info,
            title: 'Versiya',
            subtitle: '1.0.0',
          ),
          Divider(height: 1),
          _buildSettingTile(
            icon: Icons.privacy_tip,
            title: 'Maxfiylik siyosati',
            onTap: controller.showPrivacyPolicy,
          ),
          Divider(height: 1),
          _buildSettingTile(
            icon: Icons.help,
            title: 'Yordam',
            onTap: controller.showHelp,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? titleColor,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: Color(0xFF2563EB).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(icon, color: Color(0xFF2563EB), size: 20.sp),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: FontWeight.w500,
          color: titleColor,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
            )
          : null,
      trailing: trailing ?? (onTap != null ? Icon(Icons.chevron_right) : null),
      onTap: onTap,
    );
  }
}

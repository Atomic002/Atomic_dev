import 'package:atomic_dev/routes/app_routes.dart';
import 'package:get/get.dart';

// All imports
import '../modules/splash/splash_page.dart';
import '../modules/splash/splash_binding.dart';
import '../modules/auth/login/login_page.dart';
import '../modules/auth/login/login_binding.dart';
import '../modules/auth/register/register_page.dart';
import '../modules/auth/register/register_binding.dart';
import '../modules/dashboard/dashboard_page.dart';
import '../modules/dashboard/dashboard_binding.dart';
import '../modules/time_tracking/time_tracking_page.dart';
import '../modules/time_tracking/time_tracking_binding.dart';
import '../modules/tasks/tasks_page.dart';
import '../modules/tasks/tasks_binding.dart';
import '../modules/daily_plan/daily_plan_page.dart';
import '../modules/daily_plan/daily_plan_binding.dart';
import '../modules/team/team_page.dart';
import '../modules/team/team_binding.dart';
import '../modules/profile/profile_page.dart';
import '../modules/profile/profile_binding.dart';
import '../modules/leaves/leaves_page.dart';
import '../modules/leaves/leaves_binding.dart';
import '../modules/settings/settings_page.dart';
import '../modules/settings/settings_binding.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.SPLASH,
      page: () => const SplashPage(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => const LoginPage(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.REGISTER,
      page: () => const RegisterPage(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: AppRoutes.DASHBOARD,
      page: () => const DashboardPage(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: AppRoutes.TIME_TRACKING,
      page: () => const TimeTrackingPage(),
      binding: TimeTrackingBinding(),
    ),
    GetPage(
      name: AppRoutes.TASKS,
      page: () => const TasksPage(),
      binding: TasksBinding(),
    ),
    GetPage(
      name: AppRoutes.DAILY_PLAN,
      page: () => const DailyPlanPage(),
      binding: DailyPlanBinding(),
    ),
    GetPage(
      name: AppRoutes.TEAM,
      page: () => const TeamPage(),
      binding: TeamBinding(),
    ),
    GetPage(
      name: AppRoutes.PROFILE,
      page: () => const ProfilePage(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.LEAVES,
      page: () => const LeavesPage(),
      binding: LeavesBinding(),
    ),
    GetPage(
      name: AppRoutes.SETTINGS,
      page: () => const SettingsPage(),
      binding: SettingsBinding(),
    ),
  ];
}

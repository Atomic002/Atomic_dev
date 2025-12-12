import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Core
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

// Services
import 'services/supabase_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    print('Initializing Supabase...'); // Debug log

    // Initialize Supabase
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );

    print('Supabase initialized successfully'); // Debug log

    // Initialize services
    print('Initializing StorageService...'); // Debug log
    await Get.putAsync(() => StorageService().init());
    print('StorageService initialized'); // Debug log

    print('Initializing SupabaseService...'); // Debug log
    Get.put(SupabaseService());
    print('SupabaseService initialized'); // Debug log

    runApp(const AtmicDevHubApp());
  } catch (e) {
    print('Error in main: $e');
    // Show error dialog or fallback UI
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text('Initialization Error'),
                SizedBox(height: 8),
                Text(e.toString()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AtmicDevHubApp extends StatelessWidget {
  const AtmicDevHubApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Atmic Dev Hub',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          initialRoute: AppRoutes.SPLASH,
          getPages: AppPages.routes,
          debugShowCheckedModeBanner: false,
          defaultTransition: Transition.cupertino,
          // Add error handling
          onInit: () {
            print('App initialized');
          },
          onReady: () {
            print('App ready');
          },
          onDispose: () {
            print('App disposed');
          },
        );
      },
    );
  }
}

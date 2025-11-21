import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'views/splash.dart';
import 'theme/app_theme.dart';
import 'database/app_database.dart';
import 'database/viewmodels/user_viewmodel.dart';
import 'database/viewmodels/device_viewmodel.dart';
import 'database/viewmodels/message_viewmodel.dart';
import 'database/viewmodels/resource_viewmodel.dart';
import 'database/viewmodels/alert_viewmodel.dart';
import 'database/viewmodels/activity_log_viewmodel.dart';
import 'database/viewmodels/notification_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final database = AppDatabase.instance;
  final isInitialized = await database.isDatabaseInitialized();
  
  if (isInitialized) {
    debugPrint('Database initialized successfully');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserViewModel()),
        ChangeNotifierProvider(create: (_) => DeviceViewModel()),
        ChangeNotifierProvider(create: (_) => MessageViewModel()),
        ChangeNotifierProvider(create: (_) => ResourceViewModel()),
        ChangeNotifierProvider(create: (_) => AlertViewModel()),
        ChangeNotifierProvider(create: (_) => ActivityLogViewModel()),
        ChangeNotifierProvider(create: (_) => NotificationViewModel()),
      ],
      child: MaterialApp(
        title: 'BEACON',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        // darkTheme: AppTheme.lightTheme,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
      ),
    );
  }
}

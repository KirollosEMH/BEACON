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
import 'database/viewmodels/network_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final database = AppDatabase.instance;
  final isInitialized = await database.isDatabaseInitialized();
  
  if (isInitialized) {
    debugPrint('Database initialized successfully');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        AppDatabase.instance.close();
        debugPrint('[App] Database closed - app inactive');
        break;
      case AppLifecycleState.resumed:
        debugPrint('[App] Database will reopen on access');
        break;
      case AppLifecycleState.detached:
        AppDatabase.instance.close();
        break;
      default:
        break;
    }
  }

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
        ChangeNotifierProvider(create: (_) => NetworkViewModel()),
      ],
      child: MaterialApp(
        title: 'BEACON',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
      ),
    );
  }
}

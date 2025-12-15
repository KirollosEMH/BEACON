import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'views/splash.dart';
import 'theme/app_theme.dart';
import 'database/app_database.dart';
import 'database/viewmodels/user_viewmodel.dart';
import 'database/viewmodels/notification_viewmodel.dart';
import 'database/viewmodels/room_viewmodel.dart';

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
        ChangeNotifierProvider(create: (_) => NotificationViewModel()),
        ChangeNotifierProvider(create: (_) => RoomViewModel()),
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

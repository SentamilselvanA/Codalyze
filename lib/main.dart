import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/task_model.dart';
import 'models/leetcode_model.dart';
import 'models/coding_profile_model.dart';
import 'providers/timer_provider.dart';
import 'providers/task_provider.dart';
import 'providers/leetcode_provider.dart';
import 'providers/coding_profile_provider.dart';
import 'models/focus_area_model.dart';
import 'screens/dashboard_screen.dart';
import 'screens/main_nav_page.dart';
import 'providers/user_provider.dart';
import 'providers/theme_provider.dart';
import 'utils/app_colors.dart';

import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  
  // Register Adapters
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(TaskCategoryAdapter());
  Hive.registerAdapter(TaskStatusAdapter());
  Hive.registerAdapter(TaskPriorityAdapter());
  Hive.registerAdapter(RecurrenceTypeAdapter());
  Hive.registerAdapter(SubTaskAdapter());
  
  // Register LeetCode Adapters
  Hive.registerAdapter(LeetCodeDifficultyAdapter());
  Hive.registerAdapter(LeetCodeQuestionStatusAdapter());
  Hive.registerAdapter(LeetCodeQuestionAdapter());
  Hive.registerAdapter(LeetCodeContestAdapter());
  Hive.registerAdapter(LeetCodeProfileAdapter());
  Hive.registerAdapter(LeetCodeSnapshotAdapter());

  // Register Coding Profile Adapters
  Hive.registerAdapter(CodingPlatformAdapter());
  Hive.registerAdapter(CodingProfileAdapter());

  // Register Focus Area Adapters
  Hive.registerAdapter(FocusAreaAdapter());
  Hive.registerAdapter(FocusAreaStatusAdapter());
  
  // Initialize Services
  await NotificationService().init();
  
  final taskProvider = TaskProvider();
  await taskProvider.init();

  final leetcodeProvider = LeetCodeProvider();
  await leetcodeProvider.init();

  final userProvider = UserProvider();
  await userProvider.init();

  final codingProfileProvider = CodingProfileProvider();
  await codingProfileProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: taskProvider),
        ChangeNotifierProvider.value(value: leetcodeProvider),
        ChangeNotifierProvider.value(value: userProvider),
        ChangeNotifierProvider.value(value: codingProfileProvider),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => TimerProvider()),
      ],
      child: const MyApp(),
    ),
  );
}



class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Personal Task & Goal Tracker',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.themeData,
          home: const MainNavPage(),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'screens/welcome.dart';
import 'data/seed_data.dart';
import 'widgets/connectivity_banner.dart'; // Import the banner

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await seedQuizzes(); 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SDG Quiz Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF),
          brightness: Brightness.dark,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1C2341),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const WelcomeScreen(),
      // WE USE THE BUILDER HERE INSTEAD
      builder: (context, child) {
        return ConnectivityBanner(child: child!);
      },
    );
  }
}
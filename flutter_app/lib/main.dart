import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/main_navigator/screens/navigator.dart';
import 'package:flutter_application_1/services/parking_alert_service.dart';

// ────────────────────────────────────────────
// 1. THEME NOTIFIER (persistent)
// ────────────────────────────────────────────
class ThemeNotifier extends ValueNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.light) {
    _loadTheme();
  }

  bool get isDarkMode => value == ThemeMode.dark;

  void toggle() {
    value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    _saveTheme();
  }

  void setDark(bool val) {
    value = val ? ThemeMode.dark : ThemeMode.light;
    _saveTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('isDarkMode') ?? false;
    value = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> _saveTheme() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDarkMode);
  }
}

// ────────────────────────────────────────────
// 2. APP ENTRY POINT
// ────────────────────────────────────────────
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Start the parking alert service (checks every 30 sec)
  ParkingAlertService().start();

  runApp(MyApp());
}

// ────────────────────────────────────────────
// 3. ROOT WIDGET
// ────────────────────────────────────────────
class MyApp extends StatelessWidget {
  MyApp({super.key});

  final ThemeNotifier themeNotifier = ThemeNotifier();
  static const primaryColor = Colors.teal;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'My App',
          themeMode: mode,

          // Light Theme
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xfff5f6fa),
            colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
            appBarTheme: const AppBarTheme(
              backgroundColor: primaryColor,
              elevation: 0,
              centerTitle: true,
              toolbarHeight: 80,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              titleTextStyle: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              iconTheme: IconThemeData(color: Colors.white),
            ),
          ),

          // Dark Theme
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121212),
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryColor,
              brightness: Brightness.dark,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.black87,
              elevation: 0,
              centerTitle: true,
              toolbarHeight: 80,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              titleTextStyle: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              iconTheme: IconThemeData(color: Colors.white),
            ),
          ),

          home: MainNavigator(themeNotifier: themeNotifier),
        );
      },
    );
  }
}

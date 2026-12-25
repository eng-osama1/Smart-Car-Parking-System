import 'package:flutter/material.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/main_navigator/screens/page1.dart';
import 'package:flutter_application_1/main_navigator/screens/page2.dart';
import 'package:flutter_application_1/main_navigator/screens/page3.dart';
import 'package:flutter_application_1/main_navigator/screens/page4.dart';
import 'package:flutter_application_1/main_navigator/widgets/bottom_navigation_bar.dart';
import 'package:flutter_application_1/main_navigator/widgets/bottom_navigation_bar_item_widget.dart';

class MainNavigator extends StatefulWidget {
  final ThemeNotifier themeNotifier;

  const MainNavigator({Key? key, required this.themeNotifier})
    : super(key: key);

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _currentIndex = 0;
  late final List<Widget> screens;

  @override
  void initState() {
    super.initState();

    // Initialize screens here so we can pass themeNotifier
    screens = [
      const Page1(),
      const Page2(),
      const DashboardScreen(),
      SettingsScreen(themeNotifier: widget.themeNotifier), // ✅ pass notifier
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBarWidget(
        backgroundColor: Colors.teal.withValues(alpha: 0.5),
        onTap: onSelectItem,
        items: [
          BottomNavigationBarItemModel(
            iconColor: _currentIndex == 0
                ? Colors.black
                : Colors.black.withValues(alpha: 0.3),
            label: 'Parking',
            icon: Icons.directions_car_filled_rounded,
            activeColor: Colors.teal,
            isActive: _currentIndex == 0,
          ),
          BottomNavigationBarItemModel(
            iconColor: _currentIndex == 1
                ? Colors.black
                : Colors.black.withValues(alpha: 0.3),
            label: 'Data',
            icon: Icons.table_chart_rounded,
            activeColor: Colors.teal.withValues(alpha: 0.12),
            isActive: _currentIndex == 1,
          ),
          BottomNavigationBarItemModel(
            iconColor: _currentIndex == 2
                ? Colors.black
                : Colors.black.withValues(alpha: 0.3),
            label: 'Analytics',
            icon: Icons.analytics_sharp,
            activeColor: Colors.teal.withValues(alpha: 0.12),
            isActive: _currentIndex == 2,
          ),
          BottomNavigationBarItemModel(
            iconColor: _currentIndex == 3
                ? Colors.black
                : Colors.black.withValues(alpha: 0.3),
            label: 'Settings',
            icon: Icons.settings_rounded,
            activeColor: Colors.teal.withValues(alpha: 0.12),
            isActive: _currentIndex == 3,
          ),
        ],
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
    );
  }

  void onSelectItem(int index) {
    setState(() {
      _currentIndex = index;
    });
  }
}

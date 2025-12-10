import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/screens/home_screen.dart';
import 'package:ita_gh_surveyor_gps/control_points_screen.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ControlPointsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.darkRed,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.gps_fixed),
            label: 'Converter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Control Points',
          ),
        ],
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
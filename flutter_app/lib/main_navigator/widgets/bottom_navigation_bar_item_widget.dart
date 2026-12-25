import 'package:flutter/material.dart';

class BottomNavigationBarItemModel {
  final String label;
  final IconData icon;
  final Color? activeColor;
  final bool isActive;
  final Color? iconColor;

  BottomNavigationBarItemModel({
    this.iconColor,
    required this.label,
    required this.icon,
    required this.activeColor,
    required this.isActive,
  });
}

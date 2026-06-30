import 'package:flutter/material.dart';

class AppModule {
  const AppModule({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.toolCount,
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final int toolCount;
  final bool isAvailable;
}

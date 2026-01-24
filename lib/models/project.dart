import 'package:flutter/material.dart';

/// Model representing a project in the application.
class Project {
  final String title;
  final String fileSize;
  final Color color;
  final IconData icon;

  const Project({
    required this.title,
    required this.fileSize,
    required this.color,
    required this.icon,
  });
}

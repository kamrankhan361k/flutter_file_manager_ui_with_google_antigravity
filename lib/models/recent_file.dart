import 'package:flutter/material.dart';

/// Model representing a recent file in the application.
class RecentFile {
  final String title;
  final String date;
  final Color iconColor;
  final Color folderColor;

  const RecentFile({
    required this.title,
    required this.date,
    required this.iconColor,
    required this.folderColor,
  });
}

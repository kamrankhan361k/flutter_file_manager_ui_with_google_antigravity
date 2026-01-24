import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A card widget representing a single file.
///
/// Displays an icon, title, and date. Designed for use in grid layouts.
class FileCard extends StatelessWidget {
  final String title;
  final String date;
  final Color iconColor;
  final Color folderColor;

  const FileCard({
    super.key,
    required this.title,
    required this.date,
    required this.iconColor,
    required this.folderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08), // Soft shadow
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: folderColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.folder, size: 32, color: iconColor),
          ),
          const Spacer(),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.black38),
          ),
        ],
      ),
    );
  }
}

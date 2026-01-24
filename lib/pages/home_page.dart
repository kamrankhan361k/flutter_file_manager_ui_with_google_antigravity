import 'package:file_manager_ui/models/project.dart';
import 'package:file_manager_ui/models/recent_file.dart';
import 'package:file_manager_ui/pages/widgets/header.dart';
import 'package:file_manager_ui/pages/widgets/project_sidebar.dart';
import 'package:file_manager_ui/pages/widgets/recent_files_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

/// The main Home Page widget of the File Manager application.
///
/// Coordinates the [RecentFilesGrid] and the [ProjectSidebar] interaction,
/// allowing dropping projects onto recent file folders.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Sample data for projects, using the strong-typed Project model.
  final List<Project> projects = [
    const Project(
      title: 'Project offer',
      fileSize: '0.7M',
      color: Color(0xFFFF7043), // Deep Orange
      icon: Icons.description,
    ),
    const Project(
      title: 'File move',
      fileSize: '1.7M',
      color: Color(0xFF7E57C2), // Deep Purple
      icon: Icons.drive_file_move,
    ),
    const Project(
      title: 'Finance',
      fileSize: '5.8M',
      color: Color(0xFF26A69A), // Teal/Green
      icon: Icons.insert_chart,
    ),
    const Project(
      title: 'Source File',
      fileSize: '3.4M',
      color: Color(0xFFFFCA28), // Amber
      icon: Icons.diamond,
    ),
    const Project(
      title: 'Resume',
      fileSize: '0.7M',
      color: Color(0xFFFF7043), // Deep Orange
      icon: Icons.description,
    ),
    const Project(
      title: 'Guidline',
      fileSize: '1.2M',
      color: Color(0xFFFFCA28), // Amber
      icon: Icons.diamond,
    ),
  ];

  // Sample data for recent files, using the strong-typed RecentFile model.
  final List<RecentFile> recentFiles = [
    const RecentFile(
      title: 'Important file',
      date: '07.11.2019',
      iconColor: Color(0xFF4DB6AC), // Teal
      folderColor: Color(0xFFE0F2F1), // Light Teal bg
    ),
    const RecentFile(
      title: 'Document',
      date: '09.11.2019',
      iconColor: Color(0xFFFFB300), // Amber
      folderColor: Color(0xFFFFF8E1), // Light Amber bg
    ),
    const RecentFile(
      title: 'Principle',
      date: '08.11.2019',
      iconColor: Color(0xFF7E57C2), // Purple
      folderColor: Color(0xFFEDE7F6), // Light Purple bg
    ),
    const RecentFile(
      title: 'Excel files',
      date: '10.11.2019',
      iconColor: Color(0xFF7CB342), // Green
      folderColor: Color(0xFFF1F8E9), // Light Green bg
    ),
  ];

  /// List of currently selected project indices for multi-selection.
  final List<int> selectedIndices = [];

  /// Returns true if at least one project interacts with selection.
  bool get isSelectionMode => selectedIndices.isNotEmpty;

  /// Toggles the selection status of a project at [index].
  void _toggleSelection(int index) {
    setState(() {
      if (selectedIndices.contains(index)) {
        selectedIndices.remove(index);
      } else {
        selectedIndices.add(index);
      }
    });
  }

  bool isSidebarOpen = false;
  bool isDragging = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background and Main Content
          Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromARGB(255, 249, 227, 26),
                  Colors.white,
                  Colors.white,
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Animated Header Section
                    Column(
                          children: [
                            const Header(),
                            const SizedBox(height: 32),
                            Row(
                              children: [
                                Text(
                                  'Recent',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Colors.black54,
                                ),
                                const Spacer(),
                                const Icon(
                                  Icons.grid_view,
                                  color: Colors.black26,
                                  size: 24,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                          ],
                        )
                        .animate(target: isSidebarOpen ? 1 : 0)
                        .fadeOut(duration: const Duration(milliseconds: 200)),

                    // Recent Files Grid Area
                    RecentFilesGrid(
                      recentFiles: recentFiles,
                      isSidebarOpen: isSidebarOpen,
                      onOpenSidebar: () {
                        setState(() {
                          isSidebarOpen = true;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Sliding Project Sidebar
          ProjectSidebar(
            projects: projects,
            isSidebarOpen: isSidebarOpen,
            selectedIndices: selectedIndices,
            isSelectionMode: isSelectionMode,
            isDragging: isDragging,
            onToggleSelection: _toggleSelection,
            onClose: () {
              setState(() {
                isSidebarOpen = false;
              });
            },
            onDragStarted: () {
              setState(() {
                isSidebarOpen = false;
                isDragging = true;
              });
            },
            onDragEnd: () {
              setState(() {
                isDragging = false;
                selectedIndices.clear();
              });
            },
          ),
        ],
      ),
    );
  }
}

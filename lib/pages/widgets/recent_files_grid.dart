import 'package:file_manager_ui/models/project.dart';
import 'package:file_manager_ui/models/recent_file.dart';
import 'package:file_manager_ui/pages/widgets/file_card.dart';
import 'package:file_manager_ui/pages/widgets/project_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// A grid widget displaying recent files.
///
/// Supports dropping [Project] items onto files to simulate moving them.
class RecentFilesGrid extends StatefulWidget {
  final List<RecentFile> recentFiles;
  final bool isSidebarOpen;
  final VoidCallback onOpenSidebar;

  const RecentFilesGrid({
    super.key,
    required this.recentFiles,
    required this.isSidebarOpen,
    required this.onOpenSidebar,
  });

  @override
  State<RecentFilesGrid> createState() => _RecentFilesGridState();
}

class _RecentFilesGridState extends State<RecentFilesGrid> {
  // Track which file card is currently animating a drop receipt
  final Map<int, bool> _droppingIndices = {};
  final Map<int, List<Project>> _droppedItems = {};
  final Map<int, Offset> _dropLocalOffsets = {};
  final List<GlobalKey> _fileKeys = [];

  @override
  void initState() {
    super.initState();
    _initializeKeys();
  }

  @override
  void didUpdateWidget(RecentFilesGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.recentFiles.length != oldWidget.recentFiles.length) {
      _initializeKeys();
    }
  }

  void _initializeKeys() {
    _fileKeys.clear();
    for (var i = 0; i < widget.recentFiles.length; i++) {
      _fileKeys.add(GlobalKey());
    }
  }

  /// Handles the drop event of projects onto a file.
  void _handleDrop(int index, List<Project> items, Offset globalDropPosition) {
    // Calculate local offset
    final RenderBox? box =
        _fileKeys[index].currentContext?.findRenderObject() as RenderBox?;
    Offset localOffset = Offset.zero;
    if (box != null) {
      localOffset = box.globalToLocal(globalDropPosition);
    }

    setState(() {
      _droppingIndices[index] = true;
      _droppedItems[index] = items;
      _dropLocalOffsets[index] = localOffset;
    });

    // Reset after animation
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _droppingIndices.remove(index);
          _droppedItems.remove(index);
          _dropLocalOffsets.remove(index);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GridView.builder(
        itemCount: widget.recentFiles.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          childAspectRatio: 0.85,
        ),
        itemBuilder: (context, index) {
          final file = widget.recentFiles[index];
          return InkWell(
            onTap: widget.onOpenSidebar,
            child: DragTarget<List<Project>>(
              onWillAcceptWithDetails: (details) => true,
              onAcceptWithDetails: (details) {
                _handleDrop(index, details.data, details.offset);
              },
              builder: (context, candidateData, rejectedData) {
                final isHovered = candidateData.isNotEmpty;
                final isDropping = _droppingIndices[index] ?? false;

                return Container(
                  key: _fileKeys[index],
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      FileCard(
                            title: file.title,
                            date: file.date,
                            iconColor: file.iconColor,
                            folderColor: file.folderColor,
                          )
                          .animate(target: isHovered ? 1 : 0) // Hover effect
                          .scaleXY(
                            end: 1.1,
                            duration: 200.ms,
                            curve: Curves.easeOut,
                          )
                          .animate(target: widget.isSidebarOpen ? 1 : 0)
                          .fadeOut(
                            delay: (index * 50).ms,
                            duration: 300.ms,
                            curve: Curves.easeOut,
                          )
                          .slideY(
                            delay: (index * 50).ms,
                            duration: 300.ms,
                            begin: 0,
                            end: 0.2, // Slide down 20%
                            curve: Curves.easeOut,
                          ),
                      if (isDropping && _droppedItems.containsKey(index))
                        ...List.generate(_droppedItems[index]!.length, (i) {
                          final item = _droppedItems[index]![i];
                          final dropOffset =
                              _dropLocalOffsets[index] ?? Offset.zero;

                          return LayoutBuilder(
                            builder: (context, constraints) {
                              final center = Offset(
                                constraints.maxWidth / 2,
                                constraints.maxHeight / 2,
                              );
                              final delta = dropOffset - center;

                              return SizedBox(
                                    width: 100, // Smaller representation
                                    child: ProjectCard(
                                      title: item.title,
                                      fileSize: item.fileSize,
                                      iconBgColor: item.color,
                                      icon: item.icon,
                                      isSelected: true,
                                    ),
                                  )
                                  .animate(delay: (i * 100).ms)
                                  .move(
                                    begin: delta, // Start at drop position
                                    end: Offset.zero, // End at center
                                    duration: 600.ms,
                                    curve: Curves.easeOutCubic,
                                  )
                                  .scaleXY(
                                    begin: 0.6,
                                    end: 0,
                                    duration: 600.ms,
                                    curve: Curves.easeIn,
                                  )
                                  .fadeOut(delay: 300.ms, duration: 300.ms);
                            },
                          );
                        }),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

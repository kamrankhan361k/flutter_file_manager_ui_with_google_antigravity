import 'package:file_manager_ui/models/project.dart';
import 'package:file_manager_ui/pages/widgets/project_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

/// A sliding sidebar widget displaying a grid of projects.
///
/// Supports text selection, multi-selection and drag-and-drop of projects.
class ProjectSidebar extends StatelessWidget {
  final List<Project> projects;
  final bool isSidebarOpen;
  final List<int> selectedIndices;
  final bool isSelectionMode;
  final bool isDragging;
  final Function(int) onToggleSelection;
  final VoidCallback onClose;
  final VoidCallback onDragStarted;
  final VoidCallback onDragEnd;

  const ProjectSidebar({
    super.key,
    required this.projects,
    required this.isSidebarOpen,
    required this.selectedIndices,
    required this.isSelectionMode,
    required this.isDragging,
    required this.onToggleSelection,
    required this.onClose,
    required this.onDragStarted,
    required this.onDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
          left: 30,
          right: 0,
          top: 0,
          bottom: 0,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(50.0)),
              color: Colors.white,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10.0,
                vertical: 40,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // Close icon right side
                  Row(
                    children: [
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: onClose,
                      ),
                    ],
                  ),

                  Column(
                        children: [
                          const Icon(
                            Icons.folder,
                            size: 80,
                            color: Color(0xFFFFB300), // Amber
                          ),

                          Text(
                            'Document',
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '24 files in total',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.black38,
                            ),
                          ),
                        ],
                      )
                      .animate(target: isSidebarOpen ? 1 : 0)
                      .moveX(
                        begin: 100,
                        end: 0,
                        duration: 500.ms,
                        curve: Curves.linear,
                      )
                      .fadeIn(duration: 500.ms, curve: Curves.linear),

                  Expanded(
                        child: GridView.builder(
                          itemCount: projects.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 0,
                                mainAxisSpacing: 0,
                                childAspectRatio: 0.9,
                              ),
                          itemBuilder: (context, index) {
                            final project = projects[index];
                            final isSelected = selectedIndices.contains(index);
                            // 1-based index of selection order
                            final selectionOrder = isSelected
                                ? selectedIndices.indexOf(index) + 1
                                : null;

                            final projectCard = ProjectCard(
                              title: project.title,
                              fileSize: project.fileSize,
                              iconBgColor: project.color,
                              icon: project.icon,
                              isSelected: isSelected,
                              selectionIndex: selectionOrder,
                              onTap: () {
                                if (isSelectionMode) {
                                  onToggleSelection(index);
                                }
                              },
                              onLongPress: () {
                                if (!isSelected) {
                                  onToggleSelection(index);
                                }
                              },
                            );

                            if (!isSelected) {
                              return projectCard;
                            }

                            // If we are dragging (any card), and this card is selected,
                            // we want to hide it from the grid so it looks like it joined the stack.
                            if (isDragging) {
                              return const SizedBox();
                            }

                            final dragData = selectedIndices.length > 1
                                ? selectedIndices
                                      .map((i) => projects[i])
                                      .toList()
                                : [project];

                            return LongPressDraggable<List<Project>>(
                              data: dragData,
                              delay: const Duration(milliseconds: 300),
                              onDragStarted: onDragStarted,
                              onDragEnd: (details) => onDragEnd(),
                              onDraggableCanceled: (velocity, offset) =>
                                  onDragEnd(),
                              onDragCompleted: onDragEnd,
                              feedback: Material(
                                color: Colors.transparent,
                                child: SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.4,
                                  child: dragData.length > 1
                                      ? Stack(
                                          clipBehavior: Clip.none,
                                          children: List.generate(
                                            dragData.length > 3
                                                ? 3
                                                : dragData.length,
                                            (i) {
                                              // Animate them merging together
                                              // Start from a larger offset and move to the stack offset
                                              return Transform.translate(
                                                offset: Offset(
                                                  i * 10.0,
                                                  i * 10.0,
                                                ),
                                                child: ProjectCard(
                                                  title: dragData[i].title,
                                                  fileSize:
                                                      dragData[i].fileSize,
                                                  iconBgColor:
                                                      dragData[i].color,
                                                  icon: dragData[i].icon,
                                                  isSelected: true,
                                                ),
                                              ).animate().move(
                                                begin: Offset(i * 50, i * 50),
                                                end: Offset.zero,
                                                duration: 400.ms,
                                                curve: Curves.easeOutBack,
                                              );
                                            },
                                          ).reversed.toList(),
                                        )
                                      : Transform.rotate(
                                          angle: 0.1,
                                          child: ProjectCard(
                                            title: project.title,
                                            fileSize: project.fileSize,
                                            iconBgColor: project.color,
                                            icon: project.icon,
                                            isSelected:
                                                true, // Show as selected in dragging state
                                          ),
                                        ),
                                ),
                              ),
                              childWhenDragging: const SizedBox(),
                              child: projectCard,
                            );
                          },
                        ),
                      )
                      .animate(target: isSidebarOpen ? 1 : 0)
                      .moveX(
                        begin: 100,
                        end: 0,
                        duration: 500.ms,
                        curve: Curves.linear,
                      )
                      .fadeIn(duration: 500.ms, curve: Curves.linear),
                ],
              ),
            ),
          ),
        )
        .animate(target: isSidebarOpen ? 1 : 0)
        .slide(
          delay: const Duration(milliseconds: 100),
          duration: const Duration(milliseconds: 400),
          begin: const Offset(1, 0),
          end: Offset.zero,
          curve: Curves.easeOutCubic,
        );
  }
}

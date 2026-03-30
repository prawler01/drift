import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../widgets/sidebar_drawer.dart';
import '../widgets/task_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/ai_summary_card.dart';
import '../widgets/streak_badge.dart';
import 'task_editor_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _onComplete(int taskId) async {
    final wasCompleted = await ref.read(tasksProvider.notifier).completeTask(taskId);
    if (wasCompleted) {
      _confettiController.play();
      final count = ref.read(completionCountProvider.notifier).state += 1;

      String msg;
      if (count >= 5) {
        msg = 'Task machine! 🏆';
      } else if (count >= 4) {
        msg = 'Unstoppable! 🔥';
      } else if (count >= 3) {
        msg = '3 in a row! You\'re on fire 🔥';
      } else {
        final messages = ['Nice work! 🎉', 'Crushed it! 💪', 'One down! ✨', 'Keep going! 🚀'];
        msg = messages[count % messages.length];
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            duration: Duration(seconds: 2),
            backgroundColor: AppTheme.bgSecondary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: EdgeInsets.fromLTRB(16, 0, 16, 16),
          ),
        );
      }
    }
  }

  void _openEditor([Task? task]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskEditorSheet(editingTask: task),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = ref.watch(filteredTasksProvider);
    final lists = ref.watch(listsProvider);
    final activeListId = ref.watch(activeListIdProvider);
    final streak = ref.watch(streakProvider);

    final activeList = activeListId != null
        ? lists.where((l) => l.id == activeListId).firstOrNull
        : null;
    final title = activeList != null ? '${activeList.icon} ${activeList.name}' : 'All Tasks';

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                if (activeList == null)
                  Text(
                    'One thing at a time.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textTertiary, fontWeight: FontWeight.w400),
                  ),
              ],
            ),
            actions: [
              streak.when(
                data: (s) => Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: StreakBadge(streak: s),
                ),
                loading: () => SizedBox.shrink(),
                error: (_, __) => SizedBox.shrink(),
              ),
            ],
          ),
          drawer: SidebarDrawer(),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _openEditor(),
            child: Icon(Icons.add, size: 28),
          ),
          body: filtered.active.isEmpty && filtered.completed.isEmpty
              ? EmptyStateWidget()
              : ListView(
                  children: [
                    // AI Summary
                    AISummaryCard(),

                    // Active tasks (reorderable)
                    if (filtered.active.isNotEmpty)
                      ReorderableListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: filtered.active.length,
                        onReorder: (oldIndex, newIndex) {
                          ref.read(tasksProvider.notifier).reorderTasks(oldIndex, newIndex);
                        },
                        proxyDecorator: (child, i, animation) {
                          return AnimatedBuilder(
                            animation: animation,
                            builder: (context, child) => Material(
                              elevation: 6,
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              child: child,
                            ),
                            child: child,
                          );
                        },
                        itemBuilder: (context, index) {
                          final task = filtered.active[index];
                          return TaskTile(
                            key: ValueKey(task.id),
                            task: task,
                            onComplete: () => _onComplete(task.id!),
                            onTap: () => _openEditor(task),
                            onDelete: () {
                              ref.read(tasksProvider.notifier).deleteTask(task.id!);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Task deleted'), duration: Duration(seconds: 2)),
                              );
                            },
                          );
                        },
                      ),

                    // Completed section
                    if (filtered.completed.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Divider(color: Theme.of(context).dividerColor),
                            SizedBox(height: 4),
                            Text(
                              'COMPLETED · ${filtered.completed.length}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                                color: AppTheme.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...filtered.completed.map((task) => TaskTile(
                        key: ValueKey(task.id),
                        task: task,
                        onComplete: () => _onComplete(task.id!),
                        onTap: () {},
                        onDelete: () {
                          ref.read(tasksProvider.notifier).deleteTask(task.id!);
                        },
                      )),
                    ],

                    SizedBox(height: 100), // bottom padding
                  ],
                ),
        ),

        // Confetti overlay
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            numberOfParticles: 25,
            maxBlastForce: 20,
            minBlastForce: 8,
            emissionFrequency: 0.05,
            gravity: 0.3,
            colors: [AppTheme.accent, AppTheme.priorityLow, AppTheme.textPrimary, AppTheme.accentHover],
          ),
        ),
      ],
    );
  }
}

class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext, Widget?) builder;
  final Widget? child;
  const AnimatedBuilder({required Animation<double> animation, required this.builder, this.child})
      : super(listenable: animation);
  @override
  Widget build(BuildContext context) => builder(context, child);
}

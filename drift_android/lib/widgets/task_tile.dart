import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import 'animated_checkbox.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onComplete;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onComplete,
    required this.onTap,
    required this.onDelete,
  });

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(Duration(days: 1));
      final target = DateTime(date.year, date.month, date.day);

      if (target == today) return 'Today';
      if (target == tomorrow) return 'Tomorrow';
      final diff = target.difference(today).inDays;
      if (diff < 0) return '${diff.abs()}d overdue';
      if (diff < 7) {
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        return days[date.weekday - 1];
      }
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day}';
    } catch (_) {
      return '';
    }
  }

  bool get _isOverdue {
    if (task.dueDate == null || task.completed) return false;
    try {
      return DateTime.parse(task.dueDate!).isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  Color get _priorityColor {
    switch (task.priority) {
      case Priority.high: return AppTheme.priorityHigh;
      case Priority.medium: return AppTheme.priorityMedium;
      case Priority.low: return AppTheme.priorityLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Slidable(
        key: ValueKey(task.id),
        endActionPane: ActionPane(
          motion: DrawerMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) => onDelete(),
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
              icon: Icons.delete_outline,
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: task.completed ? null : onTap,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).dividerColor,
                width: 0.5,
              ),
            ),
            child: Opacity(
              opacity: task.completed ? 0.5 : 1.0,
              child: Row(
                children: [
                  AnimatedCheckbox(
                    checked: task.completed,
                    priority: task.priority,
                    onTap: onComplete,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            decoration: task.completed ? TextDecoration.lineThrough : null,
                            color: task.completed
                                ? AppTheme.textTertiary
                                : Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (task.dueDate != null || (task.subtasks.isNotEmpty))
                          SizedBox(height: 3),
                        if (task.dueDate != null || (task.subtasks.isNotEmpty))
                          Row(
                            children: [
                              if (task.dueDate != null) ...[
                                Text(
                                  _formatDate(task.dueDate),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: _isOverdue ? FontWeight.w600 : FontWeight.w400,
                                    color: _isOverdue ? AppTheme.priorityHigh : AppTheme.textTertiary,
                                  ),
                                ),
                                SizedBox(width: 8),
                              ],
                              if (task.notes != null && task.notes!.isNotEmpty)
                                Text('📝', style: TextStyle(fontSize: 10)),
                              if (task.subtasks.isNotEmpty) ...[
                                SizedBox(width: 4),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: AppTheme.bgTertiary,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${task.subtasks.where((s) => s.completed).length}/${task.subtasks.length}',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.textTertiary),
                                  ),
                                ),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),
                  if (!task.completed)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _priorityColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: _priorityColor.withOpacity(0.3), blurRadius: 4),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

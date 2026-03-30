import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../services/ai_service.dart';
import '../theme/app_theme.dart';

class TaskEditorSheet extends ConsumerStatefulWidget {
  final Task? editingTask;
  const TaskEditorSheet({this.editingTask});

  @override
  ConsumerState<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends ConsumerState<TaskEditorSheet> {
  late TextEditingController _titleController;
  late TextEditingController _notesController;
  late TextEditingController _smartController;
  Priority _priority = Priority.medium;
  int? _listId;
  DateTime? _dueDate;
  List<SubTask> _subtasks = [];
  bool _smartMode = false;
  bool _loading = false;
  bool _breakingDown = false;
  final _ai = AIService();

  @override
  void initState() {
    super.initState();
    final t = widget.editingTask;
    _titleController = TextEditingController(text: t?.title ?? '');
    _notesController = TextEditingController(text: t?.notes ?? '');
    _smartController = TextEditingController();
    _priority = t?.priority ?? Priority.medium;
    _listId = t?.listId;
    _subtasks = t?.subtasks.map((s) => SubTask(title: s.title, completed: s.completed)).toList() ?? [];
    if (t?.dueDate != null) {
      try { _dueDate = DateTime.parse(t!.dueDate!); } catch (_) {}
    }
    // Default to first list if creating new task
    if (t == null) {
      final lists = ref.read(listsProvider);
      if (lists.isNotEmpty) _listId = lists.first.id;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _smartController.dispose();
    super.dispose();
  }

  Future<void> _handleSmartAdd() async {
    if (_smartController.text.trim().isEmpty) return;
    setState(() => _loading = true);
    final parsed = await _ai.parseSmartAdd(_smartController.text);
    setState(() {
      _titleController.text = parsed['title'] ?? _smartController.text;
      _notesController.text = parsed['notes'] ?? '';
      if (parsed['dueDate'] != null) {
        try { _dueDate = DateTime.parse(parsed['dueDate']); } catch (_) {}
      }
      _priority = Priority.values.firstWhere(
        (p) => p.name == (parsed['priority'] ?? 'medium'),
        orElse: () => Priority.medium,
      );
      _smartMode = false;
      _loading = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Parsed with AI ✨'), duration: Duration(seconds: 2)),
      );
    }
  }

  Future<void> _handleBreakdown() async {
    if (_titleController.text.trim().isEmpty) return;
    setState(() => _breakingDown = true);
    final result = await _ai.breakdownTask(_titleController.text, _notesController.text);
    if (result != null && result.isNotEmpty) {
      setState(() {
        _subtasks = result.map((s) => SubTask(title: s)).toList();
        _breakingDown = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Broken into ${result.length} subtasks ✨')),
        );
      }
    } else {
      setState(() => _breakingDown = false);
    }
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty) return;

    final taskData = Task(
      id: widget.editingTask?.id,
      title: _titleController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      dueDate: _dueDate?.toIso8601String(),
      priority: _priority,
      listId: _listId,
      completed: widget.editingTask?.completed ?? false,
      completedAt: widget.editingTask?.completedAt,
      order: widget.editingTask?.order ?? 0,
      subtasks: _subtasks,
      createdAt: widget.editingTask?.createdAt,
    );

    if (widget.editingTask != null) {
      await ref.read(tasksProvider.notifier).updateTask(taskData);
    } else {
      await ref.read(tasksProvider.notifier).addTask(taskData);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.editingTask != null ? 'Task updated' : 'Task added ✨')),
      );
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(Duration(days: 365)),
      lastDate: DateTime.now().add(Duration(days: 365 * 3)),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _dueDate != null
          ? TimeOfDay.fromDateTime(_dueDate!)
          : TimeOfDay.now(),
    );
    setState(() {
      _dueDate = DateTime(date.year, date.month, date.day,
          time?.hour ?? 0, time?.minute ?? 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lists = ref.watch(listsProvider);
    final isEditing = widget.editingTask != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      decoration: BoxDecoration(
        color: Theme.of(context).bottomSheetTheme.backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.borderHover,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Edit Task' : 'New Task',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Row(
                      children: [
                        if (isEditing)
                          TextButton(
                            onPressed: () {
                              ref.read(tasksProvider.notifier).deleteTask(widget.editingTask!.id!);
                              Navigator.pop(context);
                            },
                            child: Text('Delete', style: TextStyle(color: AppTheme.danger, fontSize: 13)),
                          ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 8),

                // Smart Add toggle
                if (!isEditing)
                  Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: ActionChip(
                      avatar: Text('✨', style: TextStyle(fontSize: 12)),
                      label: Text('Smart Add', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      backgroundColor: _smartMode ? AppTheme.accent : null,
                      labelStyle: TextStyle(color: _smartMode ? AppTheme.bgPrimary : null),
                      onPressed: () => setState(() => _smartMode = !_smartMode),
                    ),
                  ),

                if (_smartMode) ...[
                  TextField(
                    controller: _smartController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Try: "Call dentist tomorrow at 3pm - high priority"',
                    ),
                  ),
                  SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _loading ? null : _handleSmartAdd,
                      child: Text(_loading ? 'Parsing...' : 'Parse with AI ✨'),
                    ),
                  ),
                ] else ...[
                  // Title
                  TextField(
                    controller: _titleController,
                    autofocus: !isEditing,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: "What's on your mind?",
                      border: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.accent)),
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                  SizedBox(height: 12),

                  // Notes
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: InputDecoration(hintText: 'Add notes... (optional)'),
                  ),
                  SizedBox(height: 16),

                  // Due Date
                  _SectionLabel('Due Date'),
                  SizedBox(height: 6),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.bgTertiary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        _dueDate != null
                            ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year} at ${_dueDate!.hour}:${_dueDate!.minute.toString().padLeft(2, '0')}'
                            : 'Tap to set date',
                        style: TextStyle(
                          color: _dueDate != null ? null : AppTheme.textTertiary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Priority
                  _SectionLabel('Priority'),
                  SizedBox(height: 6),
                  Row(
                    children: Priority.values.map((p) {
                      final active = _priority == p;
                      Color color;
                      switch (p) {
                        case Priority.high: color = AppTheme.priorityHigh; break;
                        case Priority.medium: color = AppTheme.priorityMedium; break;
                        case Priority.low: color = AppTheme.priorityLow; break;
                      }
                      return Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(p.name.toUpperCase()),
                          selected: active,
                          selectedColor: color.withOpacity(0.15),
                          labelStyle: TextStyle(
                            color: active ? color : AppTheme.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                          side: BorderSide(color: active ? color : AppTheme.border),
                          onSelected: (_) => setState(() => _priority = p),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 16),

                  // List
                  _SectionLabel('List'),
                  SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: lists.map((l) {
                      final active = _listId == l.id;
                      return ChoiceChip(
                        label: Text('${l.icon} ${l.name}'),
                        selected: active,
                        selectedColor: AppTheme.accentMuted,
                        labelStyle: TextStyle(
                          color: active ? AppTheme.accent : AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                        side: BorderSide(color: active ? AppTheme.accent : AppTheme.border),
                        onSelected: (_) => setState(() => _listId = l.id),
                      );
                    }).toList(),
                  ),

                  // Subtasks
                  if (_subtasks.isNotEmpty) ...[
                    SizedBox(height: 16),
                    _SectionLabel('Subtasks'),
                    SizedBox(height: 6),
                    ...List.generate(_subtasks.length, (i) {
                      final st = _subtasks[i];
                      return GestureDetector(
                        onTap: () => setState(() {
                          _subtasks[i] = st.copyWith(completed: !st.completed);
                        }),
                        child: Container(
                          margin: EdgeInsets.only(bottom: 4),
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppTheme.bgTertiary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 18, height: 18,
                                decoration: BoxDecoration(
                                  color: st.completed ? AppTheme.success : Colors.transparent,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: st.completed ? AppTheme.success : AppTheme.borderHover,
                                    width: 1.5,
                                  ),
                                ),
                                child: st.completed ? Icon(Icons.check, size: 12, color: AppTheme.bgPrimary) : null,
                              ),
                              SizedBox(width: 8),
                              Text(
                                st.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  decoration: st.completed ? TextDecoration.lineThrough : null,
                                  color: st.completed ? AppTheme.textTertiary : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],

                  // Breakdown button
                  if (_titleController.text.trim().isNotEmpty) ...[
                    SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: Text('🧩', style: TextStyle(fontSize: 14)),
                        label: Text(_breakingDown ? 'Breaking down...' : 'Help me break this down'),
                        onPressed: _breakingDown ? null : _handleBreakdown,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppTheme.border),
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ],

                SizedBox(height: 20),

                // Footer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Tap save to update' : '',
                      style: TextStyle(fontSize: 12, color: AppTheme.textTertiary),
                    ),
                    FilledButton(
                      onPressed: _titleController.text.trim().isEmpty && !_smartMode ? null : _save,
                      child: Text(isEditing ? 'Save' : 'Add Task'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
        color: AppTheme.textTertiary,
      ),
    );
  }
}

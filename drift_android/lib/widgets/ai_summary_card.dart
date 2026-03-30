import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_service.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class AISummaryCard extends ConsumerStatefulWidget {
  @override
  ConsumerState<AISummaryCard> createState() => _AISummaryCardState();
}

class _AISummaryCardState extends ConsumerState<AISummaryCard> {
  final _ai = AIService();
  Map<String, dynamic>? _summary;
  bool _loading = false;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    setState(() => _loading = true);
    final tasks = ref.read(tasksProvider);
    if (tasks.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    final summaries = tasks.map((t) => {
      'title': t.title,
      'completed': t.completed,
      'dueDate': t.dueDate,
      'priority': t.priority.name,
    }).toList();
    final result = await _ai.getDailySummary(summaries);
    if (mounted) setState(() { _summary = result; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed || (_summary == null && !_loading)) return SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).cardColor,
              AppTheme.accent.withOpacity(0.06),
            ],
          ),
          border: Border.all(color: AppTheme.accent.withOpacity(0.2)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '✨ AI SUMMARY',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accent,
                    letterSpacing: 1,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _dismissed = true),
                  child: Icon(Icons.close, size: 16, color: AppTheme.textTertiary),
                ),
              ],
            ),
            SizedBox(height: 8),
            if (_loading)
              Container(
                height: 12,
                width: 200,
                decoration: BoxDecoration(
                  color: AppTheme.bgTertiary,
                  borderRadius: BorderRadius.circular(4),
                ),
              )
            else if (_summary != null) ...[
              Text(
                _summary!['message'] ?? '',
                style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodyLarge?.color, height: 1.4),
              ),
              if (_summary!['suggestion'] != null) ...[
                SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    children: [
                      TextSpan(text: 'Focus on: ', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w600)),
                      TextSpan(text: _summary!['suggestion']),
                    ],
                  ),
                ),
              ],
            ],
            SizedBox(height: 6),
            GestureDetector(
              onTap: _loadSummary,
              child: Text(
                '↻ Refresh',
                style: TextStyle(fontSize: 12, color: AppTheme.textTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

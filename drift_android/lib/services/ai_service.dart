import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  static const _apiKey = 'AIzaSyAHsvaDXMHvQr4_4pbPYI3LUQLqnHQnzd8';
  late final GenerativeModel _model;

  AIService() {
    _model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);
  }

  Future<Map<String, dynamic>> parseSmartAdd(String input) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final tomorrow = DateTime.now().add(Duration(days: 1)).toIso8601String().split('T')[0];

    final prompt = '''You are a task parser. Parse the following natural language input into a structured task.
Return ONLY a JSON object with these fields:
- title (string): the task title
- notes (string or null): any additional notes
- dueDate (string or null): ISO 8601 date string if a date/time is mentioned, relative to today $today
- priority (string): "low", "medium", or "high"

Current date/time: ${DateTime.now().toIso8601String()}

Examples:
Input: "Call dentist tomorrow at 3pm - high priority"
Output: {"title": "Call dentist", "notes": null, "dueDate": "${tomorrow}T15:00:00", "priority": "high"}

Input: "Buy groceries"
Output: {"title": "Buy groceries", "notes": null, "dueDate": null, "priority": "medium"}

Now parse this input:
"$input"

Return ONLY the JSON object, no other text.''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text?.trim() ?? '';
      final match = RegExp(r'\{[\s\S]*\}').firstMatch(text);
      if (match != null) {
        return jsonDecode(match.group(0)!) as Map<String, dynamic>;
      }
    } catch (e) {
      // fallback
    }
    return {'title': input, 'notes': null, 'dueDate': null, 'priority': 'medium'};
  }

  Future<List<String>?> breakdownTask(String title, String? notes) async {
    final prompt = '''You are a task breakdown assistant. Break the following task into 3-6 smaller, actionable subtasks.

Task: "$title"
${notes != null ? 'Notes: "$notes"' : ''}

Return ONLY a JSON array of strings, where each string is a subtask title.
Example: ["Research options", "Compare prices", "Make decision", "Place order"]

Return ONLY the JSON array, no other text.''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text?.trim() ?? '';
      final match = RegExp(r'\[[\s\S]*\]').firstMatch(text);
      if (match != null) {
        final list = jsonDecode(match.group(0)!) as List;
        return list.map((e) => e.toString()).toList();
      }
    } catch (e) {
      // fallback
    }
    return null;
  }

  Future<Map<String, dynamic>> getDailySummary(List<Map<String, dynamic>> taskSummaries) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final active = taskSummaries.where((t) => t['completed'] != true).toList();
    final dueToday = active.where((t) => t['dueDate'] != null && (t['dueDate'] as String).startsWith(today)).toList();
    final overdue = active.where((t) => t['dueDate'] != null && (t['dueDate'] as String).compareTo(today) < 0).toList();

    if (active.isEmpty) {
      return {'message': 'All caught up! 🌿 Nothing on your plate today.', 'suggestion': null};
    }

    final highPriority = active.where((t) => t['priority'] == 'high').map((t) => t['title']).join(', ');

    final prompt = '''You are a friendly, brief task assistant. Generate a daily summary.

Active tasks: ${active.length}
Due today: ${dueToday.length} (${dueToday.map((t) => t['title']).join(', ')})
Overdue: ${overdue.length} (${overdue.map((t) => t['title']).join(', ')})
High priority: ${highPriority.isEmpty ? 'none' : highPriority}

Return a JSON object with:
- message (string): A brief, warm, 1-2 sentence summary
- suggestion (string or null): The single most important task to focus on

Be friendly and encouraging. Use an emoji. Keep it very short.
Return ONLY the JSON object.''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text?.trim() ?? '';
      final match = RegExp(r'\{[\s\S]*\}').firstMatch(text);
      if (match != null) {
        return jsonDecode(match.group(0)!) as Map<String, dynamic>;
      }
    } catch (e) {
      // fallback
    }
    return {
      'message': 'You have ${active.length} tasks. ${dueToday.length} due today.',
      'suggestion': dueToday.isNotEmpty ? dueToday.first['title'] : (active.isNotEmpty ? active.first['title'] : null),
    };
  }
}

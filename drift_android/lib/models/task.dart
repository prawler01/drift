enum Priority { low, medium, high }

class Task {
  final int? id;
  final String title;
  final String? notes;
  final String? dueDate;
  final Priority priority;
  final int? listId;
  final bool completed;
  final String? completedAt;
  final int order;
  final List<SubTask> subtasks;
  final String createdAt;
  final String updatedAt;

  Task({
    this.id,
    required this.title,
    this.notes,
    this.dueDate,
    this.priority = Priority.medium,
    this.listId,
    this.completed = false,
    this.completedAt,
    this.order = 0,
    this.subtasks = const [],
    String? createdAt,
    String? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now().toIso8601String(),
        updatedAt = updatedAt ?? DateTime.now().toIso8601String();

  Task copyWith({
    int? id,
    String? title,
    String? notes,
    String? dueDate,
    Priority? priority,
    int? listId,
    bool? completed,
    String? completedAt,
    int? order,
    List<SubTask>? subtasks,
    String? createdAt,
    String? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      listId: listId ?? this.listId,
      completed: completed ?? this.completed,
      completedAt: completedAt ?? this.completedAt,
      order: order ?? this.order,
      subtasks: subtasks ?? this.subtasks,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'dueDate': dueDate,
      'priority': priority.name,
      'listId': listId,
      'completed': completed ? 1 : 0,
      'completedAt': completedAt,
      'taskOrder': order,
      'subtasks': SubTask.encodeList(subtasks),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      notes: map['notes'] as String?,
      dueDate: map['dueDate'] as String?,
      priority: Priority.values.firstWhere(
        (p) => p.name == (map['priority'] ?? 'medium'),
        orElse: () => Priority.medium,
      ),
      listId: map['listId'] as int?,
      completed: (map['completed'] is bool)
          ? map['completed']
          : (map['completed'] == 1),
      completedAt: map['completedAt'] as String?,
      order: map['taskOrder'] ?? map['order'] ?? 0,
      subtasks: SubTask.decodeList(map['subtasks']),
      createdAt: map['createdAt'] ?? DateTime.now().toIso8601String(),
      updatedAt: map['updatedAt'] ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'dueDate': dueDate,
      'priority': priority.name,
      'listId': listId,
      'completed': completed,
      'completedAt': completedAt,
      'order': order,
      'subtasks': subtasks.map((s) => s.toMap()).toList(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory Task.fromFirestore(Map<String, dynamic> map, {int? docId}) {
    return Task(
      id: docId ?? map['id'] as int?,
      title: map['title'] as String? ?? '',
      notes: map['notes'] as String?,
      dueDate: map['dueDate'] as String?,
      priority: Priority.values.firstWhere(
        (p) => p.name == (map['priority'] ?? 'medium'),
        orElse: () => Priority.medium,
      ),
      listId: map['listId'] as int?,
      completed: map['completed'] == true,
      completedAt: map['completedAt'] as String?,
      order: map['order'] ?? 0,
      subtasks: (map['subtasks'] as List<dynamic>?)
              ?.map((s) => SubTask.fromMap(Map<String, dynamic>.from(s)))
              .toList() ??
          [],
      createdAt: map['createdAt'] ?? DateTime.now().toIso8601String(),
      updatedAt: map['updatedAt'] ?? DateTime.now().toIso8601String(),
    );
  }
}

class SubTask {
  final String title;
  final bool completed;

  SubTask({required this.title, this.completed = false});

  SubTask copyWith({String? title, bool? completed}) {
    return SubTask(
      title: title ?? this.title,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toMap() => {'title': title, 'completed': completed};

  factory SubTask.fromMap(Map<String, dynamic> map) {
    return SubTask(
      title: map['title'] as String? ?? '',
      completed: map['completed'] == true,
    );
  }

  static String encodeList(List<SubTask> list) {
    if (list.isEmpty) return '[]';
    final items = list.map((s) => '{"title":"${s.title}","completed":${s.completed}}').join(',');
    return '[$items]';
  }

  static List<SubTask> decodeList(dynamic raw) {
    if (raw == null || raw == '[]' || raw == '') return [];
    if (raw is List) {
      return raw.map((s) => SubTask.fromMap(Map<String, dynamic>.from(s))).toList();
    }
    // Try parse JSON string
    try {
      final str = raw as String;
      // Simple manual parse for our format
      final RegExp re = RegExp(r'\{"title":"(.*?)","completed":(true|false)\}');
      return re.allMatches(str).map((m) {
        return SubTask(title: m.group(1)!, completed: m.group(2) == 'true');
      }).toList();
    } catch (_) {
      return [];
    }
  }
}

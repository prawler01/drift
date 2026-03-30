import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';
import '../models/task_list.dart';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'drift.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            notes TEXT,
            dueDate TEXT,
            priority TEXT DEFAULT 'medium',
            listId INTEGER,
            completed INTEGER DEFAULT 0,
            completedAt TEXT,
            taskOrder INTEGER DEFAULT 0,
            subtasks TEXT DEFAULT '[]',
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE lists (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            color TEXT DEFAULT '#E5A64E',
            icon TEXT DEFAULT '📋',
            listOrder INTEGER DEFAULT 0
          )
        ''');
        // Seed default lists
        await db.insert('lists', {'name': 'Personal', 'color': '#E5A64E', 'icon': '📌', 'listOrder': 0});
        await db.insert('lists', {'name': 'Work', 'color': '#7EB89B', 'icon': '💼', 'listOrder': 1});
      },
    );
  }

  // --- Tasks ---
  Future<List<Task>> getTasks() async {
    final db = await database;
    final maps = await db.query('tasks', orderBy: 'taskOrder ASC');
    return maps.map((m) => Task.fromMap(m)).toList();
  }

  Future<Task> insertTask(Task task) async {
    final db = await database;
    final maxOrder = await db.rawQuery('SELECT MAX(taskOrder) as maxOrder FROM tasks');
    final order = ((maxOrder.first['maxOrder'] as int?) ?? -1) + 1;
    final map = task.toMap();
    map['taskOrder'] = order;
    map.remove('id');
    final id = await db.insert('tasks', map);
    return task.copyWith(id: id, order: order);
  }

  Future<void> updateTask(Task task) async {
    final db = await database;
    await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> reorderTasks(List<Task> tasks) async {
    final db = await database;
    final batch = db.batch();
    for (int i = 0; i < tasks.length; i++) {
      batch.update('tasks', {'taskOrder': i}, where: 'id = ?', whereArgs: [tasks[i].id]);
    }
    await batch.commit(noResult: true);
  }

  // --- Lists ---
  Future<List<TaskList>> getLists() async {
    final db = await database;
    final maps = await db.query('lists', orderBy: 'listOrder ASC');
    return maps.map((m) => TaskList.fromMap(m)).toList();
  }

  Future<TaskList> insertList(TaskList list) async {
    final db = await database;
    final map = list.toMap();
    map.remove('id');
    final id = await db.insert('lists', map);
    return list.copyWith(id: id);
  }

  Future<void> deleteList(int id) async {
    final db = await database;
    await db.delete('lists', where: 'id = ?', whereArgs: [id]);
    await db.delete('tasks', where: 'listId = ?', whereArgs: [id]);
  }

  // --- Streak ---
  Future<int> calculateStreak() async {
    final db = await database;
    final completed = await db.query('tasks', where: 'completed = 1 AND completedAt IS NOT NULL');
    if (completed.isEmpty) return 0;

    final completionDays = <String>{};
    for (final row in completed) {
      final ct = row['completedAt'] as String?;
      if (ct != null) {
        try {
          final d = DateTime.parse(ct);
          completionDays.add('${d.year}-${d.month}-${d.day}');
        } catch (_) {}
      }
    }

    int streak = 0;
    final today = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final day = today.subtract(Duration(days: i));
      final key = '${day.year}-${day.month}-${day.day}';
      if (completionDays.contains(key)) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }
    return streak;
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../models/task_list.dart';
import '../services/database_service.dart';
import '../services/firebase_sync_service.dart';

final databaseServiceProvider = Provider((ref) => DatabaseService());

final syncServiceProvider = Provider((ref) {
  final db = ref.read(databaseServiceProvider);
  return FirebaseSyncService(db);
});

// --- Tasks ---
final tasksProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  return TaskNotifier(ref.read(databaseServiceProvider), ref.read(syncServiceProvider));
});

class TaskNotifier extends StateNotifier<List<Task>> {
  final DatabaseService _db;
  final FirebaseSyncService _sync;

  TaskNotifier(this._db, this._sync) : super([]) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    state = await _db.getTasks();
  }

  Future<Task> addTask(Task task) async {
    final newTask = await _db.insertTask(task);
    state = [...state, newTask];
    _sync.syncTask(newTask);
    return newTask;
  }

  Future<void> updateTask(Task task) async {
    final updated = task.copyWith(updatedAt: DateTime.now().toIso8601String());
    await _db.updateTask(updated);
    state = state.map((t) => t.id == task.id ? updated : t).toList();
    _sync.syncTask(updated);
  }

  Future<void> deleteTask(int id) async {
    await _db.deleteTask(id);
    state = state.where((t) => t.id != id).toList();
    _sync.deleteTaskFromCloud(id);
  }

  Future<bool> completeTask(int id) async {
    final task = state.firstWhere((t) => t.id == id);
    final completed = !task.completed;
    final updated = task.copyWith(
      completed: completed,
      completedAt: completed ? DateTime.now().toIso8601String() : null,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await _db.updateTask(updated);
    state = state.map((t) => t.id == id ? updated : t).toList();
    _sync.syncTask(updated);
    return completed;
  }

  Future<void> reorderTasks(int oldIndex, int newIndex) async {
    final activeTasks = state.where((t) => !t.completed).toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    if (newIndex > oldIndex) newIndex--;
    final item = activeTasks.removeAt(oldIndex);
    activeTasks.insert(newIndex, item);

    final reordered = <Task>[];
    for (int i = 0; i < activeTasks.length; i++) {
      reordered.add(activeTasks[i].copyWith(order: i));
    }
    await _db.reorderTasks(reordered);

    // Update state - replace active tasks with reordered, keep completed
    final completed = state.where((t) => t.completed).toList();
    state = [...reordered, ...completed];
  }
}

// --- Lists ---
final listsProvider = StateNotifierProvider<ListNotifier, List<TaskList>>((ref) {
  return ListNotifier(ref.read(databaseServiceProvider));
});

class ListNotifier extends StateNotifier<List<TaskList>> {
  final DatabaseService _db;

  ListNotifier(this._db) : super([]) {
    loadLists();
  }

  Future<void> loadLists() async {
    state = await _db.getLists();
  }

  Future<void> addList(TaskList list) async {
    final newList = await _db.insertList(list);
    state = [...state, newList];
  }

  Future<void> deleteList(int id) async {
    await _db.deleteList(id);
    state = state.where((l) => l.id != id).toList();
  }
}

// --- Active list filter ---
final activeListIdProvider = StateProvider<int?>((ref) => null);

// --- Filtered tasks ---
final filteredTasksProvider = Provider<({List<Task> active, List<Task> completed})>((ref) {
  final tasks = ref.watch(tasksProvider);
  final activeListId = ref.watch(activeListIdProvider);

  var filtered = tasks;
  if (activeListId != null) {
    filtered = filtered.where((t) => t.listId == activeListId).toList();
  }

  final active = filtered.where((t) => !t.completed).toList()
    ..sort((a, b) => a.order.compareTo(b.order));
  final completed = filtered.where((t) => t.completed).toList()
    ..sort((a, b) {
      final aTime = a.completedAt ?? '';
      final bTime = b.completedAt ?? '';
      return bTime.compareTo(aTime);
    });

  return (active: active, completed: completed);
});

// --- Streak ---
final streakProvider = FutureProvider<int>((ref) async {
  ref.watch(tasksProvider); // re-calculate when tasks change
  final db = ref.read(databaseServiceProvider);
  return db.calculateStreak();
});

// --- Completion counter (session) ---
final completionCountProvider = StateProvider<int>((ref) => 0);

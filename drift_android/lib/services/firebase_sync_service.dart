import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';
import '../models/task_list.dart';
import 'database_service.dart';

class FirebaseSyncService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseService _db;
  StreamSubscription? _tasksSubscription;
  StreamSubscription? _listsSubscription;
  bool _syncing = false;
  String? _userId;

  FirebaseSyncService(this._db);

  void startSync(String userId) {
    _userId = userId;
    _syncing = true;
    _listenToTasks(userId);
    _listenToLists(userId);
  }

  void stopSync() {
    _syncing = false;
    _tasksSubscription?.cancel();
    _listsSubscription?.cancel();
  }

  void _listenToTasks(String userId) {
    final ref = _firestore.collection('users').doc(userId).collection('tasks');
    _tasksSubscription = ref.snapshots().listen((snapshot) async {
      if (!_syncing) return;
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added ||
            change.type == DocumentChangeType.modified) {
          final data = change.doc.data();
          if (data == null) continue;
          final remote = Task.fromFirestore(data);
          // We use the remote data — last-write-wins via updatedAt
          final localTasks = await _db.getTasks();
          final local = localTasks.where((t) => t.id == remote.id).firstOrNull;
          if (local == null) {
            await _db.insertTask(remote);
          } else if (DateTime.parse(remote.updatedAt).isAfter(DateTime.parse(local.updatedAt))) {
            await _db.updateTask(remote);
          }
        }
      }
    });
  }

  void _listenToLists(String userId) {
    final ref = _firestore.collection('users').doc(userId).collection('lists');
    _listsSubscription = ref.snapshots().listen((snapshot) async {
      if (!_syncing) return;
      for (final change in snapshot.docChanges) {
        final data = change.doc.data();
        if (data == null) continue;
        final remote = TaskList.fromFirestore(data);
        // Simple put
        try {
          await _db.insertList(remote);
        } catch (_) {}
      }
    });
  }

  Future<void> pushLocalToCloud(String userId) async {
    final tasks = await _db.getTasks();
    final lists = await _db.getLists();
    final batch = _firestore.batch();

    for (final task in tasks) {
      final ref = _firestore
          .collection('users')
          .doc(userId)
          .collection('tasks')
          .doc('${task.id}');
      batch.set(ref, task.toFirestore());
    }

    for (final list in lists) {
      final ref = _firestore
          .collection('users')
          .doc(userId)
          .collection('lists')
          .doc('${list.id}');
      batch.set(ref, list.toFirestore());
    }

    await batch.commit();
  }

  Future<void> syncTask(Task task) async {
    if (_userId == null || !_syncing) return;
    final ref = _firestore
        .collection('users')
        .doc(_userId!)
        .collection('tasks')
        .doc('${task.id}');
    await ref.set(task.toFirestore());
  }

  Future<void> deleteTaskFromCloud(int taskId) async {
    if (_userId == null || !_syncing) return;
    final ref = _firestore
        .collection('users')
        .doc(_userId!)
        .collection('tasks')
        .doc('$taskId');
    await ref.delete();
  }
}

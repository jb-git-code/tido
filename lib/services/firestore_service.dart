import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<TaskModel>> getTasksStream(String userId) {
    if (userId.isEmpty) return Stream.value([]);
    
    return _db
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final tasks = snapshot.docs
              .map((doc) => TaskModel.fromMap(doc.data(), doc.id))
              .toList();
          // Sort locally to avoid needing a Firestore composite index
          tasks.sort((a, b) => a.date.compareTo(b.date));
          return tasks;
        });
  }

  Future<void> addTask(TaskModel task) async {
    await _db.collection('tasks').add(task.toMap());
  }

  Future<void> updateTask(TaskModel task) async {
    await _db.collection('tasks').doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String taskId) async {
    await _db.collection('tasks').doc(taskId).delete();
  }

  Future<void> toggleComplete(String taskId, bool isCompleted) async {
    await _db.collection('tasks').doc(taskId).update({
      'status': isCompleted ? 'pending' : 'completed',
    });
  }
}

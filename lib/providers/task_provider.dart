import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/task_model.dart';

final taskListProvider = StateNotifierProvider<TaskListNotifier, List<TaskModel>>((ref) {
  return TaskListNotifier();
});

class TaskListNotifier extends StateNotifier<List<TaskModel>> {
  TaskListNotifier() : super([]);

  static const _uuid = Uuid();

  void addTask({
    required String title,
    required String description,
    required DateTime date,
  }) {
    final now = DateTime.now();
    state = [
      ...state,
      TaskModel(
        id: _uuid.v4(),
        title: title,
        description: description,
        date: date,
        status: 'pending',
        createdAt: now,
      ),
    ];
  }

  void updateTask(TaskModel task) {
    state = [
      for (final t in state)
        if (t.id == task.id) task else t,
    ];
  }

  void deleteTask(String id) {
    state = state.where((t) => t.id != id).toList();
  }

  void toggleComplete(String id) {
    state = [
      for (final t in state)
        if (t.id == id)
          t.copyWith(status: t.isCompleted ? 'pending' : 'completed')
        else
          t,
    ];
  }
}

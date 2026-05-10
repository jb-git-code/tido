import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/task_model.dart';
import '../services/firestore_service.dart';
import 'auth_provider.dart';

final taskServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final taskListStreamProvider = StreamProvider<List<TaskModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null || user.email == null) {
    return Stream.value([]);
  }
  return ref.watch(taskServiceProvider).getTasksStream(user.email!);
});

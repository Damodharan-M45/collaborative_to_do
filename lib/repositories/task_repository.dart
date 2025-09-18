import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collaborative_to_do/models/task_model.dart';
import '../services/firebase_service.dart';
import 'package:rxdart/rxdart.dart';

class TaskRepository {
  final CollectionReference _col = FirebaseService.tasksCollection();

  Future<Task> createTask(Task task) async {
    final docRef = await _col.add(task.toMap());
    return task.copyWith(id: docRef.id);
  }

  Future<void> updateTask(String id, Map<String, dynamic> data) {
    return _col.doc(id).update(data);
  }

  Stream<List<Task>> streamTasks({
    required String userId,
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) {
    Query ownerQuery = _col
        .where('ownerId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .limit(limit);

    Query sharedQuery = _col
        .where('sharedWith', arrayContains: userId)
        .orderBy('updatedAt', descending: true)
        .limit(limit);

    return Rx.combineLatest2<QuerySnapshot, QuerySnapshot, List<Task>>(
      ownerQuery.snapshots(),
      sharedQuery.snapshots(),
      (ownerSnap, sharedSnap) {
        final tasks = [
          ...ownerSnap.docs.map((d) => Task.fromDoc(d)),
          ...sharedSnap.docs.map((d) => Task.fromDoc(d)),
        ];

        // remove duplicates (if any task is both owner and shared)
        final unique = <String, Task>{};
        for (var t in tasks) {
          unique[t.id] = t;
        }
        return unique.values.toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)); // sort desc
      },
    );
  }
}

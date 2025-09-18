import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../repositories/task_repository.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskRepository _repo = TaskRepository();

  List<Task> tasks = [];
  bool isLoading = false;
  String? errorMessage;

  StreamSubscription? _sub;

  void listenToTasks({required String userId}) {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    _sub?.cancel();
    _sub = _repo
        .streamTasks(userId: userId)
        .listen(
          (event) {
            tasks = event;
            isLoading = false;
            errorMessage = null;
            notifyListeners();
          },
          onError: (error) {
            tasks = [];
            isLoading = false;
            errorMessage = error.toString();
            notifyListeners();
          },
        );
  }

  Future<Task> createTask({
    required String title,
    required String description,
    required String ownerId,
  }) async {
    final task = Task(
      id: '',
      title: title,
      description: description,
      ownerId: ownerId,
      sharedWith: [],
      completed: false,
      createdAt: Timestamp.now(),
      updatedAt: Timestamp.now(),
    );

    final createdTask = await _repo.createTask(task);
    return createdTask;
  }

  Future<void> updateTask(Task task) async {
    await _repo.updateTask(task.id, {
      ...task.toMap(),
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleComplete(Task task) async {
    await updateTask(task.copyWith(completed: !task.completed));
  }

  Future<void> shareWithUser(Task task, String otherUserId) async {
    await _repo.updateTask(task.id, {
      "sharedWith": FieldValue.arrayUnion([otherUserId]),
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

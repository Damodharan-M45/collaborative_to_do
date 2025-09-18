import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final String ownerId;
  final List<String> sharedWith;
  final bool completed;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.ownerId,
    required this.sharedWith,
    required this.completed,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Task.fromDoc(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Task(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      ownerId: data['ownerId'] ?? '',
      sharedWith: List<String>.from(data['sharedWith'] ?? []),
      completed: data['completed'] ?? false,
      createdAt: data['createdAt'] ?? Timestamp.now(),
      updatedAt: data['updatedAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'ownerId': ownerId,
    'sharedWith': sharedWith,
    'completed': completed,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? ownerId,
    List<String>? sharedWith,
    bool? completed,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      ownerId: ownerId ?? this.ownerId,
      sharedWith: sharedWith ?? this.sharedWith,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? Timestamp.now(),
    );
  }
}

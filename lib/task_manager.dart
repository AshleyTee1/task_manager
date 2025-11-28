library task_manager;

import 'dart:convert';
import 'dart:io';

export 'task.dart';
import 'task.dart';

int calculate() {
  return 6 * 7;
}

class TaskManager {
  final String storagePath;
  final List<Task> _tasks = [];

  TaskManager({this.storagePath = 'tasks.json'});

  Future<void> load() async {
    final file = File(storagePath);
    if (await file.exists()) {
      try {
        final content = await file.readAsString();
        final data = jsonDecode(content) as List<dynamic>;
        _tasks.clear();
        for (final item in data) {
          if (item is Map<String, dynamic>) {
            _tasks.add(Task.fromJson(item));
          } else if (item is Map) {
            _tasks.add(Task.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      } catch (e) {
        // ignore parse errors and start with empty list
      }
    }
  }

  Future<void> save() async {
    final file = File(storagePath);
    final data = _tasks.map((t) => t.toJson()).toList();
    await file.writeAsString(jsonEncode(data));
  }

  List<Task> getAll() => List.unmodifiable(_tasks);

  Task? getById(String id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<Task> create(
    String title, {
    String description = '',
    DateTime? dueDate,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final task = Task(
      id: id,
      title: title,
      description: description,
      dueDate: dueDate,
      isCompleted: false,
    );
    _tasks.add(task);
    await save();
    return task;
  }

  Future<bool> update(
    String id, {
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) async {
    final task = getById(id);
    if (task == null) return false;
    if (title != null && title.isNotEmpty) task.title = title;
    if (description != null) task.description = description;
    if (dueDate != null) task.dueDate = dueDate;
    if (isCompleted != null) task.isCompleted = isCompleted;
    await save();
    return true;
  }

  Future<bool> delete(String id) async {
    final before = _tasks.length;
    _tasks.removeWhere((t) => t.id == id);
    final removed = _tasks.length < before;
    if (removed) await save();
    return removed;
  }

  Future<bool> toggleComplete(String id) async {
    final task = getById(id);
    if (task == null) return false;
    task.isCompleted = !task.isCompleted;
    await save();
    return true;
  }
}

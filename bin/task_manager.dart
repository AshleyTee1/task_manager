import 'dart:io';

import 'package:task_manager/task_manager.dart';

Future<void> main(List<String> arguments) async {
  final manager = TaskManager();
  await manager.load();

  print('Welcome to Task Manager CLI!');
  print('Type number for action and Enter.');

  while (true) {
    print('\n=== Task Manager ===');
    print('1) Create task');
    print('2) List tasks');
    print('3) Update task');
    print('4) Delete task');
    print('5) Toggle complete');
    print('6) Exit');
    stdout.write('Choose an option: ');
    final input = stdin.readLineSync();
    if (input == null) break;
    final choice = input.trim();

    if (choice == '1') {
      stdout.write('Title: ');
      final title = stdin.readLineSync() ?? '';
      stdout.write('Description (optional): ');
      final desc = stdin.readLineSync() ?? '';
      stdout.write('Due date (YYYY-MM-DD) or empty: ');
      final dueInput = stdin.readLineSync();
      DateTime? due;
      if (dueInput != null && dueInput.trim().isNotEmpty) {
        try {
          due = DateTime.parse(dueInput.trim());
        } catch (_) {
          print('Invalid date, ignoring due date.');
        }
      }
      final task = await manager.create(title, description: desc, dueDate: due);
      print('Created task with id: ${task.id}');
    } else if (choice == '2') {
      final tasks = manager.getAll();
      if (tasks.isEmpty) {
        print('No tasks.');
      } else {
        for (final t in tasks) {
          final due = t.dueDate != null
              ? t.dueDate!.toLocal().toString().split(' ')[0]
              : 'No due';
          final status = t.isCompleted ? '✓' : ' ';
          print('[${status}] ${t.id} | ${t.title} - ${t.description} ($due)');
        }
      }
    } else if (choice == '3') {
      stdout.write('Task id to update: ');
      final id = stdin.readLineSync() ?? '';
      final t = manager.getById(id);
      if (t == null) {
        print('Task not found');
        continue;
      }
      stdout.write('New title (leave empty to keep "${t.title}"): ');
      final newTitle = stdin.readLineSync();
      stdout.write('New description (leave empty to keep): ');
      final newDesc = stdin.readLineSync();
      stdout.write('New due date (YYYY-MM-DD) or empty to keep/remove: ');
      final dueIn = stdin.readLineSync();
      DateTime? newDue;
      if (dueIn != null && dueIn.trim().isNotEmpty) {
        try {
          newDue = DateTime.parse(dueIn.trim());
        } catch (_) {
          print('Invalid date, ignoring due date change.');
        }
      }
      final updated = await manager.update(
        id,
        title: (newTitle != null && newTitle.isNotEmpty) ? newTitle : null,
        description: (newDesc != null && newDesc.isNotEmpty) ? newDesc : null,
        dueDate: newDue,
      );
      print(updated ? 'Updated.' : 'Update failed.');
    } else if (choice == '4') {
      stdout.write('Task id to delete: ');
      final id = stdin.readLineSync() ?? '';
      stdout.write('Are you sure? (y/N): ');
      final confirm = stdin.readLineSync() ?? '';
      if (confirm.toLowerCase() == 'y') {
        final removed = await manager.delete(id);
        print(removed ? 'Deleted.' : 'Not found.');
      } else {
        print('Cancelled.');
      }
    } else if (choice == '5') {
      stdout.write('Task id to toggle complete: ');
      final id = stdin.readLineSync() ?? '';
      final ok = await manager.toggleComplete(id);
      print(ok ? 'Toggled.' : 'Not found.');
    } else if (choice == '6') {
      await manager.save();
      print('Goodbye.');
      break;
    } else {
      print('Unknown option.');
    }
  }
}

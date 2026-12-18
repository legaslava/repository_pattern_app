import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:repository_pattern_app/models/task.dart';
import 'package:repository_pattern_app/repositories/hive_task_repository.dart';
import 'package:repository_pattern_app/repositories/task_adapter.dart';

import 'repository_contract.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('hive_repo_test_');
    Hive.init(tempDir.path);
    Hive.registerAdapter(TaskAdapter());
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  runRepositoryContract('Hive', () async {
    final box = Hive.isBoxOpen('tasks_test')
        ? Hive.box<Task>('tasks_test')
        : await Hive.openBox<Task>('tasks_test');
    return HiveTaskRepository(box);
  });
}

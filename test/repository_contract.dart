import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern_app/models/task.dart';
import 'package:repository_pattern_app/repositories/repository.dart';

/// Спільний набір тестів-контракту: запускається для КОЖНОЇ реалізації
/// Repository<Task>, що доводить їх взаємозамінність.
void runRepositoryContract(
  String name,
  Future<Repository<Task>> Function() create,
) {
  group('Repository contract: $name', () {
    late Repository<Task> repo;

    setUp(() async {
      repo = await create();
      await repo.deleteAll();
    });

    test('Insert and retrieve task', () async {
      final inserted = await repo.insert(const Task(title: 'Test Task'));
      expect(inserted.id, isNotNull);
      expect(inserted.title, 'Test Task');

      final retrieved = await repo.getById(inserted.id!);
      expect(retrieved, isNotNull);
      expect(retrieved!.title, 'Test Task');
      expect(retrieved.isCompleted, false);
    });

    test('Insert assigns distinct ids', () async {
      final a = await repo.insert(const Task(title: 'A'));
      final b = await repo.insert(const Task(title: 'B'));
      expect(a.id, isNot(b.id));
    });

    test('getAll returns all inserted tasks', () async {
      await repo.insert(const Task(title: 'A'));
      await repo.insert(const Task(title: 'B'));
      final all = await repo.getAll();
      expect(all.map((t) => t.title), containsAll(['A', 'B']));
      expect(all.length, 2);
    });

    test('Update task', () async {
      final task = await repo.insert(const Task(title: 'Original'));
      await repo.update(task.copyWith(title: 'Updated', isCompleted: true));

      final retrieved = await repo.getById(task.id!);
      expect(retrieved!.title, 'Updated');
      expect(retrieved.isCompleted, true);
    });

    test('Update of unknown task does not create it', () async {
      await repo.update(const Task(id: 9999, title: 'Ghost'));
      expect(await repo.getById(9999), isNull);
      expect(await repo.count(), 0);
    });

    test('Delete task', () async {
      final task = await repo.insert(const Task(title: 'To Delete'));
      await repo.delete(task.id!);
      expect(await repo.getById(task.id!), isNull);
    });

    test('getById returns null for missing id', () async {
      expect(await repo.getById(12345), isNull);
    });

    test('count and deleteAll', () async {
      await repo.insert(const Task(title: 'A'));
      await repo.insert(const Task(title: 'B'));
      await repo.insert(const Task(title: 'C'));
      expect(await repo.count(), 3);

      await repo.deleteAll();
      expect(await repo.count(), 0);
      expect(await repo.getAll(), isEmpty);
    });

    test('findWhere filters by predicate', () async {
      await repo.insert(const Task(title: 'Done', isCompleted: true));
      await repo.insert(const Task(title: 'Todo'));
      final done = await repo.findWhere((t) => t.isCompleted);
      expect(done.length, 1);
      expect(done.first.title, 'Done');
    });
  });
}

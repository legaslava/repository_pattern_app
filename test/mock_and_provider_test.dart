import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repository_pattern_app/models/task.dart';
import 'package:repository_pattern_app/providers/task_repository_provider.dart';
import 'package:repository_pattern_app/repositories/in_memory_task_repository.dart';
import 'package:repository_pattern_app/repositories/repository.dart';
import 'package:repository_pattern_app/services/task_service.dart';

class MockTaskRepository extends Mock implements Repository<Task> {}

void main() {
  setUpAll(() {
    registerFallbackValue(const Task(title: 'fallback'));
  });

  group('TaskService with mocked repository', () {
    late MockTaskRepository repo;
    late TaskService service;

    setUp(() {
      repo = MockTaskRepository();
      service = TaskService(repo);
    });

    test('addTask trims title and inserts via repository', () async {
      when(() => repo.insert(any()))
          .thenAnswer((inv) async => (inv.positionalArguments.first as Task).copyWith(id: 1));

      final result = await service.addTask('  Buy milk  ');

      expect(result.id, 1);
      expect(result.title, 'Buy milk');
      verify(() => repo.insert(const Task(title: 'Buy milk'))).called(1);
    });

    test('addTask rejects empty title without touching repository', () async {
      expect(() => service.addTask('   '), throwsArgumentError);
      verifyNever(() => repo.insert(any()));
    });

    test('toggleCompleted flips flag and calls update', () async {
      when(() => repo.getById(5))
          .thenAnswer((_) async => const Task(id: 5, title: 'T'));
      when(() => repo.update(any())).thenAnswer((_) async {});

      final updated = await service.toggleCompleted(5);

      expect(updated!.isCompleted, true);
      verify(() => repo.update(const Task(id: 5, title: 'T', isCompleted: true)))
          .called(1);
    });

    test('toggleCompleted returns null and does not update if not found', () async {
      when(() => repo.getById(any())).thenAnswer((_) async => null);

      expect(await service.toggleCompleted(42), isNull);
      verifyNever(() => repo.update(any()));
    });

    test('pendingTasks delegates to findWhere', () async {
      when(() => repo.findWhere(any()))
          .thenAnswer((_) async => [const Task(id: 1, title: 'A')]);

      final pending = await service.pendingTasks();

      expect(pending.length, 1);
      verify(() => repo.findWhere(any())).called(1);
    });
  });

  group('TaskRepositoryProvider (DI)', () {
    test('throws when repository is not initialized', () {
      final provider = TaskRepositoryProvider();
      expect(() => provider.repository, throwsException);
      expect(provider.isInitialized, false);
    });

    test('initInMemory sets in-memory repository and notifies', () {
      final provider = TaskRepositoryProvider();
      var notified = 0;
      provider.addListener(() => notified++);

      provider.initInMemory();

      expect(provider.repository, isA<InMemoryTaskRepository>());
      expect(provider.currentType, 'memory');
      expect(notified, 1);
    });

    test('useRepository injects a mock', () {
      final provider = TaskRepositoryProvider();
      final mock = MockTaskRepository();

      provider.useRepository(mock, type: 'mock');

      expect(identical(provider.repository, mock), true);
      expect(provider.currentType, 'mock');
    });

    test('switchTo memory replaces previous implementation', () async {
      final provider = TaskRepositoryProvider();
      provider.useRepository(MockTaskRepository(), type: 'mock');

      await provider.switchTo('memory');

      expect(provider.repository, isA<InMemoryTaskRepository>());
    });

    test('switchTo unknown type throws ArgumentError', () {
      final provider = TaskRepositoryProvider();
      expect(() => provider.switchTo('oracle'), throwsArgumentError);
    });
  });
}

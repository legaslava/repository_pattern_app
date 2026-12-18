import '../models/task.dart';
import '../repositories/repository.dart';

/// Бізнес-логіка поверх абстрактного репозиторію.
/// Залежить лише від Repository<Task>, тому легко тестується з mock.
class TaskService {
  final Repository<Task> repository;

  TaskService(this.repository);

  Future<Task> addTask(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Title must not be empty');
    }
    return repository.insert(Task(title: trimmed));
  }

  /// Змінює статус виконання. Повертає оновлену задачу або null, якщо не знайдено.
  Future<Task?> toggleCompleted(int id) async {
    final task = await repository.getById(id);
    if (task == null) return null;
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    await repository.update(updated);
    return updated;
  }

  Future<List<Task>> pendingTasks() {
    return repository.findWhere((t) => !t.isCompleted);
  }

  Future<List<Task>> completedTasks() {
    return repository.findWhere((t) => t.isCompleted);
  }
}

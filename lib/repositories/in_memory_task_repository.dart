import '../models/task.dart';
import 'repository.dart';

/// In-Memory реалізація (для тестів і як запасний варіант).
class InMemoryTaskRepository implements Repository<Task> {
  final Map<int, Task> _storage = {};
  int _nextId = 1;

  @override
  Future<Task> insert(Task task) async {
    final id = _nextId++;
    final newTask = task.copyWith(id: id);
    _storage[id] = newTask;
    return newTask;
  }

  @override
  Future<List<Task>> getAll() async {
    return _storage.values.toList();
  }

  @override
  Future<Task?> getById(int id) async {
    return _storage[id];
  }

  @override
  Future<void> update(Task task) async {
    final id = task.id;
    if (id != null && _storage.containsKey(id)) {
      _storage[id] = task;
    }
  }

  @override
  Future<void> delete(int id) async {
    _storage.remove(id);
  }

  @override
  Future<void> deleteAll() async {
    _storage.clear();
  }

  @override
  Future<int> count() async {
    return _storage.length;
  }

  @override
  Future<List<Task>> findWhere(bool Function(Task item) test) async {
    return _storage.values.where(test).toList();
  }
}

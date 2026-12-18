import 'package:hive/hive.dart';

import '../models/task.dart';
import 'repository.dart';

/// Реалізація на Hive. Ключ запису в box = id задачі.
class HiveTaskRepository implements Repository<Task> {
  final Box<Task> box;

  HiveTaskRepository(this.box);

  @override
  Future<Task> insert(Task task) async {
    final key = await box.add(task);
    final saved = task.copyWith(id: key);
    await box.put(key, saved); // зберігаємо вже з id
    return saved;
  }

  @override
  Future<List<Task>> getAll() async {
    return box.values.toList();
  }

  @override
  Future<Task?> getById(int id) async {
    return box.get(id);
  }

  @override
  Future<void> update(Task task) async {
    final id = task.id;
    if (id != null && box.containsKey(id)) {
      await box.put(id, task);
    }
  }

  @override
  Future<void> delete(int id) async {
    await box.delete(id);
  }

  @override
  Future<void> deleteAll() async {
    await box.clear();
  }

  @override
  Future<int> count() async {
    return box.length;
  }

  @override
  Future<List<Task>> findWhere(bool Function(Task item) test) async {
    return box.values.where(test).toList();
  }
}

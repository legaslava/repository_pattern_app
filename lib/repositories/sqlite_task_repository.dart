import 'package:sqflite/sqflite.dart';

import '../models/task.dart';
import 'repository.dart';

/// Реалізація на SQLite (sqflite).
class SQLiteTaskRepository implements Repository<Task> {
  static const String table = 'tasks';

  final Database db;

  SQLiteTaskRepository(this.db);

  @override
  Future<Task> insert(Task task) async {
    final map = task.toMap()..remove('id'); // id генерує SQLite
    final id = await db.insert(table, map);
    return task.copyWith(id: id);
  }

  @override
  Future<List<Task>> getAll() async {
    final maps = await db.query(table, orderBy: 'id ASC');
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  @override
  Future<Task?> getById(int id) async {
    final maps = await db.query(table, where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Task.fromMap(maps.first);
  }

  @override
  Future<void> update(Task task) async {
    if (task.id == null) return;
    await db.update(
      table,
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  @override
  Future<void> delete(int id) async {
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> deleteAll() async {
    await db.delete(table);
  }

  @override
  Future<int> count() async {
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM $table');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  @override
  Future<List<Task>> findWhere(bool Function(Task item) test) async {
    final all = await getAll();
    return all.where(test).toList();
  }
}

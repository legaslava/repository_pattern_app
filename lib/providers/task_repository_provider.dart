import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/task.dart';
import '../repositories/hive_task_repository.dart';
import '../repositories/in_memory_task_repository.dart';
import '../repositories/repository.dart';
import '../repositories/sqlite_task_repository.dart';

/// Dependency Injection: єдине місце, де вибирається реалізація Repository.
/// UI та сервіси працюють лише з абстракцією Repository<Task>.
class TaskRepositoryProvider extends ChangeNotifier {
  Repository<Task>? _repository;
  Database? _db;
  String _currentType = 'none';

  Repository<Task> get repository {
    if (_repository == null) {
      throw Exception('Repository not initialized');
    }
    return _repository!;
  }

  bool get isInitialized => _repository != null;
  String get currentType => _currentType;

  Future<void> initSQLite() async {
    await _db?.close();
    _db = await _openDatabase();
    _repository = SQLiteTaskRepository(_db!);
    _currentType = 'sqlite';
    notifyListeners();
  }

  Future<void> initHive() async {
    final box = Hive.isBoxOpen('tasks')
        ? Hive.box<Task>('tasks')
        : await Hive.openBox<Task>('tasks');
    await _closeDb();
    _repository = HiveTaskRepository(box);
    _currentType = 'hive';
    notifyListeners();
  }

  void initInMemory() {
    _closeDb();
    _repository = InMemoryTaskRepository();
    _currentType = 'memory';
    notifyListeners();
  }

  /// Підстановка довільної реалізації (mock у тестах, інший бекенд тощо).
  void useRepository(Repository<Task> repository, {String type = 'custom'}) {
    _closeDb();
    _repository = repository;
    _currentType = type;
    notifyListeners();
  }

  /// Перемикання між реалізаціями за назвою.
  Future<void> switchTo(String type) async {
    switch (type) {
      case 'sqlite':
        await initSQLite();
        break;
      case 'hive':
        await initHive();
        break;
      case 'memory':
        initInMemory();
        break;
      default:
        throw ArgumentError('Unknown repository type: $type');
    }
  }

  Future<void> _closeDb() async {
    final db = _db;
    _db = null;
    await db?.close();
  }

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'tasks_repo.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE tasks('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'title TEXT NOT NULL, '
          'isCompleted INTEGER NOT NULL DEFAULT 0)',
        );
      },
      version: 1,
    );
  }

  @override
  void dispose() {
    _db?.close();
    super.dispose();
  }
}

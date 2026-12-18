/// Абстрактний generic-репозиторій: єдиний контракт доступу до даних,
/// не залежний від конкретного сховища (SQLite, Hive, пам'ять).
abstract class Repository<T> {
  // ---- CRUD ----
  Future<T> insert(T item);
  Future<List<T>> getAll();
  Future<T?> getById(int id);
  Future<void> update(T item);
  Future<void> delete(int id);

  // ---- Додаткові операції ----
  Future<void> deleteAll();
  Future<int> count();

  // ---- Query methods ----
  /// Повертає елементи, що задовольняють умову [test].
  Future<List<T>> findWhere(bool Function(T item) test);
}

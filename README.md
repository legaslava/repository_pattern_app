# Repository Pattern у Flutter

Практична робота, варіант 3: **Repository Pattern** — абстракція рівня доступу до даних.

## Запуск

Архів містить код (`lib/`, `test/`, `pubspec.yaml`) без платформних папок
(`android/`, `ios/` тощо). Згенеруйте їх одноразово:

```bash
cd repository_pattern_app
flutter create . --project-name repository_pattern_app
flutter pub get
flutter run          # Android / iOS / Windows / Linux / macOS (SQLite через FFI на desktop), у web стартує Hive
flutter test         # unit-тести
```

> `flutter create .` не перезаписує існуючі `lib/` та `pubspec.yaml` з архіву.
> Якщо після нього зміниться `pubspec.yaml`, перевірте, що залишилися залежності
> provider, sqflite, path, hive, hive_flutter, mocktail.

## Структура

```
lib/
  models/task.dart                          # модель Task (toMap/fromMap/copyWith)
  repositories/
    repository.dart                         # abstract Repository<T> (CRUD + query)
    sqlite_task_repository.dart             # SQLite (sqflite)
    hive_task_repository.dart               # Hive
    task_adapter.dart                       # Hive TypeAdapter (без кодогенерації)
    in_memory_task_repository.dart          # In-Memory
  providers/task_repository_provider.dart   # DI через Provider, перемикання реалізацій
  services/task_service.dart                # логіка поверх Repository (для mock-тестів)
  screens/tasks_screen.dart                 # UI з перемикачем SQLite / Hive / Memory
  main.dart
test/
  repository_contract.dart                  # спільні тести-контракт
  in_memory_repository_test.dart
  hive_repository_test.dart
  mock_and_provider_test.dart               # mocktail + тести DI
```

## Відповідність критеріям

| Критерій | Де |
|---|---|
| Abstract Repository (1) | `Repository<T>`: generic, CRUD, `deleteAll`, `count`, query-метод `findWhere` |
| Три імплементації (3) | `SQLiteTaskRepository`, `HiveTaskRepository`, `InMemoryTaskRepository` |
| DI та тести (1) | `TaskRepositoryProvider` (`initSQLite/initHive/initInMemory/switchTo/useRepository`), unit-тести з mock (mocktail) |

## Ключові рішення

- UI і `TaskService` залежать лише від `Repository<Task>`, не від конкретного сховища.
- Один контрактний набір тестів проганяється на кожній реалізації — доказ взаємозамінності (Liskov).
- Hive: `box.add` повертає ключ; id записується в об'єкт повторним `put`, тому `getById(id)` працює однаково з іншими реалізаціями.
- SQLite: `id INTEGER PRIMARY KEY AUTOINCREMENT`, id не передається в `insert`.
- На desktop SQLite працює через `sqflite_common_ffi` (`lib/db/db_init*.dart`); у web sqflite недоступний, тому застосунок стартує з Hive.

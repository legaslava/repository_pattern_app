import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'db/db_init.dart';
import 'providers/task_repository_provider.dart';
import 'repositories/task_adapter.dart';
import 'screens/tasks_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initDatabaseFactory(); // SQLite на desktop (FFI)
  await Hive.initFlutter();
  Hive.registerAdapter(TaskAdapter());

  final provider = TaskRepositoryProvider();
  try {
    // sqflite не працює у web, тому там стартуємо з Hive.
    if (kIsWeb) {
      await provider.initHive();
    } else {
      await provider.initSQLite();
    }
  } catch (_) {
    provider.initInMemory();
  }

  runApp(
    ChangeNotifierProvider<TaskRepositoryProvider>.value(
      value: provider,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Repository Pattern',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const TasksScreen(),
    );
  }
}

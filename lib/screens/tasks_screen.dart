import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_repository_provider.dart';
import '../services/task_service.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _controller = TextEditingController();
  List<Task> _tasks = [];
  int _count = 0;
  bool _loading = true;

  TaskRepositoryProvider get _provider => context.read<TaskRepositoryProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  TaskService get _service => TaskService(_provider.repository);

  Future<void> _load() async {
    setState(() => _loading = true);
    final repo = _provider.repository;
    final tasks = await repo.getAll();
    final count = await repo.count();
    if (!mounted) return;
    setState(() {
      _tasks = tasks;
      _count = count;
      _loading = false;
    });
  }

  Future<void> _add() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    await _service.addTask(text);
    _controller.clear();
    await _load();
  }

  Future<void> _toggle(Task task) async {
    await _service.toggleCompleted(task.id!);
    await _load();
  }

  Future<void> _delete(Task task) async {
    await _provider.repository.delete(task.id!);
    await _load();
  }

  Future<void> _clear() async {
    await _provider.repository.deleteAll();
    await _load();
  }

  Future<void> _switch(String type) async {
    try {
      await _provider.switchTo(type);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не вдалося перемкнути на $type: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.watch<TaskRepositoryProvider>().currentType;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Repository Pattern'),
        actions: [
          IconButton(
            tooltip: 'Видалити все',
            icon: const Icon(Icons.delete_sweep),
            onPressed: _tasks.isEmpty ? null : _clear,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                    value: 'sqlite', label: Text('SQLite'), icon: Icon(Icons.storage)),
                ButtonSegment(
                    value: 'hive', label: Text('Hive'), icon: Icon(Icons.inventory_2)),
                ButtonSegment(
                    value: 'memory', label: Text('Memory'), icon: Icon(Icons.memory)),
              ],
              selected: {type},
              onSelectionChanged: (s) => _switch(s.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Нова задача',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Додати')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Сховище: $type  •  Задач: $_count'),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _tasks.isEmpty
                    ? const Center(child: Text('Задач немає'))
                    : ListView.builder(
                        itemCount: _tasks.length,
                        itemBuilder: (context, i) {
                          final task = _tasks[i];
                          return ListTile(
                            leading: Checkbox(
                              value: task.isCompleted,
                              onChanged: (_) => _toggle(task),
                            ),
                            title: Text(
                              task.title,
                              style: task.isCompleted
                                  ? const TextStyle(
                                      decoration: TextDecoration.lineThrough)
                                  : null,
                            ),
                            subtitle: Text('id: ${task.id}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _delete(task),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

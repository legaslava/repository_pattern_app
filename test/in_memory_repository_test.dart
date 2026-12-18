import 'package:repository_pattern_app/repositories/in_memory_task_repository.dart';

import 'repository_contract.dart';

void main() {
  runRepositoryContract('In-Memory', () async => InMemoryTaskRepository());
}

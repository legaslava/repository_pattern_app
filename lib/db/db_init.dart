// Умовний імпорт: на платформах з dart:io (усі, крім web) підключається FFI-версія.
export 'db_init_stub.dart' if (dart.library.io) 'db_init_ffi.dart';

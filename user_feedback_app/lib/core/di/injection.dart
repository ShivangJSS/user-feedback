import 'package:get_it/get_it.dart';

import '../../data/database/app_database.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/database_service.dart';
import '../../data/services/device_info_service.dart';
import '../../data/services/export_service.dart';
import '../../data/services/storage_service.dart';

/// Global service locator instance.
final GetIt getIt = GetIt.instance;

/// Registers all services and shared resources used across the app.
///
/// Call this once, before `runApp`, typically from `main()`.
Future<void> setupDependencyInjection() async {
  // Database layer
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());
  getIt.registerLazySingleton<DatabaseService>(
    () => DatabaseService(getIt<AppDatabase>()),
  );

  // Auth layer
  getIt.registerLazySingleton<AuthService>(() => AuthService());

  // Storage / media
  getIt.registerLazySingleton<StorageService>(() => StorageService());

  // Export (CSV + biometrics)
  getIt.registerLazySingleton<ExportService>(
    () => ExportService(getIt<StorageService>()),
  );

  // Device info
  getIt.registerLazySingleton<DeviceInfoService>(() => DeviceInfoService());
}

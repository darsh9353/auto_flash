import 'package:get_it/get_it.dart';
import 'features/flashlight/data/datasources/flashlight_native_datasource.dart';
import 'features/flashlight/data/repositories/flashlight_repository_impl.dart';
import 'features/flashlight/domain/repositories/flashlight_repository.dart';
import 'features/flashlight/domain/usecases/manage_auto_service.dart';
import 'features/flashlight/domain/usecases/toggle_flashlight.dart';
import 'features/flashlight/presentation/bloc/flashlight_bloc.dart';

final sl = GetIt.instance; // Service Locator instance

void init() {
  // Presentation: Bloc Factory
  sl.registerFactory(() => FlashlightBloc(
        toggleFlashlight: sl(),
        manageAutoService: sl(),
      ));

  // Domain: Use Cases
  sl.registerLazySingleton(() => ToggleFlashlightUseCase(repository: sl()));
  sl.registerLazySingleton(() => ManageAutoServiceUseCase(repository: sl()));

  // Domain/Data: Single Repository Implementation
  sl.registerLazySingleton<FlashlightRepository>(
    () => FlashlightRepositoryImpl(dataSource: sl()),
  );

  // Data: Single Native DataSource
  sl.registerLazySingleton(() => FlashlightNativeDataSource());
}

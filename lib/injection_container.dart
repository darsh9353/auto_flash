import 'package:get_it/get_it.dart';
import 'features/flashlight/data/datasources/flashlight_native_datasource.dart';
import 'features/flashlight/data/repositories/flashlight_repository_impl.dart';
import 'features/flashlight/domain/repositories/flashlight_repository.dart';
import 'features/flashlight/domain/usecases/toggle_flashlight.dart';
import 'features/flashlight/presentation/bloc/flashlight_bloc.dart';

final sl = GetIt.instance; // sl is Service Locator

void init() {
  // Bloc
  sl.registerFactory(() => FlashlightBloc(toggleFlashlight: sl()));

  // Use Cases
  sl.registerLazySingleton(() => ToggleFlashlightUseCase(repository: sl()));

  // Repository
  sl.registerLazySingleton<FlashlightRepository>(
    () => FlashlightRepositoryImpl(dataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton(() => FlashlightNativeDataSource());
}

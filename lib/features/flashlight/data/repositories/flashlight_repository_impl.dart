import '../../domain/repositories/flashlight_repository.dart';
import '../datasources/flashlight_native_datasource.dart';

/// Single repository implementation coordinating all flashlight domain operations
/// through the unified native data source
class FlashlightRepositoryImpl implements FlashlightRepository {
  final FlashlightNativeDataSource dataSource;

  FlashlightRepositoryImpl({required this.dataSource});

  // --- Manual Torch Controls ---

  @override
  Future<void> turnOn() => dataSource.turnOn();

  @override
  Future<void> turnOff() => dataSource.turnOff();

  // --- Background Automation Service Controls ---

  @override
  Future<void> startAutoService() => dataSource.startAutoService();

  @override
  Future<void> stopAutoService() => dataSource.stopAutoService();

  @override
  Future<bool> isServiceRunning() => dataSource.isServiceRunning();

  @override
  Future<String> requestBatteryOptimization() =>
      dataSource.requestBatteryExemption();
}

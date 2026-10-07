import '../../domain/repositories/flashlight_repository.dart';
import '../datasources/flashlight_native_datasource.dart';

class FlashlightRepositoryImpl implements FlashlightRepository {
  final FlashlightNativeDataSource dataSource;

  FlashlightRepositoryImpl({required this.dataSource});

  @override
  Future<void> turnOn() async {
    await dataSource.turnOn();
  }

  @override
  Future<void> turnOff() async {
    await dataSource.turnOff();
  }
}

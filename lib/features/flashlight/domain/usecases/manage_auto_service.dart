import '../repositories/flashlight_repository.dart';

/// Use case that encapsulates business operations for the background automation service
class ManageAutoServiceUseCase {
  final FlashlightRepository repository;

  ManageAutoServiceUseCase({required this.repository});

  /// Starts the continuous background service in native Android
  Future<void> start() => repository.startAutoService();

  /// Stops the background service
  Future<void> stop() => repository.stopAutoService();

  /// Checks whether the service is currently active
  Future<bool> isRunning() => repository.isServiceRunning();

  /// Prompts user to exempt app from battery saving restrictions and returns status
  Future<String> requestBatteryOptimization() =>
      repository.requestBatteryOptimization();
}

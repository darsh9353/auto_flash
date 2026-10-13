/// Unified contract defining all operations for manual torch and background automation
abstract class FlashlightRepository {
  // --- Manual controls ---

  /// Turns the physical flashlight on
  Future<void> turnOn();

  /// Turns the physical flashlight off
  Future<void> turnOff();

  // --- Background automation controls ---

  /// Starts the continuous 24/7 background automation service
  Future<void> startAutoService();

  /// Stops the background automation service
  Future<void> stopAutoService();

  /// Checks if the background automation service is currently active
  Future<bool> isServiceRunning();

  /// Requests exemption from OEM battery optimizations and returns status
  Future<String> requestBatteryOptimization();
}

import 'package:flutter/services.dart';

/// Single DataSource managing all native platform interactions:
/// - Manual torch hardware control (turnOn, turnOff)
/// - Background automation service lifecycle (start, stop, status)
/// - Battery optimization exemption
class FlashlightNativeDataSource {
  static const MethodChannel _channel =
      MethodChannel('com.example.flashlight/control');

  // --- Manual Torch Controls ---

  /// Turns on the physical camera flashlight LED
  Future<void> turnOn() async {
    try {
      await _channel.invokeMethod('turnOn');
    } on PlatformException catch (e) {
      throw Exception('Failed to turn on flashlight: ${e.message}');
    }
  }

  /// Turns off the physical camera flashlight LED
  Future<void> turnOff() async {
    try {
      await _channel.invokeMethod('turnOff');
    } on PlatformException catch (e) {
      throw Exception('Failed to turn off flashlight: ${e.message}');
    }
  }

  // --- Background Automation Service Controls ---

  /// Starts the continuous background foreground service in native Kotlin
  Future<void> startAutoService() async {
    try {
      await _channel.invokeMethod('startAutoService');
    } on PlatformException catch (e) {
      throw Exception('Failed to start auto service: ${e.message}');
    }
  }

  /// Stops the background service and releases all hardware sensors
  Future<void> stopAutoService() async {
    try {
      await _channel.invokeMethod('stopAutoService');
    } on PlatformException catch (e) {
      throw Exception('Failed to stop auto service: ${e.message}');
    }
  }

  /// Queries native Android to check if the background service is actively running
  Future<bool> isServiceRunning() async {
    try {
      final bool? isRunning = await _channel.invokeMethod('isServiceRunning');
      return isRunning ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Requests battery optimization exemption and returns status string:
  /// 'ALREADY_EXEMPTED', 'PROMPT_OPENED', 'SETTINGS_OPENED', or 'NOT_SUPPORTED'
  Future<String> requestBatteryExemption() async {
    try {
      final String? result =
          await _channel.invokeMethod<String>('requestBatteryExemption');
      return result ?? 'UNKNOWN';
    } on PlatformException catch (e) {
      throw Exception('Failed to request battery exemption: ${e.message}');
    }
  }
}

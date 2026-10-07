import 'package:flutter/services.dart';

class FlashlightNativeDataSource {
  static const MethodChannel _channel = MethodChannel('com.example.flashlight/control');

  Future<void> turnOn() async {
    try {
      await _channel.invokeMethod('turnOn');
    } on PlatformException catch (e) {
      throw Exception('Failed to turn on flashlight: ${e.message}');
    }
  }

  Future<void> turnOff() async {
    try {
      await _channel.invokeMethod('turnOff');
    } on PlatformException catch (e) {
      throw Exception('Failed to turn off flashlight: ${e.message}');
    }
  }
}

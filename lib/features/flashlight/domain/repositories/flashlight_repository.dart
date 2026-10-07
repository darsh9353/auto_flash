abstract class FlashlightRepository {
  /// Turns the flashlight hardware on.
  Future<void> turnOn();

  /// Turns the flashlight hardware off.
  Future<void> turnOff();
}

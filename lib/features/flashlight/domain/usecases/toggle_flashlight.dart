import '../repositories/flashlight_repository.dart';

class ToggleFlashlightUseCase {
  final FlashlightRepository repository;

  ToggleFlashlightUseCase({required this.repository});

  /// Executes the toggle logic.
  /// Passes true to turn on, false to turn off.
  Future<void> call(bool turnOn) async {
    if (turnOn) {
      await repository.turnOn();
    } else {
      await repository.turnOff();
    }
  }
}

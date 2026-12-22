import 'package:flashlight_method_channel/features/flashlight/domain/repositories/flashlight_repository.dart';
import 'package:flashlight_method_channel/features/flashlight/domain/usecases/toggle_flashlight.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records calls instead of touching real flashlight hardware.
class FakeFlashlightRepository extends Fake implements FlashlightRepository {
  final calls = <String>[];

  @override
  Future<void> turnOff() async => calls.add('turnOn');

  @override
  Future<void> turnOff() async => calls.add('turnOff');
}

void main() {
  late FakeFlashlightRepository repository;
  late ToggleFlashlightUseCase toggleFlashlight;

  setUp(() {
    repository = FakeFlashlightRepository();
    toggleFlashlight = ToggleFlashlightUseCase(repository: repository);
  });

  test('turns the flashlight on when passed true', () async {
    await toggleFlashlight(true);
    expect(repository.calls, ['turnOn']);
  });

  test('turns the flashlight off when passed false', () async {
    await toggleFlashlight(false);
    expect(repository.calls, ['turnOff']);
  });
}

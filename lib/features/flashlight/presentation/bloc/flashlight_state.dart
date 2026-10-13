/// States emitted to update the flashlight UI
abstract class FlashlightState {}

/// Initial state before any action is executed
class FlashlightInitial extends FlashlightState {}

/// Base loaded state tracking both manual torch and background service status
class FlashlightLoadedState extends FlashlightState {
  final bool isManualTorchOn;
  final bool isAutoServiceActive;

  FlashlightLoadedState({
    required this.isManualTorchOn,
    required this.isAutoServiceActive,
  });
}

/// State representing flashlight turned ON
class FlashlightOnState extends FlashlightLoadedState {
  FlashlightOnState({super.isAutoServiceActive = false})
      : super(isManualTorchOn: true);
}

/// State representing flashlight turned OFF
class FlashlightOffState extends FlashlightLoadedState {
  FlashlightOffState({super.isAutoServiceActive = false})
      : super(isManualTorchOn: false);
}

/// State representing an error occurred
class FlashlightErrorState extends FlashlightState {
  final String message;
  FlashlightErrorState(this.message);
}

/// State emitted when an informational message should be displayed to the user
class FlashlightMessageState extends FlashlightLoadedState {
  final String message;
  final bool isSuccess;

  FlashlightMessageState(
    this.message, {
    this.isSuccess = true,
    required super.isManualTorchOn,
    required super.isAutoServiceActive,
  });
}

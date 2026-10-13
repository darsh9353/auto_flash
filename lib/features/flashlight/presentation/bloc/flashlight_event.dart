/// Events dispatched by the UI to control flashlight operations and background service
abstract class FlashlightEvent {}

/// Manually toggles the physical flashlight on or off
class ToggleFlashlightEvent extends FlashlightEvent {}

/// Checks whether the background service is running when the app opens
class CheckServiceStatusEvent extends FlashlightEvent {}

/// Toggles the continuous background service on or off
class ToggleAutoServiceEvent extends FlashlightEvent {}

/// Opens system settings to request battery optimization whitelist
class RequestBatteryOptimizationEvent extends FlashlightEvent {}

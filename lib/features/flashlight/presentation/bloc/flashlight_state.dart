abstract class FlashlightState {}

class FlashlightInitial extends FlashlightState {}

class FlashlightOnState extends FlashlightState {}

class FlashlightOffState extends FlashlightState {}

class FlashlightErrorState extends FlashlightState {
  final String message;
  FlashlightErrorState(this.message);
}

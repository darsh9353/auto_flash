import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/toggle_flashlight.dart';
import 'flashlight_event.dart';
import 'flashlight_state.dart';

class FlashlightBloc extends Bloc<FlashlightEvent, FlashlightState> {
  final ToggleFlashlightUseCase toggleFlashlight;
  bool _isOn = false;

  FlashlightBloc({required this.toggleFlashlight}) : super(FlashlightInitial()) {
    on<ToggleFlashlightEvent>((event, emit) async {
      try {
        final nextStateIsOn = !_isOn;
        await toggleFlashlight(nextStateIsOn);
        _isOn = nextStateIsOn;
        
        if (_isOn) {
          emit(FlashlightOnState());
        } else {
          emit(FlashlightOffState());
        }
      } catch (e) {
        emit(FlashlightErrorState(e.toString()));
      }
    });
  }
}

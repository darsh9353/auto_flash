import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/manage_auto_service.dart';
import '../../domain/usecases/toggle_flashlight.dart';
import 'flashlight_event.dart';
import 'flashlight_state.dart';

/// Manages UI states for manual flashlight controls and the 24/7 background service
class FlashlightBloc extends Bloc<FlashlightEvent, FlashlightState> {
  final ToggleFlashlightUseCase toggleFlashlight;
  final ManageAutoServiceUseCase manageAutoService;

  bool _isManualTorchOn = false;
  bool _isAutoServiceActive = false;

  FlashlightBloc({
    required this.toggleFlashlight,
    required this.manageAutoService,
  }) : super(FlashlightInitial()) {

    // Syncs UI with active background service state when app is opened
    on<CheckServiceStatusEvent>((event, emit) async {
      try {
        _isAutoServiceActive = await manageAutoService.isRunning();
        emit(_buildLoadedState());
      } catch (e) {
        emit(FlashlightErrorState(e.toString()));
      }
    });

    // Manually turns the flashlight on or off
    on<ToggleFlashlightEvent>((event, emit) async {
      try {
        final nextState = !_isManualTorchOn;
        await toggleFlashlight(nextState);
        _isManualTorchOn = nextState;
        emit(_buildLoadedState());
      } catch (e) {
        emit(FlashlightErrorState(e.toString()));
      }
    });

    // Starts or stops the continuous background service
    on<ToggleAutoServiceEvent>((event, emit) async {
      try {
        if (_isAutoServiceActive) {
          await manageAutoService.stop();
          _isAutoServiceActive = false;
        } else {
          await manageAutoService.start();
          _isAutoServiceActive = true;
        }
        emit(_buildLoadedState());
      } catch (e) {
        emit(FlashlightErrorState(e.toString()));
      }
    });

    // Requests battery optimization exemption and provides feedback message to the user
    on<RequestBatteryOptimizationEvent>((event, emit) async {
      try {
        final status = await manageAutoService.requestBatteryOptimization();
        if (status == 'ALREADY_EXEMPTED') {
          emit(FlashlightMessageState(
            'App is already exempt from battery optimization.',
            isSuccess: true,
            isManualTorchOn: _isManualTorchOn,
            isAutoServiceActive: _isAutoServiceActive,
          ));
        } else if (status == 'PROMPT_OPENED') {
          emit(FlashlightMessageState(
            'Please tap "Allow" on the system dialog.',
            isSuccess: true,
            isManualTorchOn: _isManualTorchOn,
            isAutoServiceActive: _isAutoServiceActive,
          ));
        } else if (status == 'SETTINGS_OPENED') {
          emit(FlashlightMessageState(
            'Opened Settings. Set Battery to "Unrestricted" or "Don\'t optimize".',
            isSuccess: true,
            isManualTorchOn: _isManualTorchOn,
            isAutoServiceActive: _isAutoServiceActive,
          ));
        } else {
          emit(_buildLoadedState());
        }
      } catch (e) {
        emit(FlashlightErrorState(e.toString()));
      }
    });
  }

  FlashlightLoadedState _buildLoadedState() {
    if (_isManualTorchOn) {
      return FlashlightOnState(isAutoServiceActive: _isAutoServiceActive);
    } else {
      return FlashlightOffState(isAutoServiceActive: _isAutoServiceActive);
    }
  }
}

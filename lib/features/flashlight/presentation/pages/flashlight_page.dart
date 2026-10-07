import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/flashlight_bloc.dart';
import '../bloc/flashlight_event.dart';
import '../bloc/flashlight_state.dart';

class FlashlightPage extends StatelessWidget {
  const FlashlightPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashlight Control'),
        centerTitle: true,
      ),
      body: BlocListener<FlashlightBloc, FlashlightState>(
        listener: (context, state) {
          if (state is FlashlightErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message), 
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Center(
          child: BlocBuilder<FlashlightBloc, FlashlightState>(
            builder: (context, state) {
              bool isOn = state is FlashlightOnState;
              return IconButton(
                iconSize: 120,
                color: isOn ? Colors.yellowAccent : Colors.grey,
                icon: Icon(isOn ? Icons.flashlight_on : Icons.flashlight_off),
                onPressed: () {
                  context.read<FlashlightBloc>().add(ToggleFlashlightEvent());
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

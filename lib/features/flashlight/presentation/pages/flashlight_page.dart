import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/flashlight_bloc.dart';
import '../bloc/flashlight_event.dart';
import '../bloc/flashlight_state.dart';

class FlashlightPage extends StatelessWidget {
  const FlashlightPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlashlightBloc, FlashlightState>(
      listener: _handleStateChanges,
      child: BlocBuilder<FlashlightBloc, FlashlightState>(
        builder: (context, state) {
          final isOn = state is FlashlightOnState;
          
          return Scaffold(
            backgroundColor: isOn ? Colors.lightGreen[50] : Colors.blueGrey[900],
            appBar: _FlashlightAppBar(isOn: isOn),
            body: _FlashlightBody(isOn: isOn),
          );
        },
      ),
    );
  }

  void _handleStateChanges(BuildContext context, FlashlightState state) {
    if (state is FlashlightErrorState) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class _FlashlightAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isOn;
  const _FlashlightAppBar({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('FLASHLIGHT'),
      centerTitle: true,
      backgroundColor: isOn ? Colors.lightGreen : Colors.blueGrey[800],
      foregroundColor: Colors.white,
      elevation: 4,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _FlashlightBody extends StatelessWidget {
  final bool isOn;
  const _FlashlightBody({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _FlashlightButton(isOn: isOn),
          const SizedBox(height: 40),
          _FlashlightStatusText(isOn: isOn),
        ],
      ),
    );
  }
}

class _FlashlightButton extends StatelessWidget {
  final bool isOn;
  const _FlashlightButton({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      iconSize: 150,
      color: isOn ? Colors.lightGreen[600] : Colors.grey[600],
      icon: Icon(isOn ? Icons.flashlight_on : Icons.flashlight_off),
      onPressed: () => context.read<FlashlightBloc>().add(ToggleFlashlightEvent()),
    );
  }
}

class _FlashlightStatusText extends StatelessWidget {
  final bool isOn;
  const _FlashlightStatusText({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return Text(
      isOn ? 'ON' : 'OFF',
      style: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: isOn ? Colors.lightGreen[900] : Colors.blueGrey[200],
      ),
    );
  }
}

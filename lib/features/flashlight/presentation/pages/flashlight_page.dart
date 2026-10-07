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
            extendBodyBehindAppBar: true,
            appBar: const _FlashlightAppBar(),
            body: _FlashlightBody(isOn: isOn),
          );
        },
      ),
    );
  }

  void _handleStateChanges(BuildContext context, FlashlightState state) {
    if (state is FlashlightErrorState) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message), backgroundColor: Colors.red),
      );
    }
  }
}

class _FlashlightAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _FlashlightAppBar();

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('FLASHLIGHT'),
      centerTitle: true,
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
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
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            Color.fromARGB(255, 104, 143, 119),
            Color.fromARGB(255, 64, 82, 71),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _FlashlightButton(isOn: isOn),
            const SizedBox(height: 40),
            _FlashlightStatusText(isOn: isOn),
          ],
        ),
      ),
    );
  }
}

class _FlashlightButton extends StatelessWidget {
  final bool isOn;
  const _FlashlightButton({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isOn ? Colors.white.withAlpha(80) : Colors.transparent,
      ),
      child: IconButton(
        iconSize: 150,
        color: isOn ? Colors.yellowAccent : Colors.black54,
        icon: Icon(isOn ? Icons.flashlight_on : Icons.flashlight_off),
        onPressed: () =>
            context.read<FlashlightBloc>().add(ToggleFlashlightEvent()),
      ),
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

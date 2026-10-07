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
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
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
      title: const Text(
        'FLASHLIGHT',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: 4,
          fontSize: 18,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      backgroundColor: isOn ? const Color(0xFF2C3E50) : const Color(0xFF0F2027),
      elevation: isOn ? 10 : 0,
      shadowColor: Colors.black45,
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      width: double.infinity,
      height: double.infinity,
      decoration: _buildBackgroundDecoration(),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _FlashlightButton(isOn: isOn),
            const SizedBox(height: 60),
            _FlashlightStatusText(isOn: isOn),
          ],
        ),
      ),
    );
  }

  BoxDecoration _buildBackgroundDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isOn
            ? const [Color(0xFF2C3E50), Color(0xFF1A252C)]
            : const [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
      ),
    );
  }
}

class _FlashlightButton extends StatelessWidget {
  final bool isOn;
  const _FlashlightButton({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<FlashlightBloc>().add(ToggleFlashlightEvent()),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        height: 220,
        width: 220,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isOn ? Colors.white : const Color(0xFF182229),
          boxShadow: _buildShadows(),
        ),
        child: Icon(
          isOn ? Icons.flashlight_on : Icons.flashlight_off,
          size: 90,
          color: isOn ? const Color(0xFF2C3E50) : Colors.grey[600],
        ),
      ),
    );
  }

  List<BoxShadow> _buildShadows() {
    if (isOn) {
      return [
        BoxShadow(color: Colors.white.withAlpha(128), blurRadius: 80, spreadRadius: 20),
        BoxShadow(color: Colors.amber.withAlpha(51), blurRadius: 50, spreadRadius: 10),
      ];
    }
    return [
      BoxShadow(color: Colors.black.withAlpha(153), blurRadius: 30, spreadRadius: 5, offset: const Offset(0, 15)),
      BoxShadow(color: Colors.white.withAlpha(5), blurRadius: 10, spreadRadius: -5, offset: const Offset(0, -5)),
    ];
  }
}

class _FlashlightStatusText extends StatelessWidget {
  final bool isOn;
  const _FlashlightStatusText({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 400),
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        letterSpacing: 8,
        color: isOn ? Colors.white : Colors.white54,
      ),
      child: Text(isOn ? 'ON' : 'OFF'),
    );
  }
}

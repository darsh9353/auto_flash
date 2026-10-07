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
      backgroundColor: const Color(0xFF121212), // Deep dark background
      appBar: AppBar(
        title: const Text(
          'FLASHLIGHT',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 4,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocListener<FlashlightBloc, FlashlightState>(
        listener: (context, state) {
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
        },
        child: Center(
          child: BlocBuilder<FlashlightBloc, FlashlightState>(
            builder: (context, state) {
              final isOn = state is FlashlightOnState;
              
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      context.read<FlashlightBloc>().add(ToggleFlashlightEvent());
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                      height: 220,
                      width: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isOn ? Colors.white : const Color(0xFF242424),
                        boxShadow: isOn
                            ? [
                                // Glowing effect when ON
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.5),
                                  blurRadius: 80,
                                  spreadRadius: 20,
                                ),
                                BoxShadow(
                                  color: Colors.yellow.withOpacity(0.3),
                                  blurRadius: 40,
                                  spreadRadius: 5,
                                ),
                              ]
                            : [
                                // Subtle shadow when OFF
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.8),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                  offset: const Offset(0, 15),
                                )
                              ],
                      ),
                      child: Icon(
                        isOn ? Icons.flashlight_on : Icons.flashlight_off,
                        size: 90,
                        color: isOn ? const Color(0xFF121212) : Colors.grey[700],
                      ),
                    ),
                  ),
                  const SizedBox(height: 60),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 400),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 8,
                      color: isOn ? Colors.white : Colors.grey[700],
                    ),
                    child: Text(isOn ? 'ON' : 'OFF'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

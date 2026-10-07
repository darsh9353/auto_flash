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
      child: BlocBuilder<FlashlightBloc, FlashlightState>(
        builder: (context, state) {
          final isOn = state is FlashlightOnState;
          
          return Scaffold(
            appBar: AppBar(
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
              // Add a beautiful dynamic color to the AppBar
              backgroundColor: isOn ? const Color(0xFF2C3E50) : const Color(0xFF0F2027),
              elevation: isOn ? 10 : 0,
              shadowColor: Colors.black45,
            ),
            body: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                // Add a beautiful gradient to the screen background
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isOn
                      ? [
                          const Color(0xFF2C3E50), // Lighter slate blue
                          const Color(0xFF1A252C), // Darker slate
                        ]
                      : [
                          const Color(0xFF0F2027), // Deep midnight blue
                          const Color(0xFF203A43), // Rich teal hue
                          const Color(0xFF2C5364), // Slightly lighter bottom
                        ],
                ),
              ),
              child: Center(
                child: Column(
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
                          color: isOn ? Colors.white : const Color(0xFF182229),
                          boxShadow: isOn
                              ? [
                                  // White and yellow glow when ON
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.5),
                                    blurRadius: 80,
                                    spreadRadius: 20,
                                  ),
                                  BoxShadow(
                                    color: Colors.amber.withOpacity(0.2),
                                    blurRadius: 50,
                                    spreadRadius: 10,
                                  ),
                                ]
                              : [
                                  // Subtle drop shadow when OFF
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.6),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                    offset: const Offset(0, 15),
                                  ),
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.02),
                                    blurRadius: 10,
                                    spreadRadius: -5,
                                    offset: const Offset(0, -5),
                                  )
                                ],
                        ),
                        child: Icon(
                          isOn ? Icons.flashlight_on : Icons.flashlight_off,
                          size: 90,
                          color: isOn ? const Color(0xFF2C3E50) : Colors.grey[600],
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
                        color: isOn ? Colors.white : Colors.white54,
                      ),
                      child: Text(isOn ? 'ON' : 'OFF'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

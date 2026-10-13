import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/flashlight_bloc.dart';
import '../bloc/flashlight_event.dart';
import '../bloc/flashlight_state.dart';

/// Main page providing manual torch controls and continuous 24/7 auto-mode settings
class FlashlightPage extends StatefulWidget {
  const FlashlightPage({super.key});

  @override
  State<FlashlightPage> createState() => _FlashlightPageState();
}

class _FlashlightPageState extends State<FlashlightPage> {
  @override
  void initState() {
    super.initState();
    // Queries native Android to check if the background service is actively running
    context.read<FlashlightBloc>().add(CheckServiceStatusEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlashlightBloc, FlashlightState>(
      listener: _handleStateChanges,
      child: BlocBuilder<FlashlightBloc, FlashlightState>(
        builder: (context, state) {
          final isTorchOn = state is FlashlightLoadedState
              ? state.isManualTorchOn
              : false;
          final isAutoActive = state is FlashlightLoadedState
              ? state.isAutoServiceActive
              : false;

          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: _FlashlightAppBar(
              onBatteryExemptionTap: () => context
                  .read<FlashlightBloc>()
                  .add(RequestBatteryOptimizationEvent()),
            ),
            body: _FlashlightBody(
              isTorchOn: isTorchOn,
              isAutoActive: isAutoActive,
            ),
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
        ),
      );
    } else if (state is FlashlightMessageState) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                state.isSuccess
                    ? Icons.check_circle_outline
                    : Icons.info_outline,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(state.message)),
            ],
          ),
          backgroundColor: state.isSuccess
              ? const Color(0xFF2E7D32)
              : const Color(0xFF1565C0),
          duration: const Duration(seconds: 4),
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
  final VoidCallback onBatteryExemptionTap;

  const _FlashlightAppBar({required this.onBatteryExemptionTap});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text(
        'FLASHLIGHT',
        style: TextStyle(
          letterSpacing: 2.0,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.battery_saver),
          tooltip: 'Exempt from Battery Optimization',
          onPressed: onBatteryExemptionTap,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _FlashlightBody extends StatelessWidget {
  final bool isTorchOn;
  final bool isAutoActive;

  const _FlashlightBody({
    required this.isTorchOn,
    required this.isAutoActive,
  });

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
            Color.fromARGB(255, 34, 48, 40),
            Color.fromARGB(255, 17, 24, 20),
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Manual torch toggle button
              _ManualFlashlightButton(isOn: isTorchOn),
              const SizedBox(height: 24),
              // Status text for manual mode
              _ManualStatusText(isOn: isTorchOn),
              const SizedBox(height: 40),
              // Card for 24/7 background automation service
              _AutoServiceCard(isAutoActive: isAutoActive),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManualFlashlightButton extends StatelessWidget {
  final bool isOn;

  const _ManualFlashlightButton({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isOn
            ? Colors.yellowAccent.withAlpha(40)
            : Colors.white.withAlpha(10),
        boxShadow: isOn
            ? [
                BoxShadow(
                  color: Colors.yellowAccent.withAlpha(60),
                  blurRadius: 40,
                  spreadRadius: 10,
                )
              ]
            : [],
      ),
      child: IconButton(
        iconSize: 130,
        color: isOn ? Colors.yellowAccent : Colors.white38,
        icon: Icon(isOn ? Icons.flashlight_on : Icons.flashlight_off),
        onPressed: () =>
            context.read<FlashlightBloc>().add(ToggleFlashlightEvent()),
      ),
    );
  }
}

class _ManualStatusText extends StatelessWidget {
  final bool isOn;

  const _ManualStatusText({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return Text(
      isOn ? 'MANUAL · ON' : 'MANUAL · OFF',
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
        color: isOn ? Colors.yellowAccent : Colors.white38,
      ),
    );
  }
}

class _AutoServiceCard extends StatelessWidget {
  final bool isAutoActive;

  const _AutoServiceCard({required this.isAutoActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isAutoActive
              ? Colors.lightGreenAccent.withAlpha(100)
              : Colors.white.withAlpha(20),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isAutoActive
                      ? Colors.lightGreenAccent.withAlpha(30)
                      : Colors.white.withAlpha(15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.brightness_auto,
                  color: isAutoActive ? Colors.lightGreenAccent : Colors.white70,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continuous Auto Mode',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Runs 24/7 even when closed or locked',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isAutoActive,
                activeThumbColor: Colors.lightGreenAccent,
                onChanged: (_) => context
                    .read<FlashlightBloc>()
                    .add(ToggleAutoServiceEvent()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12),
          const SizedBox(height: 12),
          // Status pill
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isAutoActive ? Colors.lightGreenAccent : Colors.grey,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isAutoActive
                    ? 'Active in Background (Pocket & Light Protected)'
                    : 'Inactive (Turn switch ON to monitor)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isAutoActive ? Colors.lightGreenAccent : Colors.white54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Button to whitelist app from OEM battery savers
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                side: const BorderSide(color: Colors.white24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.shield_outlined, size: 18),
              label: const Text(
                'Whitelist from Battery Optimization',
                style: TextStyle(fontSize: 13),
              ),
              onPressed: () => context
                  .read<FlashlightBloc>()
                  .add(RequestBatteryOptimizationEvent()),
            ),
          ),
        ],
      ),
    );
  }
}

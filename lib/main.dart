import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/flashlight/presentation/bloc/flashlight_bloc.dart';
import 'features/flashlight/presentation/pages/flashlight_page.dart';
import 'injection_container.dart' as di;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  di.init(); // Initialize Dependency Injection
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashlight App',
      theme: ThemeData.dark(),
      home: BlocProvider(
        create: (_) => di.sl<FlashlightBloc>(),
        child: const FlashlightPage(),
      ),
    );
  }
}

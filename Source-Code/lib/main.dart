import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/stepora_controller.dart';
import 'theme/stepora_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = SteporaController();
  await controller.initialize();
  runApp(SteporaApp(controller: controller));
}

class SteporaApp extends StatelessWidget {
  const SteporaApp({
    super.key,
    required this.controller,
  });

  final SteporaController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Stepora',
          debugShowCheckedModeBanner: false,
          theme: SteporaTheme.light(),
          darkTheme: SteporaTheme.dark(),
          themeMode: controller.themeMode,
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}

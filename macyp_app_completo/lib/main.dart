import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MacypApp());
}

class MacypApp extends StatelessWidget {
  const MacypApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Macyp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2B3A67),
      ),
      home: FutureBuilder<void>(
        future: ApiService.instance.carregarSessao(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return ApiService.instance.logado
              ? const HomeScreen()
              : const LoginScreen();
        },
      ),
    );
  }
}

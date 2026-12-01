import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'cursos_screen.dart';
import 'login_screen.dart';
import 'progresso_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _aba = 0;

  Future<void> _sair() async {
    await ApiService.instance.sair();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nome = ApiService.instance.nomeUsuario ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(_aba == 0 ? 'Cursos' : 'Meu progresso'),
        actions: [
          IconButton(
            tooltip: 'Sair${nome.isEmpty ? '' : ' ($nome)'}',
            icon: const Icon(Icons.logout),
            onPressed: _sair,
          ),
        ],
      ),
      // Trocar de aba recria a tela, então o progresso sempre vem atualizado.
      body: _aba == 0 ? const CursosScreen() : const ProgressoScreen(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (i) => setState(() => _aba = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.school_outlined),
              selectedIcon: Icon(Icons.school),
              label: 'Cursos'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Progresso'),
        ],
      ),
    );
  }
}

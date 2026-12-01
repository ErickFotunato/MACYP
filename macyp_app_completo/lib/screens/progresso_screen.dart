import 'package:flutter/material.dart';

import '../models/curso.dart';
import '../services/api_service.dart';
import '../widgets/erro_view.dart';

class ProgressoScreen extends StatefulWidget {
  const ProgressoScreen({super.key});

  @override
  State<ProgressoScreen> createState() => _ProgressoScreenState();
}

class _ProgressoScreenState extends State<ProgressoScreen> {
  late Future<List<ProgressoCurso>> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = ApiService.instance.listarProgresso();
  }

  void _recarregar() {
    setState(() => _futuro = ApiService.instance.listarProgresso());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ProgressoCurso>>(
      future: _futuro,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ErroView(
            mensagem: snapshot.error.toString(),
            onTentarNovamente: _recarregar,
          );
        }

        final itens = snapshot.data!;
        if (itens.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Você ainda não está em nenhum curso. Abra a aba Cursos e inscreva-se em um.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _recarregar(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: itens.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final p = itens[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(p.titulo,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ),
                          if (p.concluido)
                            const Chip(label: Text('Concluído')),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(value: p.percentual / 100),
                      const SizedBox(height: 8),
                      Text(
                          '${p.aulasConcluidas} de ${p.totalAulas} aulas • ${p.percentual}%'),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

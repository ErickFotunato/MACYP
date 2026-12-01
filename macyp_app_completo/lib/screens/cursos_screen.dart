import 'package:flutter/material.dart';

import '../models/curso.dart';
import '../services/api_service.dart';
import '../widgets/erro_view.dart';
import 'curso_detalhe_screen.dart';

class CursosScreen extends StatefulWidget {
  const CursosScreen({super.key});

  @override
  State<CursosScreen> createState() => _CursosScreenState();
}

class _CursosScreenState extends State<CursosScreen> {
  late Future<List<Curso>> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = ApiService.instance.listarCursos();
  }

  void _recarregar() {
    setState(() => _futuro = ApiService.instance.listarCursos());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Curso>>(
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

        final cursos = snapshot.data!;
        if (cursos.isEmpty) {
          return const Center(child: Text('Nenhum curso disponível ainda.'));
        }

        return RefreshIndicator(
          onRefresh: () async => _recarregar(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cursos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final c = cursos[i];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(c.titulo,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                        '${c.categoria}\n${c.totalAulas} aulas • ${c.cargaHorariaMin} min'),
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CursoDetalheScreen(cursoId: c.id),
                    ),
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

import 'package:flutter/material.dart';

import '../models/curso.dart';
import '../services/api_service.dart';
import '../widgets/erro_view.dart';

class CursoDetalheScreen extends StatefulWidget {
  final int cursoId;
  const CursoDetalheScreen({super.key, required this.cursoId});

  @override
  State<CursoDetalheScreen> createState() => _CursoDetalheScreenState();
}

class _CursoDetalheScreenState extends State<CursoDetalheScreen> {
  late Future<_Dados> _futuro;

  // A API ainda não informa quais aulas já foram concluídas,
  // então guardamos aqui só as marcadas nesta sessão.
  final Set<int> _concluidasNaSessao = {};
  bool? _inscritoOverride;

  @override
  void initState() {
    super.initState();
    _futuro = _carregar();
  }

  Future<_Dados> _carregar() async {
    final resultados = await Future.wait([
      ApiService.instance.buscarCurso(widget.cursoId),
      ApiService.instance.listarProgresso(),
    ]);
    final curso = resultados[0] as Curso;
    final progresso = resultados[1] as List<ProgressoCurso>;
    final inscrito = progresso.any((p) => p.cursoId == widget.cursoId);
    return _Dados(curso, inscrito);
  }

  void _mostrar(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _inscrever() async {
    try {
      await ApiService.instance.inscrever(widget.cursoId);
      setState(() => _inscritoOverride = true);
      _mostrar('Inscrição realizada.');
    } on ApiException catch (e) {
      _mostrar(e.mensagem);
    }
  }

  Future<void> _concluir(Aula aula) async {
    try {
      await ApiService.instance.concluirAula(aula.id);
      setState(() => _concluidasNaSessao.add(aula.id));
      _mostrar('Aula marcada como concluída.');
    } on ApiException catch (e) {
      _mostrar(e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Curso')),
      body: FutureBuilder<_Dados>(
        future: _futuro,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErroView(
              mensagem: snapshot.error.toString(),
              onTentarNovamente: () => setState(() => _futuro = _carregar()),
            );
          }

          final curso = snapshot.data!.curso;
          final inscrito = _inscritoOverride ?? snapshot.data!.inscrito;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(curso.titulo,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('${curso.categoria} • ${curso.cargaHorariaMin} min'),
              if (curso.descricao != null) ...[
                const SizedBox(height: 12),
                Text(curso.descricao!),
              ],
              const SizedBox(height: 16),
              if (!inscrito)
                FilledButton(
                  onPressed: _inscrever,
                  child: const Text('Inscrever-se'),
                )
              else
                const Chip(
                  avatar: Icon(Icons.check, size: 18),
                  label: Text('Você está inscrita neste curso'),
                ),
              const SizedBox(height: 24),
              Text('Aulas', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final aula in curso.aulas)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${aula.ordem}')),
                    title: Text(aula.titulo),
                    subtitle: aula.descricao == null ? null : Text(aula.descricao!),
                    trailing: _concluidasNaSessao.contains(aula.id)
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : inscrito
                            ? TextButton(
                                onPressed: () => _concluir(aula),
                                child: const Text('Concluir'),
                              )
                            : null,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Dados {
  final Curso curso;
  final bool inscrito;
  _Dados(this.curso, this.inscrito);
}

class Aula {
  final int id;
  final String titulo;
  final String? descricao;
  final String? videoUrl;
  final int ordem;

  Aula({
    required this.id,
    required this.titulo,
    this.descricao,
    this.videoUrl,
    required this.ordem,
  });

  factory Aula.fromJson(Map<String, dynamic> json) => Aula(
        id: (json['id'] as num).toInt(),
        titulo: json['titulo'] as String,
        descricao: json['descricao'] as String?,
        videoUrl: json['video_url'] as String?,
        ordem: (json['ordem'] as num).toInt(),
      );
}

class Curso {
  final int id;
  final String titulo;
  final String? descricao;
  final String categoria;
  final int cargaHorariaMin;
  final int totalAulas;
  final List<Aula> aulas;

  Curso({
    required this.id,
    required this.titulo,
    this.descricao,
    required this.categoria,
    required this.cargaHorariaMin,
    this.totalAulas = 0,
    this.aulas = const [],
  });

  factory Curso.fromJson(Map<String, dynamic> json) {
    final aulasJson = (json['aulas'] as List?) ?? [];
    return Curso(
      id: (json['id'] as num).toInt(),
      titulo: json['titulo'] as String,
      descricao: json['descricao'] as String?,
      categoria: (json['categoria'] ?? '') as String,
      cargaHorariaMin: ((json['carga_horaria_min'] ?? 0) as num).toInt(),
      totalAulas: ((json['total_aulas'] ?? aulasJson.length) as num).toInt(),
      aulas: aulasJson
          .map((a) => Aula.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ProgressoCurso {
  final int cursoId;
  final String titulo;
  final int totalAulas;
  final int aulasConcluidas;
  final int percentual;
  final bool concluido;

  ProgressoCurso({
    required this.cursoId,
    required this.titulo,
    required this.totalAulas,
    required this.aulasConcluidas,
    required this.percentual,
    required this.concluido,
  });

  factory ProgressoCurso.fromJson(Map<String, dynamic> json) => ProgressoCurso(
        cursoId: (json['curso_id'] as num).toInt(),
        titulo: json['titulo'] as String,
        totalAulas: (json['total_aulas'] as num).toInt(),
        aulasConcluidas: (json['aulas_concluidas'] as num).toInt(),
        percentual: (json['percentual'] as num).toInt(),
        concluido: json['concluido'] as bool,
      );
}

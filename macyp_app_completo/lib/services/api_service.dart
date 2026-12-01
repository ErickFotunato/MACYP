import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models/curso.dart';

class ApiException implements Exception {
  final String mensagem;
  ApiException(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Único ponto de contato do app com a API.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  String? _token;
  String? nomeUsuario;

  bool get logado => _token != null;

  // ---------- Sessão ----------

  Future<void> carregarSessao() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    nomeUsuario = prefs.getString('nome');
  }

  Future<void> _salvarSessao(String token, String nome) async {
    _token = token;
    nomeUsuario = nome;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('nome', nome);
  }

  Future<void> sair() async {
    _token = null;
    nomeUsuario = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('nome');
  }

  // ---------- HTTP ----------

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  dynamic _tratar(http.Response r) {
    final corpo = r.body.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
    if (r.statusCode >= 200 && r.statusCode < 300) return corpo;

    if (r.statusCode == 401 && _token != null) {
      throw ApiException('Sua sessão expirou. Entre novamente.');
    }
    final erro = corpo is Map ? corpo['erro'] : null;
    throw ApiException(erro?.toString() ?? 'Erro ${r.statusCode} no servidor.');
  }

  Future<dynamic> _get(String caminho) async {
    try {
      final r = await http
          .get(Uri.parse('$baseUrl$caminho'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      return _tratar(r);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
          'Não foi possível conectar ao servidor. Verifique se a API está rodando.');
    }
  }

  Future<dynamic> _post(String caminho, [Map<String, dynamic>? corpo]) async {
    try {
      final r = await http
          .post(
            Uri.parse('$baseUrl$caminho'),
            headers: _headers,
            body: jsonEncode(corpo ?? {}),
          )
          .timeout(const Duration(seconds: 10));
      return _tratar(r);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
          'Não foi possível conectar ao servidor. Verifique se a API está rodando.');
    }
  }

  // ---------- Autenticação ----------

  Future<void> login(String email, String senha) async {
    final dados = await _post('/auth/login', {'email': email, 'senha': senha});
    await _salvarSessao(dados['token'], dados['usuario']['nome']);
  }

  Future<void> cadastrar(String nome, String email, String senha) async {
    final dados = await _post(
        '/auth/register', {'nome': nome, 'email': email, 'senha': senha});
    await _salvarSessao(dados['token'], dados['usuario']['nome']);
  }

  // ---------- Cursos ----------

  Future<List<Curso>> listarCursos() async {
    final dados = await _get('/cursos') as List;
    return dados.map((c) => Curso.fromJson(c as Map<String, dynamic>)).toList();
  }

  Future<Curso> buscarCurso(int id) async {
    final dados = await _get('/cursos/$id');
    return Curso.fromJson(dados as Map<String, dynamic>);
  }

  Future<void> inscrever(int cursoId) => _post('/cursos/$cursoId/inscricao');

  // ---------- Progresso ----------

  Future<List<ProgressoCurso>> listarProgresso() async {
    final dados = await _get('/progresso') as List;
    return dados
        .map((p) => ProgressoCurso.fromJson(p as Map<String, dynamic>))
        .toList();
  }

  Future<void> concluirAula(int aulaId) =>
      _post('/progresso', {'aula_id': aulaId});
}

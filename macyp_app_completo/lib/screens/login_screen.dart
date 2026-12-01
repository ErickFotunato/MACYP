import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();

  bool _modoCadastro = false;
  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final email = _email.text.trim();
    final senha = _senha.text;
    final nome = _nome.text.trim();

    if (email.isEmpty || senha.isEmpty || (_modoCadastro && nome.isEmpty)) {
      setState(() => _erro = 'Preencha todos os campos.');
      return;
    }
    if (_modoCadastro && senha.length < 6) {
      setState(() => _erro = 'A senha precisa ter ao menos 6 caracteres.');
      return;
    }

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      if (_modoCadastro) {
        await ApiService.instance.cadastrar(nome, email, senha);
      } else {
        await ApiService.instance.login(email, senha);
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on ApiException catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Macyp',
                      style: tema.textTheme.displaySmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    _modoCadastro
                        ? 'Crie sua conta para começar a estudar.'
                        : 'Entre para continuar seus cursos.',
                    style: tema.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  if (_modoCadastro) ...[
                    TextField(
                      controller: _nome,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _senha,
                    obscureText: true,
                    onSubmitted: (_) => _enviar(),
                    decoration: const InputDecoration(
                      labelText: 'Senha',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_erro != null) ...[
                    const SizedBox(height: 12),
                    Text(_erro!, style: TextStyle(color: tema.colorScheme.error)),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _carregando ? null : _enviar,
                    child: _carregando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_modoCadastro ? 'Criar conta' : 'Entrar'),
                  ),
                  TextButton(
                    onPressed: _carregando
                        ? null
                        : () => setState(() {
                              _modoCadastro = !_modoCadastro;
                              _erro = null;
                            }),
                    child: Text(_modoCadastro
                        ? 'Já tenho conta'
                        : 'Não tenho conta. Quero me cadastrar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

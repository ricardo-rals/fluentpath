import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/servico_dados.dart';
import '../rotas.dart';

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final _usuario = TextEditingController();

  final _senha = TextEditingController();

  bool _senhaVisivel = false;

  bool _entrando = false;

  @override
  void dispose() {
    _usuario.dispose();

    _senha.dispose();

    super.dispose();
  }

  Future<void> _entrar() async {
    if (_entrando) {
      return;
    }

    final servico = context.read<ServicoDados>();

    final mensageiro = ScaffoldMessenger.of(context);

    final navegador = Navigator.of(context);

    setState(() => _entrando = true);

    String? aviso;

    try {
      if (!await servico.autenticar(_usuario.text.trim(), _senha.text)) {
        aviso = 'Usuário ou senha inválidos';
      }
    } catch (erro) {
      debugPrint('Falha no login: $erro');

      aviso = 'Não foi possível conectar ao servidor';
    }

    if (!mounted) return;

    setState(() => _entrando = false);

    if (aviso != null) {
      mensageiro
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(aviso)));

      return;
    }

    navegador.pushNamedAndRemoveUntil(Rotas.boasVindas, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Entrar')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(Icons.school_outlined,
              size: 72, color: tema.colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            'Área do aluno',
            style: tema.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _usuario,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Usuário',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _senha,
            obscureText: !_senhaVisivel,
            onSubmitted: (_) => _entrar(),
            decoration: InputDecoration(
              labelText: 'Senha',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _senhaVisivel ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () => setState(() => _senhaVisivel = !_senhaVisivel),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _entrando ? null : _entrar,
            child: const Text('Entrar'),
          ),
          const SizedBox(height: 16),
          Text(
            'Acesso de demonstração: aluno / 1234',
            style: tema.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

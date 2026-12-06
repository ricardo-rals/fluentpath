import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/servico_dados.dart';
import '../models/dica.dart';
import '../rotas.dart';
import '../widgets/botao_sair.dart';
import '../widgets/card_dica.dart';

class TelaDicas extends StatefulWidget {
  const TelaDicas({super.key});

  @override
  State<TelaDicas> createState() => _TelaDicasState();
}

// quantas dicas o app pede ao servico de cada vez
const tamanhoPaginaDicas = 4;

class _TelaDicasState extends State<TelaDicas> {
  final List<Dica> _dicas = [];

  bool _carregando = false;

  bool _temMais = true;

  bool _falhou = false;

  @override
  void initState() {
    super.initState();

    _carregarMais();
  }

  // lazy-loading: busca a proxima pagina quando o fim da lista aparece na tela
  Future<void> _carregarMais() async {
    if (_carregando || !_temMais || _falhou) {
      return;
    }

    _carregando = true;

    final servico = context.read<ServicoDados>();

    final ultimaDica = _dicas.isEmpty ? 0 : _dicas.last.id;

    try {
      final novas = await servico.carregarDicas(ultimaDica, tamanhoPaginaDicas);

      if (!mounted) return;

      setState(() {
        _dicas.addAll(novas);

        _temMais = novas.length == tamanhoPaginaDicas;
      });
    } catch (erro) {
      debugPrint('Falha ao carregar dicas: $erro');

      if (mounted) setState(() => _falhou = true);
    } finally {
      _carregando = false;
    }
  }

  void _tentarDeNovo() {
    setState(() => _falhou = false);

    _carregarMais();
  }

  Future<void> _recarregar() async {
    setState(() {
      _dicas.clear();

      _temMais = true;

      _falhou = false;
    });

    await _carregarMais();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dicas'),
        actions: const [_AcaoSessao()],
      ),
      body: _corpo(),
    );
  }

  Widget _corpo() {
    if (_dicas.isEmpty) {
      if (_falhou) {
        return _Aviso(
          icone: Icons.error_outline,
          texto: 'Não foi possível carregar as dicas',
          onTentarDeNovo: _tentarDeNovo,
        );
      }

      if (!_temMais) {
        return const _Aviso(
          icone: Icons.lightbulb_outline,
          texto: 'Nenhuma dica por aqui ainda',
        );
      }

      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _recarregar,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 10),
        itemCount: _dicas.length + (_temMais ? 1 : 0),
        itemBuilder: (context, i) {
          if (i == _dicas.length) {
            return _rodape();
          }

          return CardDica(
            dica: _dicas[i],
            onTap: () => Navigator.pushNamed(
              context,
              Rotas.detalheDica,
              arguments: _dicas[i],
            ),
          );
        },
      ),
    );
  }

  // ultimo item da lista: se ele foi construido, o usuario chegou ao fim
  Widget _rodape() {
    if (_falhou) {
      return Center(
        child: TextButton.icon(
          onPressed: _tentarDeNovo,
          icon: const Icon(Icons.refresh),
          label: const Text('Falha ao carregar. Tentar de novo'),
        ),
      );
    }

    _carregarMais();

    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _AcaoSessao extends StatelessWidget {
  const _AcaoSessao();

  @override
  Widget build(BuildContext context) {
    final servico = context.watch<ServicoDados>();

    if (servico.logado) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Olá, ${servico.usuario!.nome}'),
          IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: 'Início',
            onPressed: () => Navigator.popUntil(
              context,
              ModalRoute.withName(Rotas.boasVindas),
            ),
          ),
          const BotaoSair(),
        ],
      );
    }

    return IconButton(
      icon: const Icon(Icons.login),
      tooltip: 'Entrar',
      onPressed: () => Navigator.pushNamed(context, Rotas.login),
    );
  }
}

class _Aviso extends StatelessWidget {
  final IconData icone;

  final String texto;

  final VoidCallback? onTentarDeNovo;

  const _Aviso({required this.icone, required this.texto, this.onTentarDeNovo});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              texto,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (onTentarDeNovo != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onTentarDeNovo,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar de novo'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

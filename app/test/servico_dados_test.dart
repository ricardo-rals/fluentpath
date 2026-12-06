import 'package:flutter_test/flutter_test.dart';

import 'package:fluentpath/data/servico_dados.dart';
import 'package:fluentpath/models/aula.dart';
import 'package:fluentpath/models/contato.dart';
import 'package:fluentpath/models/usuario.dart';

import 'backend_falso.dart';

void main() {
  late BackendFalso backend;

  late ServicoDados servico;

  setUp(() {
    backend = BackendFalso();

    servico = ServicoDados(cliente: backend.cliente);
  });

  test('servico busca as dicas em paginas (lazy-loading)', () async {
    final primeira = await servico.carregarDicas(0, 4);

    expect(primeira, hasLength(4));

    expect(primeira.first.titulo, 'Verb To Be');

    final segunda = await servico.carregarDicas(primeira.last.id, 4);

    expect(segunda.map((dica) => dica.titulo),
        ['Preposições In, On e At', 'False Friends']);

    expect(backend.requisicoes, ['GET 6001/0/4', 'GET 6001/4/4']);
  });

  test('servico carrega os planos do back-end', () async {
    final planos = await servico.carregarPlanos();

    expect(planos.map((plano) => plano.nome),
        ['Essencial', 'Intensivo', 'Fluente']);

    expect(planos.where((plano) => plano.destaque), hasLength(1));
  });

  test('servico envia o contato para o back-end', () async {
    await servico.enviarContato(
      const Contato(
        nome: 'Maria',
        email: 'maria@email.com',
        telefone: '71999999999',
        plano: 'Intensivo',
      ),
    );

    expect(backend.contatos, hasLength(1));

    expect(backend.contatos.first['plano'], 'Intensivo');
  });

  test('servico guarda e limpa o usuario da sessao', () {
    expect(servico.logado, isFalse);

    servico.login(const Usuario(login: 'aluno', nome: 'Aluno'));

    expect(servico.usuario?.nome, 'Aluno');

    servico.logout();

    expect(servico.logado, isFalse);
  });

  test('servico aceita so a credencial aluno / 1234', () async {
    expect(await servico.autenticar('aluno', 'errada'), isFalse);

    expect(await servico.autenticar('outro', '1234'), isFalse);

    expect(servico.logado, isFalse);

    expect(await servico.autenticar('aluno', '1234'), isTrue);

    expect(servico.usuario?.nome, 'Aluno');

    expect(servico.usuario?.plano, 'Essencial');
  });

  test('servico agenda aula em ordem de data e confirma presenca', () async {
    await servico.autenticar('aluno', '1234');

    final antes = (await servico.carregarAulas()).length;

    await servico.agendarAula('Pronúncia', DateTime(2026, 10, 18, 9));

    final aulas = servico.aulas;

    expect(aulas.length, antes + 1);

    expect(aulas.first.titulo, 'Pronúncia');

    expect(aulas.first.status, StatusAula.agendada);

    await servico.confirmarPresenca(aulas.first);

    expect(servico.aulas.first.status, StatusAula.confirmada);

    expect(backend.aulas.last['status'], 'confirmada');
  });

  test('servico cancela aula: sai da lista, mas fica no banco', () async {
    await servico.autenticar('aluno', '1234');

    final aulas = await servico.carregarAulas();

    final cancelada = aulas.first;

    await servico.cancelarAula(cancelada);

    expect(servico.aulas, hasLength(aulas.length - 1));

    expect(servico.aulas, isNot(contains(cancelada)));

    // nada e apagado: a aula so muda de status
    expect(backend.aulas, hasLength(aulas.length));

    expect(backend.aulas.first['status'], 'cancelada');

    expect(backend.requisicoes.last, 'PUT 6003/aluno/${cancelada.id}/cancelar');
  });

  test('aulas ficam no back-end depois de sair e ao reabrir o app', () async {
    await servico.autenticar('aluno', '1234');

    await servico.agendarAula('Pronúncia', DateTime(2026, 10, 18, 9));

    await servico.cancelarAula(servico.aulas.last);

    servico.logout();

    expect(servico.aulas, isEmpty);

    final reaberto = ServicoDados(cliente: backend.cliente);

    await reaberto.autenticar('aluno', '1234');

    final aulas = await reaberto.carregarAulas();

    expect(aulas, hasLength(3));

    expect(aulas.first.titulo, 'Pronúncia');

    expect(aulas.any((aula) => aula.titulo.startsWith('Listening')), isFalse);
  });

  test('back-end fora do ar vira erro para a tela tratar', () async {
    backend.foraDoAr = true;

    expect(servico.carregarPlanos(), throwsA(isA<Exception>()));

    expect(servico.autenticar('aluno', '1234'), throwsA(isA<Exception>()));
  });
}

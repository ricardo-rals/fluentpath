import 'package:flutter_test/flutter_test.dart';

import 'package:fluentpath/models/aula.dart';
import 'package:fluentpath/models/dica.dart';
import 'package:fluentpath/models/plano.dart';
import 'package:fluentpath/models/usuario.dart';

void main() {
  test('Dica.fromJson le titulo e conteudo', () {
    final dica = Dica.fromJson({
      'id': 1,
      'titulo': 'Verb To Be',
      'conteudo': 'I am, you are, he is.',
    });

    expect(dica.id, 1);

    expect(dica.titulo, 'Verb To Be');

    expect(dica.conteudo, 'I am, you are, he is.');
  });

  test('Aula.fromJson le id, titulo, data e status', () {
    final aula = Aula.fromJson({
      'id': 7,
      'titulo': 'Conversacao',
      'data': '2026-10-20T14:00:00',
      'status': 'confirmada',
    });

    expect(aula.id, 7);

    expect(aula.titulo, 'Conversacao');

    expect(aula.data, DateTime(2026, 10, 20, 14));

    expect(aula.status, StatusAula.confirmada);
  });

  test('Usuario.fromJson le login, nome e plano', () {
    final usuario = Usuario.fromJson(
      {'login': 'aluno', 'nome': 'Aluno', 'plano': 'Essencial'},
    );

    expect(usuario.login, 'aluno');

    expect(usuario.nome, 'Aluno');

    expect(usuario.plano, 'Essencial');
  });

  test('Plano.fromJson le os campos e formata o preco', () {
    final plano = Plano.fromJson({
      'nome': 'Intensivo',
      'aulasPorSemana': 2,
      'preco': 259,
      'descricao': 'O mais escolhido',
      'destaque': true,
    });

    expect(plano.nome, 'Intensivo');

    expect(plano.aulasPorSemana, 2);

    expect(plano.destaque, isTrue);

    expect(plano.precoFormatado, r'R$ 259,00/mês');
  });
}

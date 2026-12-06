import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Back-end em memoria que responde como os servicos Flask de servicos/,
// para os testes rodarem sem Docker.
class BackendFalso {
  // "METODO porta/caminho" de cada requisicao recebida, em ordem
  final requisicoes = <String>[];

  // simula o back-end fora do ar
  bool foraDoAr = false;

  final dicas = <Map<String, dynamic>>[
    {
      'id': 1,
      'titulo': 'Verb To Be',
      'conteudo': 'O verbo **to be** significa __ser__ ou __estar__.',
    },
    {
      'id': 2,
      'titulo': 'Simple Past',
      'conteudo': 'O **Simple Past** fala de ações que __começaram e '
          'terminaram__ no passado.\n\n# Verbos irregulares\n'
          '- go → **went**\n- eat → **ate**',
    },
    {
      'id': 3,
      'titulo': 'Present Continuous',
      'conteudo': 'Ações de __agora__.'
    },
    {'id': 4, 'titulo': 'Artigos A e An', 'conteudo': '**A** e **an**.'},
    {'id': 5, 'titulo': 'Preposições In, On e At', 'conteudo': '**In**.'},
    {'id': 6, 'titulo': 'False Friends', 'conteudo': '**actually**.'},
  ];

  final planos = <Map<String, dynamic>>[
    {
      'id': 1,
      'nome': 'Essencial',
      'aulasPorSemana': 1,
      'preco': 149.0,
      'descricao': 'Para começar no seu ritmo',
      'destaque': false,
    },
    {
      'id': 2,
      'nome': 'Intensivo',
      'aulasPorSemana': 2,
      'preco': 259.0,
      'descricao': 'Mais prática para evoluir rápido',
      'destaque': true,
    },
    {
      'id': 3,
      'nome': 'Fluente',
      'aulasPorSemana': 3,
      'preco': 349.0,
      'descricao': 'Para acelerar a fluência',
      'destaque': false,
    },
  ];

  final aulas = <Map<String, dynamic>>[
    {
      'id': 1,
      'titulo': 'Conversação: apresentações pessoais',
      'data': '2026-10-20T14:00:00',
      'status': 'confirmada',
    },
    {
      'id': 2,
      'titulo': 'Gramática: Simple Past',
      'data': '2026-10-22T10:00:00',
      'status': 'agendada',
    },
    {
      'id': 3,
      'titulo': 'Listening: músicas em inglês',
      'data': '2026-10-27T16:30:00',
      'status': 'agendada',
    },
  ];

  final contatos = <Map<String, dynamic>>[];

  var _proximaAula = 4;

  late final http.Client cliente = MockClient(_responder);

  Future<http.Response> _responder(http.Request requisicao) async {
    final url = requisicao.url;

    requisicoes.add('${requisicao.method} ${url.port}${url.path}');

    if (foraDoAr) {
      throw http.ClientException('Connection refused', url);
    }

    final partes = url.pathSegments.where((p) => p.isNotEmpty).toList();

    switch ((url.port, requisicao.method)) {
      case (6001, 'GET'):
        final ultima = int.parse(partes[0]);

        return _json(dicas
            .where((dica) => dica['id'] > ultima)
            .take(int.parse(partes[1]))
            .toList());

      case (6002, 'GET'):
        return _json(planos);

      case (6003, 'GET'):
        return _json(
          aulas.where((aula) => aula['status'] != 'cancelada').toList()
            ..sort((a, b) => a['data'].compareTo(b['data'])),
        );

      case (6003, 'POST'):
        final corpo = jsonDecode(requisicao.body);

        final aula = {
          'id': _proximaAula++,
          'titulo': corpo['titulo'],
          'data': corpo['data'],
          'status': 'agendada',
        };

        aulas.add(aula);

        return _json(aula, 201);

      case (6003, 'PUT'):
        _aula(partes[1])['status'] =
            partes[2] == 'cancelar' ? 'cancelada' : 'confirmada';

        return _json({'situacao': 'ok'});

      case (6004, 'POST'):
        contatos.add(jsonDecode(requisicao.body));

        return _json({'id': contatos.length}, 201);

      case (6005, 'POST'):
        final corpo = jsonDecode(requisicao.body);

        if (corpo['login'] == 'aluno' && corpo['senha'] == '1234') {
          return _json(
              {'login': 'aluno', 'nome': 'Aluno', 'plano': 'Essencial'});
        }

        return _json({'erro': 'usuário ou senha inválidos'}, 401);
    }

    return _json({'erro': 'rota inexistente'}, 404);
  }

  Map<String, dynamic> _aula(String id) {
    return aulas.firstWhere((aula) => aula['id'] == int.parse(id));
  }

  http.Response _json(Object dados, [int status = 200]) {
    return http.Response.bytes(utf8.encode(jsonEncode(dados)), status);
  }
}

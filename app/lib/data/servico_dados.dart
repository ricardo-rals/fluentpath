// ignore_for_file: constant_identifier_names
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/aula.dart';
import '../models/contato.dart';
import '../models/dica.dart';
import '../models/plano.dart';
import '../models/usuario.dart';

// 10.0.2.2 e o "localhost" do PC visto de dentro do emulador Android.
// Em outro aparelho: flutter run --dart-define=URL_SERVICOS=http://<ip-do-pc>
const URL_SERVICOS =
    String.fromEnvironment('URL_SERVICOS', defaultValue: 'http://10.0.2.2');

const URL_DICAS = '$URL_SERVICOS:6001';
const URL_PLANOS = '$URL_SERVICOS:6002';
const URL_AULAS = '$URL_SERVICOS:6003';
const URL_CONTATOS = '$URL_SERVICOS:6004';
const URL_USUARIOS = '$URL_SERVICOS:6005';

class ServicoDados extends ChangeNotifier {
  ServicoDados({http.Client? cliente}) : _http = cliente ?? http.Client();

  final http.Client _http;

  Usuario? _usuario;

  Usuario? get usuario => _usuario;

  bool get logado => _usuario != null;

  List<Aula>? _aulas;

  List<Aula> get aulas => List.unmodifiable(_aulas ?? []);

  // lazy-loading: pede so a pagina depois da ultima dica que a tela ja tem
  Future<List<Dica>> carregarDicas(int ultimaDica, int tamanhoPagina) async {
    final lista = await _enviar(
      _http.get(Uri.parse('$URL_DICAS/$ultimaDica/$tamanhoPagina')),
    ) as List;

    return lista.map((json) => Dica.fromJson(json)).toList();
  }

  Future<List<Plano>> carregarPlanos() async {
    final lista = await _enviar(_http.get(Uri.parse('$URL_PLANOS/'))) as List;

    return lista.map((json) => Plano.fromJson(json)).toList();
  }

  Future<void> enviarContato(Contato contato) async {
    await _enviar(_http.post(
      Uri.parse('$URL_CONTATOS/'),
      headers: _json,
      body: jsonEncode(contato.toJson()),
    ));
  }

  Future<List<Aula>> carregarAulas() async {
    if (_aulas == null) {
      final lista = await _enviar(
        _http.get(Uri.parse('$URL_AULAS/${_usuario!.login}')),
      ) as List;

      _aulas = lista.map((json) => Aula.fromJson(json)).toList();
    }

    return aulas;
  }

  Future<void> agendarAula(String titulo, DateTime data) async {
    await carregarAulas();

    final criada = await _enviar(_http.post(
      Uri.parse('$URL_AULAS/${_usuario!.login}'),
      headers: _json,
      body: jsonEncode({'titulo': titulo, 'data': data.toIso8601String()}),
    ));

    _aulas!
      ..add(Aula.fromJson(criada))
      ..sort((a, b) => a.data.compareTo(b.data));

    notifyListeners();
  }

  Future<void> confirmarPresenca(Aula aula) async {
    await _enviar(
      _http
          .put(Uri.parse('$URL_AULAS/${_usuario!.login}/${aula.id}/confirmar')),
    );

    aula.status = StatusAula.confirmada;

    notifyListeners();
  }

  // o back-end so marca a aula como cancelada; ela sai da lista do aluno
  Future<void> cancelarAula(Aula aula) async {
    await _enviar(
      _http.put(Uri.parse('$URL_AULAS/${_usuario!.login}/${aula.id}/cancelar')),
    );

    _aulas!.remove(aula);

    notifyListeners();
  }

  // true se o login deu certo, false se usuario ou senha estao errados.
  // Falha de rede ou do servidor sobe como excecao, para a tela avisar.
  Future<bool> autenticar(String usuario, String senha) async {
    final resposta = await _http
        .post(
          Uri.parse('$URL_USUARIOS/login'),
          headers: _json,
          body: jsonEncode({'login': usuario, 'senha': senha}),
        )
        .timeout(_tempoLimite);

    if (resposta.statusCode == 401) {
      return false;
    }

    login(Usuario.fromJson(_ler(resposta)));

    return true;
  }

  void login(Usuario usuario) {
    _usuario = usuario;

    _aulas = null;

    notifyListeners();
  }

  void logout() {
    _usuario = null;

    _aulas = null;

    notifyListeners();
  }

  static const _json = {'Content-Type': 'application/json'};

  static const _tempoLimite = Duration(seconds: 10);

  Future<dynamic> _enviar(Future<http.Response> requisicao) async {
    return _ler(await requisicao.timeout(_tempoLimite));
  }

  dynamic _ler(http.Response resposta) {
    if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
      throw http.ClientException(
        'Servidor respondeu ${resposta.statusCode}',
        resposta.request?.url,
      );
    }

    return jsonDecode(utf8.decode(resposta.bodyBytes));
  }
}

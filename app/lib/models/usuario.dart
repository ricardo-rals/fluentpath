class Usuario {
  final String login;

  final String nome;

  final String? plano;

  const Usuario({required this.login, required this.nome, this.plano});

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      login: json['login'] as String,
      nome: json['nome'] as String,
      plano: json['plano'] as String?,
    );
  }
}

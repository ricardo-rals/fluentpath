class Dica {
  final int id;

  final String titulo;

  final String conteudo;

  const Dica({required this.id, required this.titulo, required this.conteudo});

  factory Dica.fromJson(Map<String, dynamic> json) {
    return Dica(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      conteudo: json['conteudo'] as String,
    );
  }
}

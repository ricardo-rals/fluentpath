enum StatusAula { agendada, confirmada }

class Aula {
  final int id;

  final String titulo;

  final DateTime data;

  StatusAula status;

  Aula({
    required this.id,
    required this.titulo,
    required this.data,
    this.status = StatusAula.agendada,
  });

  factory Aula.fromJson(Map<String, dynamic> json) {
    return Aula(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      data: DateTime.parse(json['data'] as String),
      status: StatusAula.values.byName(json['status'] as String),
    );
  }
}

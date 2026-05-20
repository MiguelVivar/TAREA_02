// Modelo de datos para un docente. Solo define la estructura y el parseo JSON.
class Docente {
  final String id;
  final String nombre;
  final String curso;
  final String correo;
  final String horario;
  final String aula;

  const Docente({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.correo,
    required this.horario,
    required this.aula,
  });

  Map<String, String> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'curso': curso,
      'correo': correo,
      'horario': horario,
      'aula': aula,
    };
  }

  factory Docente.fromJson(Map<String, dynamic> json) {
    return Docente(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      curso: json['curso'] as String,
      correo: json['correo'] as String,
      horario: json['horario'] as String,
      aula: json['aula'] as String,
    );
  }
}

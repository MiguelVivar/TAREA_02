import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/docente.dart';

// Controlador principal. Gestiona el almacenamiento, las validaciones y la lógica de negocio.
class DocenteController {
  static const String _claveAlmacenamiento = 'docentes_lista';
  final Uuid _uuid = const Uuid();

  // Recupera todos los docentes almacenados localmente.
  Future<List<Docente>> obtenerDocentes() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? docentesJson = prefs.getString(_claveAlmacenamiento);

    if (docentesJson == null) return [];

    final List<dynamic> listaDecodificada =
        jsonDecode(docentesJson) as List<dynamic>;

    return listaDecodificada
        .map((item) => Docente.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // Persiste la lista completa de docentes en el almacenamiento local.
  Future<void> _guardarDocentes(List<Docente> docentes) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String docentesJson = jsonEncode(
      docentes.map((Docente d) => d.toJson()).toList(),
    );
    await prefs.setString(_claveAlmacenamiento, docentesJson);
  }

  // Valida el formulario de registro. Retorna un mensaje de error o null si todo es válido.
  String? validarFormulario({
    required String nombre,
    required String curso,
    required String correo,
    required String horario,
    required String aula,
  }) {
    if (nombre.trim().isEmpty) return 'El nombre no puede estar vacío.';
    if (curso.trim().isEmpty) return 'El curso no puede estar vacío.';
    if (correo.trim().isEmpty) return 'El correo no puede estar vacío.';
    if (!_esCorreoValido(correo.trim())) {
      return 'El formato del correo electrónico no es válido.';
    }
    if (horario.trim().isEmpty) return 'El horario no puede estar vacío.';
    if (aula.trim().isEmpty) return 'El aula no puede estar vacía.';
    return null;
  }

  bool _esCorreoValido(String correo) {
    final RegExp regexCorreo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regexCorreo.hasMatch(correo);
  }

  // Valida, crea y persiste un nuevo docente. Retorna el mensaje de error o null si tuvo éxito.
  Future<String?> registrarDocente({
    required String nombre,
    required String curso,
    required String correo,
    required String horario,
    required String aula,
  }) async {
    final String? error = validarFormulario(
      nombre: nombre,
      curso: curso,
      correo: correo,
      horario: horario,
      aula: aula,
    );

    if (error != null) return error;

    final List<Docente> docentes = await obtenerDocentes();

    final Docente nuevoDocente = Docente(
      id: _uuid.v4(),
      nombre: nombre.trim(),
      curso: curso.trim(),
      correo: correo.trim(),
      horario: horario.trim(),
      aula: aula.trim(),
    );

    docentes.add(nuevoDocente);
    await _guardarDocentes(docentes);
    return null;
  }

  // Retorna el total de docentes registrados.
  Future<int> contarDocentes() async {
    final List<Docente> docentes = await obtenerDocentes();
    return docentes.length;
  }
}

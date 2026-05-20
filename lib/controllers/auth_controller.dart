// Controlador de autenticación. Valida las credenciales del docente.
class AuthController {
  static const String _codigoValido = '23350004';
  static const String _contrasenaValida = '71717346';

  bool validarCredenciales({
    required String codigoDocente,
    required String contrasena,
  }) {
    return codigoDocente == _codigoValido && contrasena == _contrasenaValida;
  }
}

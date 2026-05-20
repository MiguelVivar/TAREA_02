import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/auth_controller.dart';
import 'main_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthController _authController = AuthController();
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();

  bool _contrasenaVisible = false;
  bool _cargando = false;

  @override
  void dispose() {
    _codigoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    FocusScope.of(context).unfocus();

    final String codigo = _codigoController.text.trim();
    final String contrasena = _contrasenaController.text.trim();

    if (codigo.isEmpty || contrasena.isEmpty) {
      _mostrarError('Completa todos los campos para continuar.');
      return;
    }

    setState(() => _cargando = true);

    await Future<void>.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    final bool esValido = _authController.validarCredenciales(
      codigoDocente: codigo,
      contrasena: contrasena,
    );

    setState(() => _cargando = false);

    if (esValido) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const MainView()),
      );
    } else {
      _mostrarError('Código o contraseña incorrectos. Verifica tus datos.');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(mensaje)),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final TextTheme textos = Theme.of(context).textTheme;
    final double altoPantalla = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: colores.surface,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Stack(
          children: <Widget>[
            // Fondo del encabezado: cubre el 44% superior de la pantalla
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: altoPantalla * 0.44,
              child: Container(
                decoration: BoxDecoration(
                  color: colores.primary,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
              ),
            ),

            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: <Widget>[
                    const SizedBox(height: 32),

                    // Ícono con círculo decorativo
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: colores.onPrimary.withAlpha(30),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colores.onPrimary.withAlpha(80),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.school,
                        size: 42,
                        color: colores.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'AGENDA DE DOCENTES',
                      style: textos.titleMedium?.copyWith(
                        color: colores.onPrimary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Facultad de Ingeniería de Sistemas',
                      style: textos.bodyMedium?.copyWith(
                        color: colores.onPrimary.withAlpha(200),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 32),

                    // Tarjeta del formulario
                    Card(
                      elevation: 8,
                      shadowColor: colores.primary.withAlpha(60),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'Iniciar Sesión',
                              style: textos.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colores.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ingresa con tu código de docente.',
                              style: textos.bodySmall?.copyWith(
                                color: colores.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 24),

                            TextField(
                              controller: _codigoController,
                              keyboardType: TextInputType.number,
                              maxLength: 8,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                labelText: 'Código de docente',
                                hintText: 'Ej: 23350004',
                                prefixIcon: Icon(
                                  Icons.badge_outlined,
                                  color: colores.primary,
                                ),
                                counterText: '',
                              ),
                            ),
                            const SizedBox(height: 16),

                            TextField(
                              controller: _contrasenaController,
                              obscureText: !_contrasenaVisible,
                              keyboardType: TextInputType.number,
                              maxLength: 8,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              onSubmitted: (_) => _iniciarSesion(),
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                hintText: '8 dígitos numéricos',
                                prefixIcon: Icon(
                                  Icons.lock_outline,
                                  color: colores.primary,
                                ),
                                counterText: '',
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _contrasenaVisible
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: colores.onSurfaceVariant,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _contrasenaVisible = !_contrasenaVisible;
                                    });
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),

                            ElevatedButton(
                              onPressed: _cargando ? null : _iniciarSesion,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colores.primary,
                                foregroundColor: colores.onPrimary,
                                minimumSize: const Size.fromHeight(50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child: _cargando
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Icon(Icons.login, size: 20),
                                        SizedBox(width: 8),
                                        Text(
                                          'INGRESAR AL SISTEMA',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Tarjeta de credenciales de prueba
                    Container(
                      decoration: BoxDecoration(
                        color: colores.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colores.secondary.withAlpha(80),
                        ),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.info_outline,
                            size: 18,
                            color: colores.onSecondaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Credenciales de prueba',
                                  style: textos.labelMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colores.onSecondaryContainer,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Código: 23350004   Contraseña: 71717346',
                                  style: textos.bodySmall?.copyWith(
                                    color: colores.onSecondaryContainer,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

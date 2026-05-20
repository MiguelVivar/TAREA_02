import 'package:flutter/material.dart';

import '../controllers/docente_controller.dart';

class RegistroView extends StatefulWidget {
  final VoidCallback alRegistrar;

  const RegistroView({super.key, required this.alRegistrar});

  @override
  State<RegistroView> createState() => _RegistroViewState();
}

class _RegistroViewState extends State<RegistroView> {
  final DocenteController _docenteController = DocenteController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _cursoController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _aulaController = TextEditingController();

  // El horario se construye desde el selector, no desde un campo de texto libre.
  String? _horarioSeleccionado;
  bool _horarioConError = false;
  bool _guardando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _cursoController.dispose();
    _correoController.dispose();
    _aulaController.dispose();
    super.dispose();
  }

  void _limpiarFormulario() {
    _formKey.currentState?.reset();
    _nombreController.clear();
    _cursoController.clear();
    _correoController.clear();
    _aulaController.clear();
    setState(() {
      _horarioSeleccionado = null;
      _horarioConError = false;
    });
  }

  Future<void> _abrirSelectorHorario() async {
    final String? resultado = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _SeleccionHorarioSheet(),
    );

    if (resultado != null) {
      setState(() {
        _horarioSeleccionado = resultado;
        _horarioConError = false;
      });
    }
  }

  Future<void> _registrarDocente() async {
    final bool formularioValido = _formKey.currentState!.validate();
    final bool horarioValido = _horarioSeleccionado != null;

    if (!horarioValido) setState(() => _horarioConError = true);
    if (!formularioValido || !horarioValido) return;

    setState(() => _guardando = true);

    final String? error = await _docenteController.registrarDocente(
      nombre: _nombreController.text,
      curso: _cursoController.text,
      correo: _correoController.text,
      horario: _horarioSeleccionado!,
      aula: _aulaController.text,
    );

    if (!mounted) return;
    setState(() => _guardando = false);

    if (error != null) {
      _mostrarSnackbar(error, esError: true);
    } else {
      _limpiarFormulario();
      widget.alRegistrar();
      _mostrarSnackbar('Docente registrado exitosamente.', esError: false);
    }
  }

  void _mostrarSnackbar(String mensaje, {required bool esError}) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            Icon(
              esError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(mensaje)),
          ],
        ),
        backgroundColor: esError ? colores.error : colores.primary,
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

    return Scaffold(
      backgroundColor: colores.surface,
      appBar: AppBar(
        title: const Text('Registrar Docente'),
        backgroundColor: colores.primary,
        foregroundColor: colores.onPrimary,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Banner con instrucción
            Container(
              color: colores.primaryContainer,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(
                children: <Widget>[
                  Icon(Icons.edit_note, color: colores.onPrimaryContainer),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Completa todos los campos marcados para registrar el docente.',
                      style: textos.bodySmall?.copyWith(
                        color: colores.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Sección 1: Identificación
                    _EtiquetaSeccion(
                      icono: Icons.person_outline_rounded,
                      titulo: 'Identificación',
                    ),
                    const SizedBox(height: 12),

                    _CampoTexto(
                      controller: _nombreController,
                      etiqueta: 'Nombre completo',
                      icono: Icons.person_outline_rounded,
                      accionTeclado: TextInputAction.next,
                      validador: (String? v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'El nombre no puede estar vacío.'
                              : null,
                    ),
                    const SizedBox(height: 14),
                    _CampoTexto(
                      controller: _cursoController,
                      etiqueta: 'Curso',
                      icono: Icons.menu_book_outlined,
                      accionTeclado: TextInputAction.next,
                      validador: (String? v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'El curso no puede estar vacío.'
                              : null,
                    ),

                    const SizedBox(height: 22),
                    const Divider(),
                    const SizedBox(height: 10),

                    // Sección 2: Contacto
                    _EtiquetaSeccion(
                      icono: Icons.email_outlined,
                      titulo: 'Contacto',
                    ),
                    const SizedBox(height: 12),

                    _CampoTexto(
                      controller: _correoController,
                      etiqueta: 'Correo electrónico',
                      icono: Icons.email_outlined,
                      tipoTeclado: TextInputType.emailAddress,
                      accionTeclado: TextInputAction.next,
                      validador: (String? v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'El correo no puede estar vacío.';
                        }
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(v.trim())) {
                          return 'El formato del correo electrónico no es válido.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 22),
                    const Divider(),
                    const SizedBox(height: 10),

                    // Sección 3: Horario
                    _EtiquetaSeccion(
                      icono: Icons.schedule_outlined,
                      titulo: 'Horario',
                    ),
                    const SizedBox(height: 12),

                    _SelectorHorarioField(
                      horarioSeleccionado: _horarioSeleccionado,
                      conError: _horarioConError,
                      alTocar: _abrirSelectorHorario,
                    ),

                    const SizedBox(height: 22),
                    const Divider(),
                    const SizedBox(height: 10),

                    // Sección 4: Ubicación
                    _EtiquetaSeccion(
                      icono: Icons.meeting_room_outlined,
                      titulo: 'Ubicación',
                    ),
                    const SizedBox(height: 12),

                    _CampoTexto(
                      controller: _aulaController,
                      etiqueta: 'Aula',
                      icono: Icons.meeting_room_outlined,
                      accionTeclado: TextInputAction.done,
                      alTerminar: (_) => _registrarDocente(),
                      validador: (String? v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'El aula no puede estar vacía.'
                              : null,
                    ),

                    const SizedBox(height: 28),

                    // Botón principal de guardado
                    ElevatedButton(
                      onPressed: _guardando ? null : _registrarDocente,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colores.primary,
                        foregroundColor: colores.onPrimary,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: _guardando
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(Icons.save_outlined, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'GUARDAR DOCENTE',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 10),

                    // Botón secundario para limpiar
                    OutlinedButton.icon(
                      onPressed: _guardando ? null : _limpiarFormulario,
                      icon: const Icon(Icons.clear_all),
                      label: const Text('Limpiar formulario'),
                    ),

                    const SizedBox(height: 20),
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

class _EtiquetaSeccion extends StatelessWidget {
  final IconData icono;
  final String titulo;

  const _EtiquetaSeccion({required this.icono, required this.titulo});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final TextTheme textos = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Icon(icono, size: 18, color: colores.primary),
        const SizedBox(width: 8),
        Text(
          titulo,
          style: textos.labelLarge?.copyWith(
            color: colores.primary,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}

// ─── Campo visual que muestra el horario seleccionado y abre el selector. ──────

class _SelectorHorarioField extends StatelessWidget {
  final String? horarioSeleccionado;
  final bool conError;
  final VoidCallback alTocar;

  const _SelectorHorarioField({
    required this.horarioSeleccionado,
    required this.conError,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final TextTheme textos = Theme.of(context).textTheme;
    final Color colorBorde =
        conError ? colores.error : Colors.grey.shade400;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: colores.surfaceContainerHighest,
              border: Border.all(color: colorBorde),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.schedule_outlined,
                  size: 22,
                  color: conError ? colores.error : colores.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Horario',
                        style: textos.bodySmall?.copyWith(
                          color: conError ? colores.error : colores.onSurfaceVariant,
                        ),
                      ),
                      if (horarioSeleccionado != null) ...[
                        const SizedBox(height: 3),
                        // Muestra cada sesión en su propia línea para mejor legibilidad.
                        ...horarioSeleccionado!.split(' | ').map(
                              (String linea) => Text(
                                linea,
                                style: textos.bodyMedium
                                    ?.copyWith(color: colores.onSurface),
                              ),
                            ),
                      ] else
                        Text(
                          'Toque para seleccionar',
                          style: textos.bodyMedium
                              ?.copyWith(color: colores.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                Icon(
                  Icons.edit_calendar_outlined,
                  size: 20,
                  color: colores.primary,
                ),
              ],
            ),
          ),
        ),
        if (conError)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: Text(
              'Debe seleccionar el horario.',
              style: textos.bodySmall?.copyWith(color: colores.error),
            ),
          ),
      ],
    );
  }
}

// ─── Modal bottom sheet con selectores de día y hora para Teoría y Práctica. ──

class _SeleccionHorarioSheet extends StatefulWidget {
  const _SeleccionHorarioSheet();

  @override
  State<_SeleccionHorarioSheet> createState() => _SeleccionHorarioSheetState();
}

class _SeleccionHorarioSheetState extends State<_SeleccionHorarioSheet> {
  static const List<String> _dias = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];

  String _diaTeoria = 'Lun';
  TimeOfDay _inicioTeoria = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _finTeoria = const TimeOfDay(hour: 10, minute: 0);

  String _diaPractica = 'Mié';
  TimeOfDay _inicioPractica = const TimeOfDay(hour: 14, minute: 0);
  TimeOfDay _finPractica = const TimeOfDay(hour: 16, minute: 0);

  String? _mensajeError;

  String _formatHora(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  bool _esPosterior(TimeOfDay inicio, TimeOfDay fin) {
    return fin.hour > inicio.hour ||
        (fin.hour == inicio.hour && fin.minute > inicio.minute);
  }

  Future<void> _seleccionarHora({
    required TimeOfDay horaActual,
    required void Function(TimeOfDay) alSeleccionar,
  }) async {
    final TimeOfDay? seleccionada = await showTimePicker(
      context: context,
      initialTime: horaActual,
      // Forzar formato 24 horas para horarios académicos.
      builder: (BuildContext ctx, Widget? child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (seleccionada != null && mounted) {
      setState(() {
        alSeleccionar(seleccionada);
        _mensajeError = null;
      });
    }
  }

  void _confirmar() {
    if (!_esPosterior(_inicioTeoria, _finTeoria)) {
      setState(() => _mensajeError =
          'La hora de fin de Teoría debe ser posterior a la de inicio.');
      return;
    }
    if (!_esPosterior(_inicioPractica, _finPractica)) {
      setState(() => _mensajeError =
          'La hora de fin de Práctica debe ser posterior a la de inicio.');
      return;
    }

    final String resultado =
        'Teoría: $_diaTeoria ${_formatHora(_inicioTeoria)}–${_formatHora(_finTeoria)} | '
        'Práctica: $_diaPractica ${_formatHora(_inicioPractica)}–${_formatHora(_finPractica)}';

    Navigator.pop(context, resultado);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final TextTheme textos = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Indicador de arrastre.
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colores.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Seleccionar horario',
            style: textos.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // ── Sección Teoría ──
          _SeccionHorario(
            titulo: 'Teoría',
            icono: Icons.school_outlined,
            dias: _dias,
            diaSeleccionado: _diaTeoria,
            horaInicio: _inicioTeoria,
            horaFin: _finTeoria,
            alCambiarDia: (String d) => setState(() {
              _diaTeoria = d;
              _mensajeError = null;
            }),
            alSeleccionarInicio: () => _seleccionarHora(
              horaActual: _inicioTeoria,
              alSeleccionar: (TimeOfDay t) => _inicioTeoria = t,
            ),
            alSeleccionarFin: () => _seleccionarHora(
              horaActual: _finTeoria,
              alSeleccionar: (TimeOfDay t) => _finTeoria = t,
            ),
            formatHora: _formatHora,
          ),

          const SizedBox(height: 16),

          // ── Sección Práctica ──
          _SeccionHorario(
            titulo: 'Práctica',
            icono: Icons.computer_outlined,
            dias: _dias,
            diaSeleccionado: _diaPractica,
            horaInicio: _inicioPractica,
            horaFin: _finPractica,
            alCambiarDia: (String d) => setState(() {
              _diaPractica = d;
              _mensajeError = null;
            }),
            alSeleccionarInicio: () => _seleccionarHora(
              horaActual: _inicioPractica,
              alSeleccionar: (TimeOfDay t) => _inicioPractica = t,
            ),
            alSeleccionarFin: () => _seleccionarHora(
              horaActual: _finPractica,
              alSeleccionar: (TimeOfDay t) => _finPractica = t,
            ),
            formatHora: _formatHora,
          ),

          // Mensaje de error de validación de horas.
          if (_mensajeError != null) ...[
            const SizedBox(height: 12),
            Text(
              _mensajeError!,
              style: textos.bodySmall?.copyWith(color: colores.error),
              textAlign: TextAlign.center,
            ),
          ],

          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _confirmar,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Confirmar horario'),
          ),
        ],
      ),
    );
  }
}

// ─── Tarjeta de una sesión (Teoría o Práctica) dentro del bottom sheet. ────────

class _SeccionHorario extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final List<String> dias;
  final String diaSeleccionado;
  final TimeOfDay horaInicio;
  final TimeOfDay horaFin;
  final void Function(String) alCambiarDia;
  final VoidCallback alSeleccionarInicio;
  final VoidCallback alSeleccionarFin;
  final String Function(TimeOfDay) formatHora;

  const _SeccionHorario({
    required this.titulo,
    required this.icono,
    required this.dias,
    required this.diaSeleccionado,
    required this.horaInicio,
    required this.horaFin,
    required this.alCambiarDia,
    required this.alSeleccionarInicio,
    required this.alSeleccionarFin,
    required this.formatHora,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final TextTheme textos = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      color: colores.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título de la sesión.
            Row(
              children: [
                Icon(icono, size: 18, color: colores.primary),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: textos.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colores.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Selector de día con chips.
            Text(
              'Día de la semana',
              style: textos.labelSmall?.copyWith(
                color: colores.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: dias.map((String dia) {
                final bool seleccionado = dia == diaSeleccionado;
                return ChoiceChip(
                  label: Text(dia),
                  selected: seleccionado,
                  onSelected: (_) => alCambiarDia(dia),
                  labelStyle: textos.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: seleccionado
                        ? colores.onSecondaryContainer
                        : colores.onSurfaceVariant,
                  ),
                  selectedColor: colores.secondaryContainer,
                  backgroundColor: colores.surfaceContainerHigh,
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Selectores de hora de inicio y fin.
            Text(
              'Hora',
              style: textos.labelSmall?.copyWith(
                color: colores.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: alSeleccionarInicio,
                    icon: const Icon(Icons.login_rounded, size: 16),
                    label: Text(
                      formatHora(horaInicio),
                      style: textos.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.arrow_forward_rounded,
                      size: 16, color: colores.onSurfaceVariant),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: alSeleccionarFin,
                    icon: const Icon(Icons.logout_rounded, size: 16),
                    label: Text(
                      formatHora(horaFin),
                      style: textos.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Widget auxiliar reutilizable para campos de texto del formulario. ──────────

class _CampoTexto extends StatelessWidget {
  final TextEditingController controller;
  final String etiqueta;
  final IconData icono;
  final TextInputType tipoTeclado;
  final TextInputAction accionTeclado;
  final String? Function(String?) validador;
  final void Function(String)? alTerminar;

  const _CampoTexto({
    required this.controller,
    required this.etiqueta,
    required this.icono,
    required this.accionTeclado,
    required this.validador,
    this.tipoTeclado = TextInputType.text,
    this.alTerminar,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: tipoTeclado,
      textInputAction: accionTeclado,
      onFieldSubmitted: alTerminar,
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixIcon: Icon(icono),
      ),
      validator: validador,
    );
  }
}

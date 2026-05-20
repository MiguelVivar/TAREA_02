import 'package:flutter/material.dart';

import '../controllers/docente_controller.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final DocenteController _docenteController = DocenteController();

  int _totalDocentes = 0;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarResumen();
  }

  Future<void> _cargarResumen() async {
    setState(() => _cargando = true);
    final int total = await _docenteController.contarDocentes();
    if (!mounted) return;
    setState(() {
      _totalDocentes = total;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final TextTheme textos = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colores.surface,
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargarResumen,
              child: CustomScrollView(
                slivers: <Widget>[
                  // AppBar expandible con saludo al docente
                  SliverAppBar(
                    expandedHeight: 180,
                    floating: false,
                    pinned: true,
                    backgroundColor: colores.primary,
                    foregroundColor: colores.onPrimary,
                    actions: <Widget>[
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _cargarResumen,
                        tooltip: 'Actualizar',
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      titlePadding: const EdgeInsets.fromLTRB(16, 0, 0, 14),
                      title: Text(
                        'Panel de Inicio',
                        style: textos.titleMedium?.copyWith(
                          color: colores.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      background: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 60, 16, 48),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.waving_hand,
                                  color: colores.onPrimary.withAlpha(200),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Bienvenido,',
                                  style: textos.bodyMedium?.copyWith(
                                    color: colores.onPrimary.withAlpha(200),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'Bienvenido Docente',
                              style: textos.headlineSmall?.copyWith(
                                color: colores.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate(<Widget>[
                        // Tarjetas de estadísticas
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _TarjetaEstadistica(
                                valor: _totalDocentes.toString(),
                                etiqueta: 'Registrados',
                                icono: Icons.people_rounded,
                                colorFondo: colores.primaryContainer,
                                colorIcono: colores.primary,
                                colorTexto: colores.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _TarjetaEstadistica(
                                valor: _totalDocentes > 0 ? 'Activo' : 'Vacío',
                                etiqueta: 'Estado sistema',
                                icono: Icons.monitor_heart_outlined,
                                colorFondo: colores.secondaryContainer,
                                colorIcono: colores.secondary,
                                colorTexto: colores.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Consejo de uso
                        Card(
                          color: colores.secondaryContainer,
                          elevation: 0,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.lightbulb_outline,
                                  color: colores.onSecondaryContainer,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Desliza hacia abajo para actualizar el resumen en cualquier momento.',
                                    style: textos.bodySmall?.copyWith(
                                      color: colores.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _TarjetaEstadistica extends StatelessWidget {
  final String valor;
  final String etiqueta;
  final IconData icono;
  final Color colorFondo;
  final Color colorIcono;
  final Color colorTexto;

  const _TarjetaEstadistica({
    required this.valor,
    required this.etiqueta,
    required this.icono,
    required this.colorFondo,
    required this.colorIcono,
    required this.colorTexto,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textos = Theme.of(context).textTheme;

    return Card(
      color: colorFondo,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icono, color: colorIcono, size: 24),
            const SizedBox(height: 8),
            Text(
              valor,
              style: textos.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorTexto,
              ),
            ),
            Text(
              etiqueta,
              style: textos.bodySmall?.copyWith(color: colorTexto),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

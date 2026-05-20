import 'package:flutter/material.dart';

import '../controllers/docente_controller.dart';
import '../models/docente.dart';
import 'detalle_view.dart';

class ListaView extends StatefulWidget {
  const ListaView({super.key});

  @override
  State<ListaView> createState() => _ListaViewState();
}

class _ListaViewState extends State<ListaView> {
  final DocenteController _docenteController = DocenteController();

  List<Docente> _docentes = <Docente>[];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarDocentes();
  }

  Future<void> _cargarDocentes() async {
    setState(() => _cargando = true);
    final List<Docente> resultado = await _docenteController.obtenerDocentes();
    if (!mounted) return;
    setState(() {
      _docentes = resultado;
      _cargando = false;
    });
  }

  Future<void> _abrirDetalle(Docente docente) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DetalleView(docente: docente),
      ),
    );
    _cargarDocentes();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final TextTheme textos = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colores.surface,
      appBar: AppBar(
        title: Text(
          _cargando
              ? 'Docentes'
              : 'Docentes (${_docentes.length})',
        ),
        backgroundColor: colores.primary,
        foregroundColor: colores.onPrimary,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarDocentes,
            tooltip: 'Actualizar',
          ),
        ],
      ),

      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _docentes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.people_outline_rounded,
                        size: 72,
                        color: colores.onSurfaceVariant.withAlpha(120),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No hay docentes registrados.',
                        style: textos.bodyLarge?.copyWith(
                          color: colores.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ve a "Registro" para agregar uno.',
                        style: textos.bodyMedium?.copyWith(
                          color: colores.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _cargarDocentes,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
                    itemCount: _docentes.length,
                    itemBuilder: (BuildContext context, int indice) {
                      final Docente docente = _docentes[indice];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          elevation: 2,
                          child: InkWell(
                            onTap: () => _abrirDetalle(docente),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: <Widget>[
                                  // Indicador visual con ícono de docente
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: colores.primaryContainer,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.person_rounded,
                                      color: colores.primary,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // Datos del docente
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          docente.nombre,
                                          style: textos.bodyLarge?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: colores.onSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: <Widget>[
                                            Icon(
                                              Icons.menu_book_outlined,
                                              size: 13,
                                              color: colores.onSurfaceVariant,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                docente.curso,
                                                style: textos.bodySmall
                                                    ?.copyWith(
                                                  color:
                                                      colores.onSurfaceVariant,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Row(
                                          children: <Widget>[
                                            Icon(
                                              Icons.meeting_room_outlined,
                                              size: 12,
                                              color: colores.onSurfaceVariant,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Aula ${docente.aula}',
                                              style: textos.bodySmall?.copyWith(
                                                color: colores.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  Icon(
                                    Icons.chevron_right,
                                    color: colores.onSurfaceVariant,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

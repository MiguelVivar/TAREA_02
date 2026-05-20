import 'package:flutter/material.dart';

import '../models/docente.dart';

class DetalleView extends StatelessWidget {
  final Docente docente;

  const DetalleView({super.key, required this.docente});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final TextTheme textos = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colores.surface,
      body: CustomScrollView(
        slivers: <Widget>[
          // AppBar expandible con color del contenedor primario
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: colores.primaryContainer,
            foregroundColor: colores.onPrimaryContainer,
            iconTheme: IconThemeData(color: colores.onPrimaryContainer),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              title: Text(
                'Detalle del Docente',
                style: textos.titleMedium?.copyWith(
                  color: colores.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Padding(
                padding: const EdgeInsets.fromLTRB(16, 60, 16, 46),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.menu_book_outlined,
                        size: 20,
                        color: colores.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          docente.curso.toUpperCase(),
                          style: textos.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colores.primary,
                            letterSpacing: 1,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                // Nombre destacado del docente
                Text(
                  docente.nombre,
                  style: textos.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colores.onSurface,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 24),

                // Tarjeta con datos académicos
                Card(
                  elevation: 0,
                  color: colores.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: <Widget>[
                        _FilaDetalle(
                          icono: Icons.menu_book_outlined,
                          etiqueta: 'Curso',
                          valor: docente.curso,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1),
                        ),
                        _FilaDetalle(
                          icono: Icons.meeting_room_outlined,
                          etiqueta: 'Aula',
                          valor: docente.aula,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1),
                        ),
                        _FilaDetalle(
                          icono: Icons.tag,
                          etiqueta: 'ID de registro',
                          valor: docente.id,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Tarjeta con contacto y horario
                Card(
                  elevation: 0,
                  color: colores.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.contact_mail_outlined,
                              size: 18,
                              color: colores.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Contacto y Horario',
                              style: textos.labelLarge?.copyWith(
                                color: colores.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _FilaDetalle(
                          icono: Icons.email_outlined,
                          etiqueta: 'Correo electrónico',
                          valor: docente.correo,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1),
                        ),
                        _FilaDetalle(
                          icono: Icons.schedule_outlined,
                          etiqueta: 'Horario',
                          valor: docente.horario,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaDetalle extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;

  const _FilaDetalle({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final TextTheme textos = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icono, color: colores.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                etiqueta,
                style: textos.labelSmall?.copyWith(
                  color: colores.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                valor,
                style: textos.bodyMedium?.copyWith(
                  color: colores.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

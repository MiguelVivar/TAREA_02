import 'package:flutter/material.dart';

import 'home_view.dart';
import 'lista_view.dart';
import 'registro_view.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int _indiceSeleccionado = 0;

  int _versionDatos = 0;

  void _actualizarDatos() {
    setState(() => _versionDatos++);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;

    return Scaffold(
      body: IndexedStack(
        index: _indiceSeleccionado,
        children: [
          HomeView(key: ValueKey<int>(_versionDatos)),
          RegistroView(alRegistrar: _actualizarDatos),
          ListaView(key: ValueKey<int>(_versionDatos)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceSeleccionado,
        onDestinationSelected: (int indice) {
          setState(() => _indiceSeleccionado = indice);
        },
        backgroundColor: colores.surface,
        elevation: 8,
        indicatorColor: colores.primaryContainer,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_add_outlined),
            selectedIcon: Icon(Icons.person_add_rounded),
            label: 'Registro',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Docentes',
          ),
        ],
      ),
    );
  }
}

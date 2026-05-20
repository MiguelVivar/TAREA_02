import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'views/login_view.dart';

void main() {
  runApp(const AgendaDocentesApp());
}

class AgendaDocentesApp extends StatelessWidget {
  const AgendaDocentesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agenda de Docentes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A3A6B),
          brightness: Brightness.light,
          // Azul marino: AppBar, botones principales, iconos activos
          primary: const Color(0xFF1A3A6B),
          onPrimary: Colors.white,
          // Azul claro: chips, tarjetas destacadas, indicadores
          primaryContainer: const Color(0xFFD8E4F8),
          onPrimaryContainer: const Color(0xFF1A3A6B),
          // Blanco puro: fondo general
          surface: const Color(0xFFFFFFFF),
          onSurface: const Color(0xFF1A3A6B),
          // Azul muy claro: fondos de tarjetas y contenedores
          surfaceContainerHighest: const Color(0xFFECF2FB),
          surfaceContainerHigh: const Color(0xFFECF2FB),
          surfaceContainer: const Color(0xFFECF2FB),
          surfaceContainerLow: const Color(0xFFF5F8FD),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 1,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
        textTheme: GoogleFonts.interTextTheme(),
      ),
      home: const LoginView(),
    );
  }
}

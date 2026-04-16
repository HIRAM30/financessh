// FINANCESSH - Entry point PRO UI
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/db_service.dart';
import 'screens/dashboard_screen.dart';
import 'screens/coches_screen.dart';
import 'screens/pagos_screen.dart';
import 'screens/gastos_screen.dart';
import 'screens/metricas_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_MX', null);
  await FinancesshDB.init();
  runApp(const FinancesshApp());
}

class FinancesshApp extends StatelessWidget {
  const FinancesshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FINANCESSH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        textTheme: GoogleFonts.poppinsTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4F46E5),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        // ✅ CORREGIDO: ahora es CardThemeData
        cardTheme: CardThemeData(
          elevation: 3,
          shadowColor: Colors.black.withOpacity(0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 2,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedItemColor: Color(0xFF4F46E5),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
        ),
      ),
      home: const FinancesshNav(),
    );
  }
}

class FinancesshNav extends StatefulWidget {
  const FinancesshNav({super.key});

  @override
  State<FinancesshNav> createState() => _FinancesshNavState();
}

class _FinancesshNavState extends State<FinancesshNav> {
  int _index = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    CochesScreen(),
    PagosScreen(),
    GastosScreen(),
    MetricasScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      // ❌ BORRAMOS el floatingActionButton global (estaba vacío y rompía todo)
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.directions_car_rounded), label: 'Coches'),
          BottomNavigationBarItem(icon: Icon(Icons.attach_money_rounded), label: 'Pagos'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: 'Gastos'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Métricas'),
        ],
      ),
    );
  }
}
// FINANCESSH - Dashboard principal
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/db_service.dart';
import '../models/gasto.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  double ingresos = 0;
  double gastos = 0;
  double ganancia = 0;
  List<Gasto> alertas = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    final ahora = DateTime.now();

    setState(() {
      ingresos = FinancesshDB.totalIngresosMes(ahora);
      gastos = FinancesshDB.totalGastosMes(ahora);
      ganancia = ingresos - gastos;
      alertas = FinancesshDB.getAlertas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'es_MX', symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        title: const Text('FINANCESSH · Dashboard'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _cargar(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            // 💰 GANANCIA
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: ganancia >= 0 ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ganancia del mes',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  Text(
                    fmt.format(ganancia),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 📊 INGRESOS Y GASTOS
            Row(
              children: [
                Expanded(
                  child: _cardDato('Ingresos', ingresos, Colors.green),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _cardDato('Gastos', gastos, Colors.red),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 🚨 ALERTAS
            const Text('Alertas próximas',
                style: TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 10),

            if (alertas.isEmpty)
              const Text('Sin alertas 🎉')
            else
              ...alertas.map((g) {
                final dias = g.proximaFecha.difference(DateTime.now()).inDays;

                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.warning, color: Colors.orange),
                    title: Text(TipoGasto.nombre(g.tipo)),
                    subtitle: Text('En $dias días'),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _cardDato(String titulo, double valor, Color color) {
    final fmt = NumberFormat.currency(locale: 'es_MX', symbol: '\$');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(titulo, style: TextStyle(color: color)),
          const SizedBox(height: 6),
          Text(
            fmt.format(valor),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
// FINANCESSH - Métricas con gráficas
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/db_service.dart';

class MetricasScreen extends StatefulWidget {
  const MetricasScreen({super.key});

  @override
  State<MetricasScreen> createState() => _MetricasScreenState();
}

class _MetricasScreenState extends State<MetricasScreen> {

  List<double> ingresos = [];
  List<double> gastos = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    ingresos = [];
    gastos = [];

    final ahora = DateTime.now();

    for (int i = 5; i >= 0; i--) {
      final mes = DateTime(ahora.year, ahora.month - i, 1);

      ingresos.add(FinancesshDB.totalIngresosMes(mes));
      gastos.add(FinancesshDB.totalGastosMes(mes));
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FINANCESSH · Métricas'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          const Text('Ingresos vs Gastos',
              style: TextStyle(fontWeight: FontWeight.bold)),

          const SizedBox(height: 20),

          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true),
                titlesData: FlTitlesData(show: false),

                borderData: FlBorderData(show: false),

                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      ingresos.length,
                      (i) => FlSpot(i.toDouble(), ingresos[i]),
                    ),
                    isCurved: true,
                    color: Colors.green,
                    barWidth: 3,
                  ),
                  LineChartBarData(
                    spots: List.generate(
                      gastos.length,
                      (i) => FlSpot(i.toDouble(), gastos[i]),
                    ),
                    isCurved: true,
                    color: Colors.red,
                    barWidth: 3,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          const Text('Resumen últimos 6 meses',
              style: TextStyle(fontWeight: FontWeight.bold)),

          const SizedBox(height: 10),

          ...List.generate(ingresos.length, (i) {
            final ganancia = ingresos[i] - gastos[i];

            return ListTile(
              title: Text('Mes ${i + 1}'),
              subtitle: Text('Ganancia: \$${ganancia.toStringAsFixed(0)}'),
              trailing: Icon(
                ganancia >= 0 ? Icons.trending_up : Icons.trending_down,
                color: ganancia >= 0 ? Colors.green : Colors.red,
              ),
            );
          }),
        ],
      ),
    );
  }
}
// FINANCESSH - Pantalla de Gastos
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/gasto.dart';
import '../models/coche.dart';
import '../services/db_service.dart';

class GastosScreen extends StatefulWidget {
  const GastosScreen({super.key});

  @override
  State<GastosScreen> createState() => _GastosScreenState();
}

class _GastosScreenState extends State<GastosScreen> {
  List<Gasto> _gastos = [];
  List<Coche> _coches = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    setState(() {
      _gastos = FinancesshDB.getGastos()
        ..sort((a, b) => b.fecha.compareTo(a.fecha));
      _coches = FinancesshDB.getCoches();
    });
  }

  String _nombreCoche(String id) {
    try {
      final c = _coches.firstWhere((c) => c.id == id);
      return '${c.marca} ${c.modelo}';
    } catch (_) {
      return 'Coche eliminado';
    }
  }

  void _abrirFormulario() {
    if (_coches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero agrega un coche')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => FinancesshGastoForm(
        coches: _coches,
        onGuardado: _cargar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'es_MX', symbol: '\$');

    return Scaffold(
      appBar: AppBar(title: const Text('FINANCESSH · Gastos')),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        child: const Icon(Icons.add),
      ),
      body: _gastos.isEmpty
          ? const Center(child: Text('Sin gastos registrados'))
          : ListView.builder(
              itemCount: _gastos.length,
              itemBuilder: (_, i) {
                final g = _gastos[i];
                return ListTile(
                  title: Text(TipoGasto.nombre(g.tipo)),
                  subtitle: Text(_nombreCoche(g.cocheId)),
                  trailing: Text(fmt.format(g.monto)),
                );
              },
            ),
    );
  }
}

class FinancesshGastoForm extends StatefulWidget {
  final List<Coche> coches;
  final VoidCallback onGuardado;

  const FinancesshGastoForm({
    super.key,
    required this.coches,
    required this.onGuardado,
  });

  @override
  State<FinancesshGastoForm> createState() => _FinancesshGastoFormState();
}

class _FinancesshGastoFormState extends State<FinancesshGastoForm> {
  final _formKey = GlobalKey<FormState>();
  final _monto = TextEditingController();

  int _tipo = TipoGasto.seguro;
  String? _cocheId;
  DateTime _fecha = DateTime.now();

  @override
  void initState() {
    super.initState();
    _cocheId = widget.coches.first.id;
  }

  DateTime _calcularProxima() {
    final meses = TipoGasto.mesesSiguiente(_tipo);
    return DateTime(_fecha.year, _fecha.month + meses, _fecha.day);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final gasto = Gasto(
      id: const Uuid().v4(),
      cocheId: _cocheId!,
      tipo: _tipo,
      monto: double.parse(_monto.text),
      fecha: _fecha,
      proximaFecha: _calcularProxima(),
    );

    await FinancesshDB.saveGasto(gasto);
    widget.onGuardado();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              value: _tipo,
              items: [
                DropdownMenuItem(value: TipoGasto.seguro, child: Text('Seguro')),
                DropdownMenuItem(value: TipoGasto.servicio, child: Text('Servicio')),
                DropdownMenuItem(value: TipoGasto.verificacion, child: Text('Verificación')),
                DropdownMenuItem(value: TipoGasto.tenencia, child: Text('Tenencia')),
              ],
              onChanged: (v) => setState(() => _tipo = v!),
            ),

            const SizedBox(height: 10),

            TextFormField(
              controller: _monto,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monto'),
              validator: (v) => v!.isEmpty ? 'Requerido' : null,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _guardar,
              child: const Text('Guardar gasto'),
            ),
          ],
        ),
      ),
    );
  }
}
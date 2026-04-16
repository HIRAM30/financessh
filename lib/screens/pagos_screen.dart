// FINANCESSH - Pantalla de Depósitos / Pagos semanales
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/pago.dart';
import '../models/coche.dart';
import '../services/db_service.dart';

// FINANCESSH - genera clave de semana ej: "2025-W03"
String semanaKey(DateTime fecha) {
  final semana = weekNumber(fecha);
  return '${fecha.year}-W${semana.toString().padLeft(2, '0')}';
}

int weekNumber(DateTime date) {
  final startOfYear = DateTime(date.year, 1, 1);
  final diff = date.difference(startOfYear).inDays;
  return ((diff + startOfYear.weekday) / 7).ceil();
}

class PagosScreen extends StatefulWidget {
  const PagosScreen({super.key});

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  List<Pago> _pagos = [];
  List<Coche> _coches = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    setState(() {
      _pagos = FinancesshDB.getPagos()
        ..sort((a, b) => b.fecha.compareTo(a.fecha));
      _coches = FinancesshDB.getCoches();
    });
  }

  Coche? _getCoche(String cocheId) {
    try {
      return _coches.firstWhere((c) => c.id == cocheId);
    } catch (_) {
      return null;
    }
  }

  // FINANCESSH - agrupa depósitos por semana para mostrar progreso
  Map<String, List<Pago>> get _pagosPorSemana {
    final mapa = <String, List<Pago>>{};
    for (final p in _pagos) {
      mapa.putIfAbsent(p.semanaKey, () => []).add(p);
    }
    return mapa;
  }

  void _abrirFormulario({Pago? pago}) {
    if (_coches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('FINANCESSH: Primero agrega un coche')),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FinancesshDepositoForm(
        pago: pago,
        coches: _coches,
        onGuardado: _cargar,
      ),
    );
  }

  void _eliminar(Pago pago) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('FINANCESSH'),
        content: const Text('¿Eliminar este depósito?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      await FinancesshDB.deletePago(pago.id);
      _cargar();
    }
  }

  double get _totalMesActual => FinancesshDB.totalIngresosMes(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    final semanas = _pagosPorSemana;

    return Scaffold(
      appBar: AppBar(title: const Text('FINANCESSH · Depósitos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        backgroundColor: const Color(0xFF4F46E5),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // FINANCESSH - Banner total del mes
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF4F46E5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total recibido este mes',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Text(fmt.format(_totalMesActual),
                    style: const TextStyle(
                        color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          Expanded(
            child: semanas.isEmpty
                ? const Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.savings_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('Sin depósitos registrados', style: TextStyle(color: Colors.grey)),
                      SizedBox(height: 4),
                      Text('Toca + para registrar un depósito',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ]),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: semanas.entries.map((entry) {
                      final key = entry.key;
                      final depositos = entry.value;
                      final totalSemana = depositos.fold(0.0, (s, p) => s + p.monto);
                      final coche = _getCoche(depositos.first.cocheId);
                      final meta = coche?.metaSemanal ?? 2500;
                      final progreso = (totalSemana / meta).clamp(0.0, 1.0);
                      final completa = totalSemana >= meta;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: completa ? Colors.green : Colors.grey.shade200,
                            width: completa ? 1.5 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.04),
                                blurRadius: 8, offset: const Offset(0, 2))
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // FINANCESSH - Header de la semana
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Semana $key',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold, fontSize: 14)),
                                      if (coche != null)
                                        Text(
                                          '${coche.marca} ${coche.modelo} · ${coche.conductorNombre}',
                                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                                        ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: completa
                                          ? Colors.green.withOpacity(0.1)
                                          : Colors.orange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      completa ? '✓ Completa' : 'En progreso',
                                      style: TextStyle(
                                        color: completa ? Colors.green : Colors.orange,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // FINANCESSH - Barra de progreso hacia la meta
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: progreso,
                                      minHeight: 8,
                                      backgroundColor: Colors.grey.shade200,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          completa ? Colors.green : const Color(0xFF4F46E5)),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(fmt.format(totalSemana),
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: completa ? Colors.green : const Color(0xFF4F46E5),
                                              fontSize: 13)),
                                      Text('meta: ${fmt.format(meta)}',
                                          style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const Divider(height: 20),

                            // FINANCESSH - Lista de depósitos de esa semana
                            ...depositos.map((p) => ListTile(
                              dense: true,
                              leading: const Icon(Icons.arrow_downward_rounded,
                                  color: Colors.green, size: 18),
                              title: Text(fmt.format(p.monto),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600, fontSize: 14)),
                              subtitle: Text(
                                '${DateFormat('dd MMM', 'es_MX').format(p.fecha)}'
                                '${p.notas.isNotEmpty ? ' · ${p.notas}' : ''}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: PopupMenuButton(
                                icon: const Icon(Icons.more_vert, size: 16, color: Colors.grey),
                                itemBuilder: (_) => [
                                  const PopupMenuItem(value: 'editar', child: Text('Editar')),
                                  const PopupMenuItem(value: 'eliminar',
                                      child: Text('Eliminar', style: TextStyle(color: Colors.red))),
                                ],
                                onSelected: (v) {
                                  if (v == 'editar') _abrirFormulario(pago: p);
                                  if (v == 'eliminar') _eliminar(p);
                                },
                              ),
                            )),
                            const SizedBox(height: 8),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

// FINANCESSH - Formulario de depósito
class FinancesshDepositoForm extends StatefulWidget {
  final Pago? pago;
  final List<Coche> coches;
  final VoidCallback onGuardado;

  const FinancesshDepositoForm({
    super.key, this.pago, required this.coches, required this.onGuardado,
  });

  @override
  State<FinancesshDepositoForm> createState() => _FinancesshDepositoFormState();
}

class _FinancesshDepositoFormState extends State<FinancesshDepositoForm> {
  final _formKey = GlobalKey<FormState>();
  final _monto = TextEditingController();
  final _notas = TextEditingController();
  String? _cocheIdSeleccionado;
  DateTime _fecha = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.pago != null) {
      _monto.text = widget.pago!.monto.toString();
      _notas.text = widget.pago!.notas;
      _cocheIdSeleccionado = widget.pago!.cocheId;
      _fecha = widget.pago!.fecha;
    } else {
      _cocheIdSeleccionado = widget.coches.first.id;
    }
  }

  @override
  void dispose() {
    _monto.dispose();
    _notas.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _fecha = picked);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final pago = Pago(
      id: widget.pago?.id ?? const Uuid().v4(),
      cocheId: _cocheIdSeleccionado!,
      fecha: _fecha,
      monto: double.parse(_monto.text.trim()),
      semanaKey: semanaKey(_fecha),
      notas: _notas.text.trim(),
    );
    await FinancesshDB.savePago(pago);
    widget.onGuardado();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final coche = widget.coches.firstWhere((c) => c.id == _cocheIdSeleccionado);

    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('FINANCESSH · Registrar Depósito',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Semana: ${semanaKey(_fecha)}',
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _cocheIdSeleccionado,
              decoration: InputDecoration(
                labelText: 'Coche',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              items: widget.coches.map((c) => DropdownMenuItem(
                value: c.id,
                child: Text('${c.marca} ${c.modelo} · ${c.conductorNombre}'),
              )).toList(),
              onChanged: (v) => setState(() => _cocheIdSeleccionado = v),
            ),
            const SizedBox(height: 10),

            // FINANCESSH - muestra cuánto falta para la meta
            StatefulBuilder(
              builder: (_, setInner) {
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F46E5).withOpacity(0.07),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Meta semanal: \$${coche.metaSemanal.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF4F46E5))),
                      Text('Semana: ${semanaKey(_fecha)}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: _monto,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Monto del depósito \$',
                hintText: '500',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                prefixIcon: const Icon(Icons.attach_money),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 10),

            InkWell(
              onTap: _seleccionarFecha,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Fecha del depósito',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  suffixIcon: const Icon(Icons.calendar_today, size: 18),
                ),
                child: Text(DateFormat('dd MMM yyyy', 'es_MX').format(_fecha)),
              ),
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: _notas,
              decoration: InputDecoration(
                labelText: 'Notas (opcional)',
                hintText: 'Transferencia, efectivo...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(widget.pago == null ? 'Registrar depósito' : 'Guardar cambios'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
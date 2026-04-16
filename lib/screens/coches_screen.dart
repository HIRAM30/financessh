// FINANCESSH - Pantalla de Coches
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/coche.dart';
import '../services/db_service.dart';

class CochesScreen extends StatefulWidget {
  const CochesScreen({super.key});

  @override
  State<CochesScreen> createState() => _CochesScreenState();
}

class _CochesScreenState extends State<CochesScreen> {
  List<Coche> _coches = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() => setState(() => _coches = FinancesshDB.getCoches());

  void _abrirFormulario({Coche? coche}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FinancesshCocheForm(coche: coche, onGuardado: _cargar),
    );
  }

  void _eliminar(Coche coche) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('FINANCESSH'),
        content: Text('¿Eliminar ${coche.marca} ${coche.modelo}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      await FinancesshDB.deleteCoche(coche.id);
      _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FINANCESSH · Mis Coches')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        backgroundColor: const Color(0xFF4F46E5),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _coches.isEmpty
          ? const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.directions_car_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('Sin coches registrados', style: TextStyle(color: Colors.grey)),
                SizedBox(height: 4),
                Text('Toca + para agregar uno', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ]),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _coches.length,
              itemBuilder: (_, i) => FinancesshCocheCard(
                coche: _coches[i],
                onEditar: () => _abrirFormulario(coche: _coches[i]),
                onEliminar: () => _eliminar(_coches[i]),
              ),
            ),
    );
  }
}

// FINANCESSH - Card del coche con conductor
class FinancesshCocheCard extends StatelessWidget {
  final Coche coche;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const FinancesshCocheCard({super.key, required this.coche, required this.onEditar, required this.onEliminar});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F46E5).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.directions_car_rounded, color: Color(0xFF4F46E5), size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${coche.marca} ${coche.modelo}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('${coche.anio} · ${coche.placa} · ${coche.color}',
                          style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      Text('\$${coche.rentaDiaria.toStringAsFixed(0)}/día · Meta: \$${coche.metaSemanal.toStringAsFixed(0)}/sem',
                          style: const TextStyle(color: Color(0xFF4F46E5), fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'editar', child: Text('Editar')),
                    const PopupMenuItem(value: 'eliminar', child: Text('Eliminar', style: TextStyle(color: Colors.red))),
                  ],
                  onSelected: (v) {
                    if (v == 'editar') onEditar();
                    if (v == 'eliminar') onEliminar();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            // FINANCESSH - Sección conductor
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.07),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_rounded, size: 18, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(coche.conductorNombre,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text(coche.conductorTelefono,
                            style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// FINANCESSH - Formulario agregar/editar coche
class FinancesshCocheForm extends StatefulWidget {
  final Coche? coche;
  final VoidCallback onGuardado;

  const FinancesshCocheForm({super.key, this.coche, required this.onGuardado});

  @override
  State<FinancesshCocheForm> createState() => _FinancesshCocheFormState();
}

class _FinancesshCocheFormState extends State<FinancesshCocheForm> {
  final _formKey = GlobalKey<FormState>();
  final _marca = TextEditingController();
  final _modelo = TextEditingController();
  final _anio = TextEditingController();
  final _placa = TextEditingController();
  final _color = TextEditingController();
  final _renta = TextEditingController();
  final _conductorNombre = TextEditingController();
  final _conductorTel = TextEditingController();
  final _metaSemanal = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.coche != null) {
      final c = widget.coche!;
      _marca.text = c.marca;
      _modelo.text = c.modelo;
      _anio.text = c.anio.toString();
      _placa.text = c.placa;
      _color.text = c.color;
      _renta.text = c.rentaDiaria.toString();
      _conductorNombre.text = c.conductorNombre;
      _conductorTel.text = c.conductorTelefono;
      _metaSemanal.text = c.metaSemanal.toString();
    }
  }

  @override
  void dispose() {
    _marca.dispose(); _modelo.dispose(); _anio.dispose();
    _placa.dispose(); _color.dispose(); _renta.dispose();
    _conductorNombre.dispose(); _conductorTel.dispose(); _metaSemanal.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final coche = Coche(
      id: widget.coche?.id ?? const Uuid().v4(),
      marca: _marca.text.trim(),
      modelo: _modelo.text.trim(),
      anio: int.parse(_anio.text.trim()),
      placa: _placa.text.trim().toUpperCase(),
      color: _color.text.trim(),
      rentaDiaria: double.parse(_renta.text.trim()),
      conductorNombre: _conductorNombre.text.trim(),
      conductorTelefono: _conductorTel.text.trim(),
      metaSemanal: double.parse(_metaSemanal.text.trim()),
    );
    await FinancesshDB.saveCoche(coche);
    widget.onGuardado();
    if (mounted) Navigator.pop(context);
  }

  Widget _campo(TextEditingController ctrl, String label, String hint,
      {bool numero = false, bool telefono = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: telefono
          ? TextInputType.phone
          : numero
              ? TextInputType.number
              : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('FINANCESSH · Coche',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              // Datos del vehículo
              const Text('Vehículo', style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _campo(_marca, 'Marca', 'Toyota')),
                const SizedBox(width: 10),
                Expanded(child: _campo(_modelo, 'Modelo', 'Corolla')),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _campo(_anio, 'Año', '2020', numero: true)),
                const SizedBox(width: 10),
                Expanded(child: _campo(_placa, 'Placa', 'ABC-123')),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _campo(_color, 'Color', 'Blanco')),
                const SizedBox(width: 10),
                Expanded(child: _campo(_renta, 'Renta/día \$', '350', numero: true)),
              ]),
              const SizedBox(height: 10),
              _campo(_metaSemanal, 'Meta semanal \$', '2500', numero: true),

              const SizedBox(height: 16),
              // Datos del conductor
              const Text('Conductor asignado', style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 8),
              _campo(_conductorNombre, 'Nombre del conductor', 'Juan Pérez'),
              const SizedBox(height: 10),
              _campo(_conductorTel, 'Teléfono', '55 1234 5678', telefono: true),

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
                  child: Text(widget.coche == null ? 'Agregar coche' : 'Guardar cambios'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
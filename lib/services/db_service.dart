// FINANCESSH - Servicio de base de datos local (Hive)
import 'package:hive_flutter/hive_flutter.dart';
import '../models/coche.dart';
import '../models/pago.dart';
import '../models/gasto.dart';

class FinancesshDB {
  static const _cochesBox = 'financessh_coches';
  static const _pagosBox = 'financessh_pagos';
  static const _gastosBox = 'financessh_gastos';

  // Inicializar Hive — llámalo en main()
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(CocheAdapter());
    Hive.registerAdapter(PagoAdapter());
    Hive.registerAdapter(GastoAdapter());
    await Hive.openBox<Coche>(_cochesBox);
    await Hive.openBox<Pago>(_pagosBox);
    await Hive.openBox<Gasto>(_gastosBox);
  }

  // ── COCHES ──────────────────────────────────────────
  static Box<Coche> get _coches => Hive.box<Coche>(_cochesBox);

  static List<Coche> getCoches() => _coches.values.toList();

  static Future<void> saveCoche(Coche c) async {
    await _coches.put(c.id, c);
  }

  static Future<void> deleteCoche(String id) async {
    await _coches.delete(id);
  }

  // ── PAGOS ───────────────────────────────────────────
  static Box<Pago> get _pagos => Hive.box<Pago>(_pagosBox);

  static List<Pago> getPagos({String? cocheId}) {
    final all = _pagos.values.toList();
    if (cocheId != null) return all.where((p) => p.cocheId == cocheId).toList();
    return all;
  }

  static Future<void> savePago(Pago p) async {
    await _pagos.put(p.id, p);
  }

  static Future<void> deletePago(String id) async {
    await _pagos.delete(id);
  }

  // ── GASTOS ──────────────────────────────────────────
  static Box<Gasto> get _gastos => Hive.box<Gasto>(_gastosBox);

  static List<Gasto> getGastos({String? cocheId}) {
    final all = _gastos.values.toList();
    if (cocheId != null) return all.where((g) => g.cocheId == cocheId).toList();
    return all;
  }

  static Future<void> saveGasto(Gasto g) async {
    await _gastos.put(g.id, g);
  }

  static Future<void> deleteGasto(String id) async {
    await _gastos.delete(id);
  }

  // ── MÉTRICAS ────────────────────────────────────────
  static double totalIngresosMes(DateTime mes) {
    return _pagos.values
        .where((p) =>
            p.fecha.year == mes.year && p.fecha.month == mes.month)
        .fold(0, (sum, p) => sum + p.monto);
  }

  static double totalGastosMes(DateTime mes) {
    return _gastos.values
        .where((g) =>
            g.fecha.year == mes.year && g.fecha.month == mes.month)
        .fold(0, (sum, g) => sum + g.monto);
  }

  static double gananciaMes(DateTime mes) {
    return totalIngresosMes(mes) - totalGastosMes(mes);
  }

  // Alertas: gastos con proximaFecha en los próximos N días
  static List<Gasto> getAlertas({int dias = 30}) {
    final hoy = DateTime.now();
    final limite = hoy.add(Duration(days: dias));
    return _gastos.values
        .where((g) => g.proximaFecha.isBefore(limite))
        .toList()
      ..sort((a, b) => a.proximaFecha.compareTo(b.proximaFecha));
  }
}
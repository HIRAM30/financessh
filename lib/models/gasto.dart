// FINANCESSH - Modelo de Gasto
import 'package:hive/hive.dart';

part 'gasto.g.dart';

@HiveType(typeId: 2)
class TipoGasto {
  static const seguro = 0;
  static const servicio = 1;
  static const verificacion = 2;
  static const tenencia = 3;
  static const otro = 4;

  static String nombre(int tipo) {
    switch (tipo) {
      case seguro: return 'Seguro';
      case servicio: return 'Servicio';
      case verificacion: return 'Verificación';
      case tenencia: return 'Tenencia';
      default: return 'Otro';
    }
  }

  static int mesesSiguiente(int tipo) {
    switch (tipo) {
      case seguro: return 6;       // cada 6 meses típico
      case servicio: return 3;     // cada 3 meses
      case verificacion: return 12;
      case tenencia: return 12;
      default: return 1;
    }
  }
}

@HiveType(typeId: 3)
class Gasto extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String cocheId;

  @HiveField(2)
  late int tipo; // usa TipoGasto.seguro, etc.

  @HiveField(3)
  late double monto;

  @HiveField(4)
  late DateTime fecha;

  @HiveField(5)
  late DateTime proximaFecha;

  @HiveField(6)
  late String notas;

  Gasto({
    required this.id,
    required this.cocheId,
    required this.tipo,
    required this.monto,
    required this.fecha,
    required this.proximaFecha,
    this.notas = '',
  });
}
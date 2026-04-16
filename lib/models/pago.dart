// FINANCESSH - Modelo de Depósito/Pago
import 'package:hive/hive.dart';

part 'pago.g.dart';

@HiveType(typeId: 1)
class Pago extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String cocheId;

  @HiveField(2)
  late DateTime fecha;

  @HiveField(3)
  late double monto; // monto del depósito parcial

  @HiveField(4)
  late String semanaKey; // FINANCESSH - ej: "2025-W03" para agrupar depósitos

  @HiveField(5)
  late String notas;

  Pago({
    required this.id,
    required this.cocheId,
    required this.fecha,
    required this.monto,
    required this.semanaKey,
    this.notas = '',
  });
}
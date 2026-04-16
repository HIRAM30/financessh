// FINANCESSH - Modelo de Coche
import 'package:hive/hive.dart';

part 'coche.g.dart';

@HiveType(typeId: 0)
class Coche extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String marca;

  @HiveField(2)
  late String modelo;

  @HiveField(3)
  late int anio;

  @HiveField(4)
  late String placa;

  @HiveField(5)
  late double rentaDiaria;

  @HiveField(6)
  late String color;

  @HiveField(7)
  late String conductorNombre; // FINANCESSH - conductor asignado

  @HiveField(8)
  late String conductorTelefono;

  @HiveField(9)
  late double metaSemanal; // FINANCESSH - cuánto debe juntar por semana

  Coche({
    required this.id,
    required this.marca,
    required this.modelo,
    required this.anio,
    required this.placa,
    required this.rentaDiaria,
    required this.color,
    required this.conductorNombre,
    required this.conductorTelefono,
    required this.metaSemanal,
  });
}
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coche.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CocheAdapter extends TypeAdapter<Coche> {
  @override
  final int typeId = 0;

  @override
  Coche read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Coche(
      id: fields[0] as String,
      marca: fields[1] as String,
      modelo: fields[2] as String,
      anio: fields[3] as int,
      placa: fields[4] as String,
      rentaDiaria: fields[5] as double,
      color: fields[6] as String,
      conductorNombre: fields[7] as String,
      conductorTelefono: fields[8] as String,
      metaSemanal: fields[9] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Coche obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.marca)
      ..writeByte(2)
      ..write(obj.modelo)
      ..writeByte(3)
      ..write(obj.anio)
      ..writeByte(4)
      ..write(obj.placa)
      ..writeByte(5)
      ..write(obj.rentaDiaria)
      ..writeByte(6)
      ..write(obj.color)
      ..writeByte(7)
      ..write(obj.conductorNombre)
      ..writeByte(8)
      ..write(obj.conductorTelefono)
      ..writeByte(9)
      ..write(obj.metaSemanal);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CocheAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

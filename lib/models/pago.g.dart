// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pago.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PagoAdapter extends TypeAdapter<Pago> {
  @override
  final int typeId = 1;

  @override
  Pago read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Pago(
      id: fields[0] as String,
      cocheId: fields[1] as String,
      fecha: fields[2] as DateTime,
      monto: fields[3] as double,
      semanaKey: fields[4] as String,
      notas: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Pago obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.cocheId)
      ..writeByte(2)
      ..write(obj.fecha)
      ..writeByte(3)
      ..write(obj.monto)
      ..writeByte(4)
      ..write(obj.semanaKey)
      ..writeByte(5)
      ..write(obj.notas);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PagoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

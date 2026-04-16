// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gasto.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TipoGastoAdapter extends TypeAdapter<TipoGasto> {
  @override
  final int typeId = 2;

  @override
  TipoGasto read(BinaryReader reader) {
    return TipoGasto();
  }

  @override
  void write(BinaryWriter writer, TipoGasto obj) {
    writer.writeByte(0);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TipoGastoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GastoAdapter extends TypeAdapter<Gasto> {
  @override
  final int typeId = 3;

  @override
  Gasto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Gasto(
      id: fields[0] as String,
      cocheId: fields[1] as String,
      tipo: fields[2] as int,
      monto: fields[3] as double,
      fecha: fields[4] as DateTime,
      proximaFecha: fields[5] as DateTime,
      notas: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Gasto obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.cocheId)
      ..writeByte(2)
      ..write(obj.tipo)
      ..writeByte(3)
      ..write(obj.monto)
      ..writeByte(4)
      ..write(obj.fecha)
      ..writeByte(5)
      ..write(obj.proximaFecha)
      ..writeByte(6)
      ..write(obj.notas);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GastoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

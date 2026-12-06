// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'countdown_timer_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CountdownTimerModelAdapter extends TypeAdapter<CountdownTimerModel> {
  @override
  final typeId = 6;

  @override
  CountdownTimerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CountdownTimerModel(
      id: fields[0] as String,
      title: fields[1] as String,
      startDate: fields[2] as DateTime,
      endDate: fields[3] as DateTime,
      iconName: fields[4] == null ? 'timer' : fields[4] as String,
      colorValue: fields[5] == null ? 0xFF0F8B8D : (fields[5] as num).toInt(),
      updatedAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CountdownTimerModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.startDate)
      ..writeByte(3)
      ..write(obj.endDate)
      ..writeByte(4)
      ..write(obj.iconName)
      ..writeByte(5)
      ..write(obj.colorValue)
      ..writeByte(6)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CountdownTimerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

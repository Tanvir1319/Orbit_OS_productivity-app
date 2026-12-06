// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mosque_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MosqueModelAdapter extends TypeAdapter<MosqueModel> {
  @override
  final typeId = 9;

  @override
  MosqueModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MosqueModel(
      id: fields[0] as String,
      name: fields[1] as String,
      fajrAdhan: fields[2] == null ? '04:30 AM' : fields[2] as String,
      fajrJamaat: fields[3] == null ? '05:00 AM' : fields[3] as String,
      dhuhrAdhan: fields[4] == null ? '12:30 PM' : fields[4] as String,
      dhuhrJamaat: fields[5] == null ? '01:15 PM' : fields[5] as String,
      asrAdhan: fields[6] == null ? '04:15 PM' : fields[6] as String,
      asrJamaat: fields[7] == null ? '04:45 PM' : fields[7] as String,
      maghribAdhan: fields[8] == null ? '06:15 PM' : fields[8] as String,
      maghribJamaat: fields[9] == null ? '06:20 PM' : fields[9] as String,
      ishaAdhan: fields[10] == null ? '07:45 PM' : fields[10] as String,
      ishaJamaat: fields[11] == null ? '08:15 PM' : fields[11] as String,
      jummahJamaat: fields[12] == null ? '01:30 PM' : fields[12] as String,
      updatedAt: fields[13] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, MosqueModel obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.fajrAdhan)
      ..writeByte(3)
      ..write(obj.fajrJamaat)
      ..writeByte(4)
      ..write(obj.dhuhrAdhan)
      ..writeByte(5)
      ..write(obj.dhuhrJamaat)
      ..writeByte(6)
      ..write(obj.asrAdhan)
      ..writeByte(7)
      ..write(obj.asrJamaat)
      ..writeByte(8)
      ..write(obj.maghribAdhan)
      ..writeByte(9)
      ..write(obj.maghribJamaat)
      ..writeByte(10)
      ..write(obj.ishaAdhan)
      ..writeByte(11)
      ..write(obj.ishaJamaat)
      ..writeByte(12)
      ..write(obj.jummahJamaat)
      ..writeByte(13)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MosqueModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

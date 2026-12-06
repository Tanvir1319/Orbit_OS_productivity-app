// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_goal_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailyGoalModelAdapter extends TypeAdapter<DailyGoalModel> {
  @override
  final typeId = 2;

  @override
  DailyGoalModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyGoalModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String?,
      isCompleted: fields[3] as bool,
      targetDate: fields[4] as DateTime,
      streakCount: (fields[5] as num).toInt(),
      priority: fields[6] as String,
      startDate: fields[7] as DateTime?,
      scheduledTime: fields[8] as String?,
      category: fields[9] == null ? 'Personal' : fields[9] as String,
      planningPeriod: fields[10] == null ? 'Today' : fields[10] as String,
      subtasks: fields[11] == null
          ? const []
          : (fields[11] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, DailyGoalModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.isCompleted)
      ..writeByte(4)
      ..write(obj.targetDate)
      ..writeByte(5)
      ..write(obj.streakCount)
      ..writeByte(6)
      ..write(obj.priority)
      ..writeByte(7)
      ..write(obj.startDate)
      ..writeByte(8)
      ..write(obj.scheduledTime)
      ..writeByte(9)
      ..write(obj.category)
      ..writeByte(10)
      ..write(obj.planningPeriod)
      ..writeByte(11)
      ..write(obj.subtasks);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyGoalModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

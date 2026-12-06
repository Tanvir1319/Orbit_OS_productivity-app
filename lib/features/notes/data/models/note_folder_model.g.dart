// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_folder_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NoteFolderModelAdapter extends TypeAdapter<NoteFolderModel> {
  @override
  final typeId = 3;

  @override
  NoteFolderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NoteFolderModel(
      id: fields[0] as String,
      name: fields[1] as String,
      parentFolderId: fields[2] as String?,
      createdAt: fields[3] as DateTime,
      colorValue: fields[4] == null ? 0xFF0F8B8D : (fields[4] as num).toInt(),
      iconName: fields[5] == null ? 'folder' : fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, NoteFolderModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.parentFolderId)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.colorValue)
      ..writeByte(5)
      ..write(obj.iconName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoteFolderModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

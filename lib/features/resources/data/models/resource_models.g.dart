// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resource_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ResourceFolderModelAdapter extends TypeAdapter<ResourceFolderModel> {
  @override
  final typeId = 7;

  @override
  ResourceFolderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ResourceFolderModel(
      id: fields[0] as String,
      name: fields[1] as String,
      colorValue: (fields[2] as num).toInt(),
      updatedAt: fields[3] as DateTime,
      iconName: fields[4] == null ? 'folder' : fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ResourceFolderModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.colorValue)
      ..writeByte(3)
      ..write(obj.updatedAt)
      ..writeByte(4)
      ..write(obj.iconName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResourceFolderModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ResourceItemModelAdapter extends TypeAdapter<ResourceItemModel> {
  @override
  final typeId = 8;

  @override
  ResourceItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ResourceItemModel(
      id: fields[0] as String,
      folderId: fields[1] as String,
      fileName: fields[2] as String,
      fileExtension: fields[3] as String,
      localFilePath: fields[4] as String,
      fileSizeBytes: (fields[5] as num).toInt(),
      isFavorite: fields[6] == null ? false : fields[6] as bool,
      addedAt: fields[7] as DateTime,
      description: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ResourceItemModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.folderId)
      ..writeByte(2)
      ..write(obj.fileName)
      ..writeByte(3)
      ..write(obj.fileExtension)
      ..writeByte(4)
      ..write(obj.localFilePath)
      ..writeByte(5)
      ..write(obj.fileSizeBytes)
      ..writeByte(6)
      ..write(obj.isFavorite)
      ..writeByte(7)
      ..write(obj.addedAt)
      ..writeByte(8)
      ..write(obj.description);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResourceItemModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

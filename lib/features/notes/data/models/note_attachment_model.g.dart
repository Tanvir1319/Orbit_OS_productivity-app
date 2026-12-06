// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_attachment_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NoteAttachmentModelAdapter extends TypeAdapter<NoteAttachmentModel> {
  @override
  final typeId = 5;

  @override
  NoteAttachmentModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NoteAttachmentModel(
      id: fields[0] as String,
      folderId: fields[1] as String,
      noteId: fields[2] as String?,
      fileName: fields[3] as String,
      fileExtension: fields[4] as String,
      localFilePath: fields[5] as String,
      fileSizeBytes: (fields[6] as num).toInt(),
      addedAt: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, NoteAttachmentModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.folderId)
      ..writeByte(2)
      ..write(obj.noteId)
      ..writeByte(3)
      ..write(obj.fileName)
      ..writeByte(4)
      ..write(obj.fileExtension)
      ..writeByte(5)
      ..write(obj.localFilePath)
      ..writeByte(6)
      ..write(obj.fileSizeBytes)
      ..writeByte(7)
      ..write(obj.addedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoteAttachmentModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

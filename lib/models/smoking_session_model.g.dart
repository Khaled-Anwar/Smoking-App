// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'smoking_session_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SmokingSessionModelAdapter extends TypeAdapter<SmokingSessionModel> {
  @override
  final int typeId = 1;

  @override
  SmokingSessionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SmokingSessionModel(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      location: fields[2] as String,
      triggers: (fields[3] as List).cast<String>(),
      moodBefore: fields[4] as int,
      moodAfter: fields[5] as int,
      notes: fields[6] as String,
      cigarettesSmoked: fields[7] as int,
      duration: fields[8] as Duration,
      wasPlanned: fields[9] as bool,
      socialContext: fields[10] as String,
      emotionalState: fields[11] as String,
      latitude: fields[12] as double,
      longitude: fields[13] as double,
      metadata: (fields[14] as Map).cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, SmokingSessionModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.location)
      ..writeByte(3)
      ..write(obj.triggers)
      ..writeByte(4)
      ..write(obj.moodBefore)
      ..writeByte(5)
      ..write(obj.moodAfter)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.cigarettesSmoked)
      ..writeByte(8)
      ..write(obj.duration)
      ..writeByte(9)
      ..write(obj.wasPlanned)
      ..writeByte(10)
      ..write(obj.socialContext)
      ..writeByte(11)
      ..write(obj.emotionalState)
      ..writeByte(12)
      ..write(obj.latitude)
      ..writeByte(13)
      ..write(obj.longitude)
      ..writeByte(14)
      ..write(obj.metadata);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SmokingSessionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

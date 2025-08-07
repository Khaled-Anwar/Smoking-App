// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'craving_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CravingModelAdapter extends TypeAdapter<CravingModel> {
  @override
  final int typeId = 2;

  @override
  CravingModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CravingModel(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      intensity: fields[2] as int,
      triggers: (fields[3] as List).cast<String>(),
      location: fields[4] as String,
      emotionalState: fields[5] as String,
      copingStrategiesUsed: (fields[6] as List).cast<String>(),
      wasOvercome: fields[7] as bool,
      duration: fields[8] as Duration,
      notes: fields[9] as String,
      stressLevel: fields[10] as int,
      socialContext: fields[11] as String,
      hadSupport: fields[12] as bool,
      supportType: fields[13] as String,
      latitude: fields[14] as double,
      longitude: fields[15] as double,
      metadata: (fields[16] as Map).cast<String, dynamic>(),
      resolvedAt: fields[17] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, CravingModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.intensity)
      ..writeByte(3)
      ..write(obj.triggers)
      ..writeByte(4)
      ..write(obj.location)
      ..writeByte(5)
      ..write(obj.emotionalState)
      ..writeByte(6)
      ..write(obj.copingStrategiesUsed)
      ..writeByte(7)
      ..write(obj.wasOvercome)
      ..writeByte(8)
      ..write(obj.duration)
      ..writeByte(9)
      ..write(obj.notes)
      ..writeByte(10)
      ..write(obj.stressLevel)
      ..writeByte(11)
      ..write(obj.socialContext)
      ..writeByte(12)
      ..write(obj.hadSupport)
      ..writeByte(13)
      ..write(obj.supportType)
      ..writeByte(14)
      ..write(obj.latitude)
      ..writeByte(15)
      ..write(obj.longitude)
      ..writeByte(16)
      ..write(obj.metadata)
      ..writeByte(17)
      ..write(obj.resolvedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CravingModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

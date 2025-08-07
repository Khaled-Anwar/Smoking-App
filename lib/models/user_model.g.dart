// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      id: fields[0] as String,
      name: fields[1] as String,
      email: fields[2] as String,
      quitDate: fields[3] as DateTime,
      cigarettesPerDay: fields[4] as int,
      costPerPack: fields[5] as double,
      cigarettesPerPack: fields[6] as int,
      motivations: (fields[7] as List).cast<String>(),
      triggers: (fields[8] as List).cast<String>(),
      profileImagePath: fields[9] as String,
      createdAt: fields[10] as DateTime,
      updatedAt: fields[11] as DateTime,
      isOnboarded: fields[12] as bool,
      timezone: fields[13] as String,
      preferences: (fields[14] as Map).cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.quitDate)
      ..writeByte(4)
      ..write(obj.cigarettesPerDay)
      ..writeByte(5)
      ..write(obj.costPerPack)
      ..writeByte(6)
      ..write(obj.cigarettesPerPack)
      ..writeByte(7)
      ..write(obj.motivations)
      ..writeByte(8)
      ..write(obj.triggers)
      ..writeByte(9)
      ..write(obj.profileImagePath)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.updatedAt)
      ..writeByte(12)
      ..write(obj.isOnboarded)
      ..writeByte(13)
      ..write(obj.timezone)
      ..writeByte(14)
      ..write(obj.preferences);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

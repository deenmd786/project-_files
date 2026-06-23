// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alarm_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AlarmModelAdapter extends TypeAdapter<AlarmModel> {
  @override
  final int typeId = 32;

  @override
  AlarmModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AlarmModel(
      id: fields[0] as int,
      hour: fields[1] as int,
      minute: fields[2] as int,
      isEnabled: fields[3] as bool,
      repeatDays: (fields[4] as List).cast<int>(),
      soundPath: fields[5] as String,
      soundName: fields[6] as String,
      volume: fields[7] as double,
      isVibrationEnabled: fields[8] as bool,
      isSnoozeEnabled: fields[9] as bool,
      snoozeMinutes: fields[10] as int,
      snoozeCount: fields[11] as int,
      challengeType: fields[12] as String,
      challengeDifficulty: fields[13] as String,
      isGradualVolume: fields[14] as bool,
      label: fields[15] as String,
      createdAt: fields[16] as DateTime?,
      lastTriggered: fields[17] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, AlarmModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.hour)
      ..writeByte(2)
      ..write(obj.minute)
      ..writeByte(3)
      ..write(obj.isEnabled)
      ..writeByte(4)
      ..write(obj.repeatDays)
      ..writeByte(5)
      ..write(obj.soundPath)
      ..writeByte(6)
      ..write(obj.soundName)
      ..writeByte(7)
      ..write(obj.volume)
      ..writeByte(8)
      ..write(obj.isVibrationEnabled)
      ..writeByte(9)
      ..write(obj.isSnoozeEnabled)
      ..writeByte(10)
      ..write(obj.snoozeMinutes)
      ..writeByte(11)
      ..write(obj.snoozeCount)
      ..writeByte(12)
      ..write(obj.challengeType)
      ..writeByte(13)
      ..write(obj.challengeDifficulty)
      ..writeByte(14)
      ..write(obj.isGradualVolume)
      ..writeByte(15)
      ..write(obj.label)
      ..writeByte(16)
      ..write(obj.createdAt)
      ..writeByte(17)
      ..write(obj.lastTriggered);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlarmModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

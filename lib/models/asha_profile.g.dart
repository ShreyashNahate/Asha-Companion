// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asha_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AshaProfileAdapter extends TypeAdapter<AshaProfile> {
  @override
  final int typeId = 2;

  @override
  AshaProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AshaProfile(
      uid: fields[0] as String,
      name: fields[1] as String,
      phone: fields[2] as String,
      state: fields[3] as String,
      village: fields[4] as String,
      subvillage: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AshaProfile obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.uid)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.phone)
      ..writeByte(3)
      ..write(obj.state)
      ..writeByte(4)
      ..write(obj.village)
      ..writeByte(5)
      ..write(obj.subvillage);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AshaProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

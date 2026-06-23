// lib/models/transaction.g.dart
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppTransactionAdapter extends TypeAdapter<AppTransaction> {
  @override
  final int typeId = 1;

  @override
  AppTransaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppTransaction(
      id: fields[0] as String,
      amount: fields[1] as double,
      where: fields[2] as String,
      note: fields[3] as String,
      date: fields[4] as DateTime,
      accountId: fields[5] as String,
      accountName: fields[6] as String,
      isIncome: fields[7] as bool,
      category: fields[8] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AppTransaction obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.where)
      ..writeByte(3)
      ..write(obj.note)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.accountId)
      ..writeByte(6)
      ..write(obj.accountName)
      ..writeByte(7)
      ..write(obj.isIncome)
      ..writeByte(8)
      ..write(obj.category);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppTransactionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

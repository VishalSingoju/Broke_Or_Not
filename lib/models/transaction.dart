// lib/models/transaction.dart
import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 1)
class AppTransaction extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late double amount;

  @HiveField(2)
  late String where; // merchant / place

  @HiveField(3)
  late String note;

  @HiveField(4)
  late DateTime date;

  @HiveField(5)
  late String accountId;

  @HiveField(6)
  late String accountName;

  @HiveField(7)
  late bool isIncome; // true = money in, false = money out

  @HiveField(8)
  late String category; // food, transport, fun, etc.

  AppTransaction({
    required this.id,
    required this.amount,
    required this.where,
    required this.note,
    required this.date,
    required this.accountId,
    required this.accountName,
    required this.isIncome,
    required this.category,
  });
}

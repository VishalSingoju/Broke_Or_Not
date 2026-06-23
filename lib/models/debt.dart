// lib/models/debt.dart
import 'package:hive/hive.dart';

part 'debt.g.dart';

@HiveType(typeId: 2)
class Debt extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String personName;

  @HiveField(2)
  late double amount;

  @HiveField(3)
  late String note;

  @HiveField(4)
  late DateTime date;

  @HiveField(5)
  late bool theyOweMe; // true = they owe me, false = I owe them

  @HiveField(6)
  late bool isSettled;

  Debt({
    required this.id,
    required this.personName,
    required this.amount,
    required this.note,
    required this.date,
    required this.theyOweMe,
    this.isSettled = false,
  });
}

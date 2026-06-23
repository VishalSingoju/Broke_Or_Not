// lib/models/account.dart
import 'package:hive/hive.dart';

part 'account.g.dart';

@HiveType(typeId: 0)
class Account extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late double balance;

  @HiveField(3)
  late String emoji; // e.g. 🏦 💳 💵

  @HiveField(4)
  late String type; // 'bank' or 'cash'

  Account({
    required this.id,
    required this.name,
    required this.balance,
    required this.emoji,
    required this.type,
  });
}

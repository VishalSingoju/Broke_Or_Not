// lib/models/user_profile.dart
import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 3)
class UserProfile extends HiveObject {
  @HiveField(0)
  late String name;

  @HiveField(1)
  late String avatarEmoji;

  @HiveField(2)
  late double savingsGoal;

  @HiveField(3)
  late bool appLockEnabled;

  UserProfile({
    required this.name,
    required this.avatarEmoji,
    required this.savingsGoal,
    this.appLockEnabled = false,
  });
}

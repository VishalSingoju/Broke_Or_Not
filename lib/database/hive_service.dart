// lib/database/hive_service.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import '../models/debt.dart';
import '../models/user_profile.dart';

class HiveService {
  static const String accountsBox = 'accounts';
  static const String transactionsBox = 'transactions';
  static const String debtsBox = 'debts';
  static const String profileBox = 'profile';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(AccountAdapter());
    Hive.registerAdapter(AppTransactionAdapter());
    Hive.registerAdapter(DebtAdapter());
    Hive.registerAdapter(UserProfileAdapter());

    await Hive.openBox<Account>(accountsBox);
    await Hive.openBox<AppTransaction>(transactionsBox);
    await Hive.openBox<Debt>(debtsBox);
    await Hive.openBox<UserProfile>(profileBox);
  }

  // ─── PROFILE ──────────────────────────────────────────────────────────────

  static Box<UserProfile> get profileStore => Hive.box<UserProfile>(profileBox);

  static UserProfile getProfile() {
    return profileStore.get('me') ??
        UserProfile(
          name: 'Broke Legend',
          avatarEmoji: '💀',
          savingsGoal: 10000,
          appLockEnabled: false,
        );
  }

  static Future<void> saveProfile(UserProfile profile) async {
    await profileStore.put('me', profile);
  }

  // ─── ACCOUNTS ────────────────────────────────────────────────────────────

  static Box<Account> get accounts => Hive.box<Account>(accountsBox);

  static List<Account> getAccounts() => accounts.values.toList();

  static Future<void> saveAccount(Account account) async {
    await accounts.put(account.id, account);
  }

  static Future<void> deleteAccount(String id) async {
    await accounts.delete(id);
  }

  static Future<void> updateAccountBalance(
      String accountId, double delta) async {
    final account = accounts.get(accountId);
    if (account != null) {
      account.balance += delta;
      await account.save();
    }
  }

  // ─── TRANSACTIONS ─────────────────────────────────────────────────────────

  static Box<AppTransaction> get transactions =>
      Hive.box<AppTransaction>(transactionsBox);

  static List<AppTransaction> getTransactions() {
    final list = transactions.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// Returns null on success, or an error message if balance would go negative.
  static Future<String?> saveTransaction(AppTransaction tx) async {
    if (!tx.isIncome) {
      final account = accounts.get(tx.accountId);
      if (account != null && account.balance - tx.amount < 0) {
        return 'Bro you only have ₹${account.balance.toStringAsFixed(0)} in ${account.name}! '
            'You\'re not Elon Musk 💀';
      }
    }
    await transactions.put(tx.id, tx);
    final delta = tx.isIncome ? tx.amount : -tx.amount;
    await updateAccountBalance(tx.accountId, delta);
    return null;
  }

  static Future<void> deleteTransaction(AppTransaction tx) async {
    final delta = tx.isIncome ? -tx.amount : tx.amount;
    await updateAccountBalance(tx.accountId, delta);
    await transactions.delete(tx.id);
  }

  // ─── DEBTS ────────────────────────────────────────────────────────────────

  static Box<Debt> get debts => Hive.box<Debt>(debtsBox);

  static List<Debt> getDebts() {
    final list = debts.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  static Future<void> saveDebt(Debt debt) async {
    await debts.put(debt.id, debt);
  }

  static Future<void> settleDebt(String id) async {
    final debt = debts.get(id);
    if (debt != null) {
      debt.isSettled = true;
      await debt.save();
    }
  }

  static Future<void> deleteDebt(String id) async {
    await debts.delete(id);
  }

  static double totalOwedToMe() {
    return debts.values
        .where((d) => d.theyOweMe && !d.isSettled)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  static double totalIOwe() {
    return debts.values
        .where((d) => !d.theyOweMe && !d.isSettled)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  // ─── NUCLEAR OPTION 💀 ────────────────────────────────────────────────────
  static Future<void> clearEverything() async {
    await transactions.clear();
    await debts.clear();
    await accounts.clear();
    await profileStore.clear();
  }
}

// NOTE: append patch - clearEverything already at bottom of class above

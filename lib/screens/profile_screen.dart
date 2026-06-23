// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:local_auth/local_auth.dart';
import '../database/hive_service.dart';
import '../models/user_profile.dart';
import '../utils/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();

  // ── ROAST GENERATOR ───────────────────────────────────────────────────────
  String _getRoast(double totalSpent, double totalBalance, int txCount) {
    if (totalBalance < 0)
      return '😈 Bro ur literally in the negatives. Touch grass and a job.';
    if (totalBalance < 500)
      return '💀 ₹${totalBalance.toStringAsFixed(0)} left? Even piggy banks feel sad for u.';
    if (txCount > 30)
      return '🤡 ${txCount} transactions?? Sir this is a finance app not ur diary.';
    if (totalSpent > 20000)
      return '🔥 Spent ₹${(totalSpent / 1000).toStringAsFixed(1)}k already? Economy needs u bestie 💸';
    if (totalSpent > totalBalance * 2)
      return '😭 U spent 2x ur balance. Financial literacy has left the chat.';
    if (txCount == 0)
      return '👻 No transactions yet? Either ur rich or ur scared to look.';
    if (totalBalance > 50000)
      return '🤑 Okay okay... who ARE you? Teach us your ways.';
    return '😐 Mid balance. Mid spending. Mid life. We move tho 🚶';
  }

  // ── EXPORT CSV ────────────────────────────────────────────────────────────
  Future<void> _exportCSV() async {
    final txs = HiveService.getTransactions();
    final buf = StringBuffer();
    buf.writeln('Date,Where,Category,Type,Amount,Account,Note');
    for (final tx in txs) {
      final date = DateFormat('yyyy-MM-dd').format(tx.date);
      final type = tx.isIncome ? 'Income' : 'Expense';
      buf.writeln(
          '$date,${tx.where},${tx.category},$type,${tx.amount},${tx.accountName},${tx.note}');
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '📋 CSV copied to clipboard! Paste in Excel/Sheets bestie.',
              style: GoogleFonts.spaceGrotesk()),
          backgroundColor: AppTheme.neonGreen.withOpacity(0.85),
        ),
      );
    }
  }

  // ── BIOMETRIC LOCK TOGGLE ─────────────────────────────────────────────────
  Future<void> _toggleLock(UserProfile profile) async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      if (!canCheck && !isSupported) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No biometrics found on this device 😅',
                  style: GoogleFonts.spaceGrotesk()),
              backgroundColor: AppTheme.neonRed,
            ),
          );
        }
        return;
      }
      final auth = await _localAuth.authenticate(
        localizedReason: 'Confirm it\'s you to toggle app lock 👆',
        options: const AuthenticationOptions(biometricOnly: false),
      );
      if (auth) {
        profile.appLockEnabled = !profile.appLockEnabled;
        await HiveService.saveProfile(profile);
        setState(() {});
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  profile.appLockEnabled
                      ? '🔐 App lock ON. Safe from ur nosy friends.'
                      : '🔓 App lock OFF. Living dangerously.',
                  style: GoogleFonts.spaceGrotesk()),
              backgroundColor: AppTheme.card,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Biometric error: $e', style: GoogleFonts.spaceGrotesk()),
            backgroundColor: AppTheme.neonRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveService.profileStore.listenable(),
      builder: (ctx, _, __) {
        final profile = HiveService.getProfile();
        final txs = HiveService.getTransactions();
        final accounts = HiveService.getAccounts();

        final totalBalance = accounts.fold(0.0, (s, a) => s + a.balance);
        final totalSpent =
            txs.where((t) => !t.isIncome).fold(0.0, (s, t) => s + t.amount);
        final totalEarned =
            txs.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);

        // Monthly spending (current month)
        final now = DateTime.now();
        final monthTxs = txs.where((t) =>
            !t.isIncome &&
            t.date.month == now.month &&
            t.date.year == now.year);
        final monthSpent = monthTxs.fold(0.0, (s, t) => s + t.amount);

        // Savings goal progress
        final goalProgress =
            (totalBalance / profile.savingsGoal).clamp(0.0, 1.0);

        // Category breakdown for chart
        final Map<String, double> catTotals = {};
        for (final tx in txs.where((t) => !t.isIncome)) {
          catTotals[tx.category] = (catTotals[tx.category] ?? 0) + tx.amount;
        }
        final sortedCats = catTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final topCats = sortedCats.take(5).toList();

        final fmt = NumberFormat.currency(
            locale: 'en_IN', symbol: '₹', decimalDigits: 0);
        final roast = _getRoast(totalSpent, totalBalance, txs.length);

        final List<Color> chartColors = [
          AppTheme.neonGreen,
          AppTheme.neonPurple,
          AppTheme.neonYellow,
          AppTheme.neonBlue,
          AppTheme.neonRed,
        ];

        return Scaffold(
          backgroundColor: AppTheme.bg,
          appBar: AppBar(
            title: Text('👤 My Profile',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.neonGreen, fontWeight: FontWeight.w900)),
            actions: [
              IconButton(
                icon: const Text('✏️', style: TextStyle(fontSize: 20)),
                onPressed: () => _showEditSheet(context, profile),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── AVATAR + NAME ──────────────────────────────────────────
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () => _showEditSheet(context, profile),
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.neonGreen.withOpacity(0.1),
                            border:
                                Border.all(color: AppTheme.neonGreen, width: 2),
                          ),
                          child: Center(
                            child: Text(profile.avatarEmoji,
                                style: const TextStyle(fontSize: 44)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(profile.name,
                          style: GoogleFonts.spaceGrotesk(
                              color: AppTheme.textPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text('Broke Or Not • Finance Tracker 💀',
                          style: GoogleFonts.spaceGrotesk(
                              color: AppTheme.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── ROAST CARD ─────────────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.neonRed.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: AppTheme.neonRed.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Text('🎤', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(roast,
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                                fontStyle: FontStyle.italic)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── STATS ROW ──────────────────────────────────────────────
                Row(children: [
                  _StatBox(
                      label: '📈 Total Earned',
                      value: fmt.format(totalEarned),
                      color: AppTheme.neonGreen),
                  const SizedBox(width: 10),
                  _StatBox(
                      label: '📉 Total Spent',
                      value: fmt.format(totalSpent),
                      color: AppTheme.neonRed),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  _StatBox(
                      label: '📅 This Month',
                      value: fmt.format(monthSpent),
                      color: AppTheme.neonYellow),
                  const SizedBox(width: 10),
                  _StatBox(
                      label: '🤝 Transactions',
                      value: '${txs.length} moves',
                      color: AppTheme.neonPurple),
                ]),
                const SizedBox(height: 20),

                // ── SAVINGS GOAL ───────────────────────────────────────────
                _SectionTitle('🎯 Savings Goal'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(fmt.format(totalBalance),
                              style: GoogleFonts.spaceGrotesk(
                                  color: AppTheme.neonGreen,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20)),
                          Text('of ${fmt.format(profile.savingsGoal)}',
                              style: GoogleFonts.spaceGrotesk(
                                  color: AppTheme.textMuted, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: goalProgress,
                          minHeight: 12,
                          backgroundColor: AppTheme.surface,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            goalProgress >= 1.0
                                ? AppTheme.neonGreen
                                : goalProgress > 0.5
                                    ? AppTheme.neonYellow
                                    : AppTheme.neonRed,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        goalProgress >= 1.0
                            ? '🎉 GOAL REACHED! U actually did it bestie!'
                            : goalProgress > 0.75
                                ? '👀 Almost there... don\'t blow it now!'
                                : goalProgress > 0.5
                                    ? '💪 Halfway there. Keep going king/queen!'
                                    : '😬 ${(goalProgress * 100).toStringAsFixed(0)}% done. We\'re not gonna talk about the rest.',
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.textMuted,
                            fontSize: 11,
                            fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── SPENDING PIE CHART ─────────────────────────────────────
                if (topCats.isNotEmpty) ...[
                  _SectionTitle('🍕 Where ur money DIES'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.cardBorder),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 50,
                              sections: topCats.asMap().entries.map((e) {
                                final pct = (e.value.value / totalSpent * 100);
                                return PieChartSectionData(
                                  color:
                                      chartColors[e.key % chartColors.length],
                                  value: e.value.value,
                                  title: '${pct.toStringAsFixed(0)}%',
                                  radius: 60,
                                  titleStyle: GoogleFonts.spaceGrotesk(
                                      color: AppTheme.bg,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Legend
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: topCats.asMap().entries.map((e) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color:
                                        chartColors[e.key % chartColors.length],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(e.value.key,
                                    style: GoogleFonts.spaceGrotesk(
                                        color: AppTheme.textSecondary,
                                        fontSize: 11)),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // ── ACCOUNT OVERVIEW ───────────────────────────────────────
                _SectionTitle('🏦 Account Overview'),
                const SizedBox(height: 10),
                ...accounts.map((a) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.cardBorder),
                      ),
                      child: Row(
                        children: [
                          Text(a.emoji, style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(a.name,
                                style: GoogleFonts.spaceGrotesk(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600)),
                          ),
                          Text(fmt.format(a.balance),
                              style: GoogleFonts.spaceGrotesk(
                                  color: a.balance >= 0
                                      ? AppTheme.neonGreen
                                      : AppTheme.neonRed,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15)),
                        ],
                      ),
                    )),
                const SizedBox(height: 20),

                // ── SETTINGS ──────────────────────────────────────────────
                _SectionTitle('⚙️ Settings'),
                const SizedBox(height: 10),
                _SettingsTile(
                  icon: '🔐',
                  title: 'App Lock',
                  subtitle: profile.appLockEnabled
                      ? 'Fingerprint enabled ✅'
                      : 'Tap to enable fingerprint/PIN',
                  trailing: Switch(
                    value: profile.appLockEnabled,
                    onChanged: (_) => _toggleLock(profile),
                    activeColor: AppTheme.neonGreen,
                  ),
                ),
                const SizedBox(height: 8),
                _SettingsTile(
                  icon: '📤',
                  title: 'Export Transactions',
                  subtitle: 'Copy CSV to clipboard → paste in Excel',
                  onTap: _exportCSV,
                ),
                const SizedBox(height: 8),
                _SettingsTile(
                  icon: '🎯',
                  title: 'Edit Savings Goal',
                  subtitle: 'Current: ${fmt.format(profile.savingsGoal)}',
                  onTap: () => _showGoalDialog(context, profile),
                ),
                const SizedBox(height: 32),

                // ── FOOTER INSULT ──────────────────────────────────────────
                Center(
                  child: Text(
                    'Made with 💀 and financial trauma\nv1.0.0 — Broke Or Not',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                        fontStyle: FontStyle.italic),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── EDIT PROFILE SHEET ────────────────────────────────────────────────────
  void _showEditSheet(BuildContext context, UserProfile profile) {
    final nameCtrl = TextEditingController(text: profile.name);
    String selectedEmoji = profile.avatarEmoji;
    final avatarEmojis = [
      '💀',
      '🤑',
      '😤',
      '🐷',
      '🦁',
      '🐉',
      '👑',
      '🤠',
      '😎',
      '🧠',
      '🫠',
      '👻'
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setInner) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('✏️ Edit Profile',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.neonGreen,
                      fontWeight: FontWeight.w900,
                      fontSize: 20)),
              const SizedBox(height: 16),
              Text('Pick ur avatar:',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textSecondary, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: avatarEmojis
                    .map((e) => GestureDetector(
                          onTap: () => setInner(() => selectedEmoji = e),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: selectedEmoji == e
                                  ? AppTheme.neonGreen.withOpacity(0.2)
                                  : AppTheme.card,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: selectedEmoji == e
                                      ? AppTheme.neonGreen
                                      : AppTheme.cardBorder),
                            ),
                            child: Center(
                                child: Text(e,
                                    style: const TextStyle(fontSize: 24))),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Your name',
                  hintText: 'Broke Legend, Rich Boi...',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    profile.name = nameCtrl.text.trim().isEmpty
                        ? 'Broke Legend'
                        : nameCtrl.text.trim();
                    profile.avatarEmoji = selectedEmoji;
                    await HiveService.saveProfile(profile);
                    Navigator.pop(context);
                  },
                  child: Text('Save 💾',
                      style: GoogleFonts.spaceGrotesk(
                          fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ── CLEAR ALL DIALOG ─────────────────────────────────────────────────────
  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.card,
        title: Text('💣 Nuclear Option',
            style: GoogleFonts.spaceGrotesk(
                color: AppTheme.neonRed, fontWeight: FontWeight.w900)),
        content: Text(
            'This deletes ALL transactions, accounts, debts and resets your profile.\n\nNo undo. No recovery. You sure about this?? 😱',
            style: GoogleFonts.spaceGrotesk(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Nah I changed my mind 😅',
                  style: GoogleFonts.spaceGrotesk())),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.neonRed,
                foregroundColor: AppTheme.bg),
            onPressed: () async {
              await HiveService.clearEverything();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Everything deleted 💀 Fresh start bestie.',
                      style: GoogleFonts.spaceGrotesk()),
                  backgroundColor: AppTheme.neonRed,
                ),
              );
            },
            child: Text('Yes DELETE everything 💣',
                style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  // ── GOAL DIALOG ───────────────────────────────────────────────────────────
  void _showGoalDialog(BuildContext context, UserProfile profile) {
    final ctrl =
        TextEditingController(text: profile.savingsGoal.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.card,
        title: Text('🎯 Set Savings Goal',
            style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary)),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary),
          decoration: const InputDecoration(
            labelText: 'Goal Amount (₹)',
            prefixIcon: Icon(Icons.currency_rupee),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.spaceGrotesk())),
          ElevatedButton(
            onPressed: () async {
              final val = double.tryParse(ctrl.text);
              if (val != null && val > 0) {
                profile.savingsGoal = val;
                await HiveService.saveProfile(profile);
              }
              Navigator.pop(context);
            },
            child: Text('Set Goal 🎯',
                style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

// ── WIDGETS ──────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.spaceGrotesk(
          color: AppTheme.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w700));
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatBox(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textMuted, fontSize: 10)),
            const SizedBox(height: 4),
            Text(value,
                style: GoogleFonts.spaceGrotesk(
                    color: color, fontWeight: FontWeight.w800, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDanger;
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor =
        isDanger ? AppTheme.neonRed.withOpacity(0.4) : AppTheme.cardBorder;
    final bgColor =
        isDanger ? AppTheme.neonRed.withOpacity(0.07) : AppTheme.card;
    final titleColor = isDanger ? AppTheme.neonRed : AppTheme.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.spaceGrotesk(
                          color: titleColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                  Text(subtitle,
                      style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.textMuted, fontSize: 11)),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else
              Icon(Icons.chevron_right,
                  color: isDanger ? AppTheme.neonRed : AppTheme.textMuted,
                  size: 18),
          ],
        ),
      ),
    );
  }
}

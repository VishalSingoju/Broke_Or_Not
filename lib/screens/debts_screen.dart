// lib/screens/debts_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../database/hive_service.dart';
import '../models/debt.dart';
import '../utils/app_theme.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveService.debts.listenable(),
      builder: (ctx, _, __) {
        final allDebts = HiveService.getDebts().where((d) => !d.isSettled).toList();
        final theyOweMe = allDebts.where((d) => d.theyOweMe).toList();
        final iOweThem = allDebts.where((d) => !d.theyOweMe).toList();

        final totalOwedToMe = HiveService.totalOwedToMe();
        final totalIOwe = HiveService.totalIOwe();
        final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

        return Scaffold(
          backgroundColor: AppTheme.bg,
          appBar: AppBar(
            title: Text('🤝 The Ledger of Truth',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.neonGreen, fontWeight: FontWeight.w900)),
            actions: [
              IconButton(
                icon: const Text('➕', style: TextStyle(fontSize: 22)),
                onPressed: () => _showAddDebtSheet(context),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AppTheme.neonGreen,
              tabs: [
                Tab(
                  child: Text('They Owe Me 😤\n${fmt.format(totalOwedToMe)}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.spaceGrotesk(fontSize: 12)),
                ),
                Tab(
                  child: Text('I Owe Them 😅\n${fmt.format(totalIOwe)}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.spaceGrotesk(fontSize: 12)),
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              // ── MEME BANNER ──
              if (allDebts.isNotEmpty)
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.neonBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.neonBlue.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Text('🏦', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(MemeText.getDebtMeme(),
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                                fontStyle: FontStyle.italic)),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _DebtList(
                        debts: theyOweMe,
                        emptyText:
                            'Nobody owes you anything!\nEither you\'re generous or friendless 😂',
                        color: AppTheme.neonGreen),
                    _DebtList(
                        debts: iOweThem,
                        emptyText:
                            'You don\'t owe anyone!\nClean hands, clean conscience 🧼',
                        color: AppTheme.neonRed),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddDebtSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const _AddDebtSheet(),
    );
  }
}

class _DebtList extends StatelessWidget {
  final List<Debt> debts;
  final String emptyText;
  final Color color;
  const _DebtList(
      {required this.debts, required this.emptyText, required this.color});

  @override
  Widget build(BuildContext context) {
    if (debts.isEmpty) {
      return Center(
        child: Text(emptyText,
            textAlign: TextAlign.center,
            style: GoogleFonts.spaceGrotesk(
                color: AppTheme.textMuted, fontSize: 15)),
      );
    }

    final fmt =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: debts.length,
      itemBuilder: (_, i) {
        final d = debts[i];
        final date = DateFormat('d MMM yyyy').format(d.date);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: color.withOpacity(0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Center(
                      child: Text(
                        d.personName.isNotEmpty
                            ? d.personName[0].toUpperCase()
                            : '?',
                        style: GoogleFonts.spaceGrotesk(
                            color: color,
                            fontWeight: FontWeight.w900,
                            fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.personName,
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 16)),
                        Text(date,
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                  Text(fmt.format(d.amount),
                      style: GoogleFonts.spaceGrotesk(
                          color: color,
                          fontWeight: FontWeight.w900,
                          fontSize: 18)),
                ],
              ),
              if (d.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('📝 ${d.note}',
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textSecondary, fontSize: 12)),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        await HiveService.settleDebt(d.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                d.theyOweMe
                                    ? '💸 Received! Finally they paid up 😤'
                                    : '✅ Debt cleared! You\'re free bestie 🎉',
                                style: GoogleFonts.spaceGrotesk()),
                            backgroundColor: AppTheme.neonGreen.withOpacity(0.8),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: color,
                        side: BorderSide(color: color),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: Text(
                          d.theyOweMe ? '✅ Mark Received' : '✅ Mark Paid',
                          style: GoogleFonts.spaceGrotesk(
                              fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => HiveService.deleteDebt(d.id),
                    icon: const Text('🗑️', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AddDebtSheet extends StatefulWidget {
  const _AddDebtSheet();

  @override
  State<_AddDebtSheet> createState() => _AddDebtSheetState();
}

class _AddDebtSheetState extends State<_AddDebtSheet> {
  final _nameCtrl = TextEditingController();
  final _amtCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _theyOweMe = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('📝 Log a Debt',
              style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.neonGreen,
                  fontWeight: FontWeight.w900,
                  fontSize: 20)),
          const SizedBox(height: 16),

          // WHO DIRECTION
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _theyOweMe = true),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _theyOweMe
                          ? AppTheme.neonGreen.withOpacity(0.15)
                          : AppTheme.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: _theyOweMe
                              ? AppTheme.neonGreen
                              : AppTheme.cardBorder),
                    ),
                    child: Center(
                      child: Text('😤 They owe me',
                          style: GoogleFonts.spaceGrotesk(
                              color: _theyOweMe
                                  ? AppTheme.neonGreen
                                  : AppTheme.textMuted,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _theyOweMe = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: !_theyOweMe
                          ? AppTheme.neonRed.withOpacity(0.15)
                          : AppTheme.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: !_theyOweMe
                              ? AppTheme.neonRed
                              : AppTheme.cardBorder),
                    ),
                    child: Center(
                      child: Text('😅 I owe them',
                          style: GoogleFonts.spaceGrotesk(
                              color: !_theyOweMe
                                  ? AppTheme.neonRed
                                  : AppTheme.textMuted,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _nameCtrl,
            style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Friend\'s Name 👤',
              hintText: 'Raju, Priya...',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _amtCtrl,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Amount (₹)',
              hintText: '0.00',
              prefixIcon: Icon(Icons.currency_rupee),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _noteCtrl,
            style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Note (optional) 📝',
              hintText: 'Movie tickets, lunch, etc.',
              prefixIcon: Icon(Icons.note_outlined),
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (_nameCtrl.text.trim().isEmpty) return;
                final amt = double.tryParse(_amtCtrl.text) ?? 0;
                if (amt <= 0) return;

                final debt = Debt(
                  id: const Uuid().v4(),
                  personName: _nameCtrl.text.trim(),
                  amount: amt,
                  note: _noteCtrl.text.trim(),
                  date: DateTime.now(),
                  theyOweMe: _theyOweMe,
                );
                await HiveService.saveDebt(debt);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _theyOweMe
                    ? AppTheme.neonGreen
                    : AppTheme.neonRed,
                foregroundColor: AppTheme.bg,
              ),
              child: Text(
                  _theyOweMe
                      ? '📝 Record — They owe me!'
                      : '📝 Record — I owe them!',
                  style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

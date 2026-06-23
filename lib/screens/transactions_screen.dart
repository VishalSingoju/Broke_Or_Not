// lib/screens/transactions_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../database/hive_service.dart';
import '../models/transaction.dart';
import '../utils/app_theme.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _filterCategory = 'All';

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveService.transactions.listenable(),
      builder: (ctx, _, __) {
        final allTxs = HiveService.getTransactions();
        final filtered = _filterCategory == 'All'
            ? allTxs
            : allTxs.where((t) => t.category == _filterCategory).toList();

        final totalSpent =
            allTxs.where((t) => !t.isIncome).fold(0.0, (s, t) => s + t.amount);
        final totalEarned =
            allTxs.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);

        final fmt = NumberFormat.currency(
            locale: 'en_IN', symbol: '₹', decimalDigits: 0);

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              title: Text('💸 All Transactions',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.neonGreen, fontWeight: FontWeight.w900)),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ── SUMMARY ROW ──
                  Row(
                    children: [
                      Expanded(
                          child: _StatCard(
                              label: '📈 Earned',
                              value: fmt.format(totalEarned),
                              color: AppTheme.neonGreen)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _StatCard(
                              label: '📉 Spent',
                              value: fmt.format(totalSpent),
                              color: AppTheme.neonRed)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ── CATEGORY FILTER ──
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ['All', ...MemeText.categories]
                          .map((c) => GestureDetector(
                                onTap: () =>
                                    setState(() => _filterCategory = c),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _filterCategory == c
                                        ? AppTheme.neonGreen.withOpacity(0.2)
                                        : AppTheme.card,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: _filterCategory == c
                                          ? AppTheme.neonGreen
                                          : AppTheme.cardBorder,
                                    ),
                                  ),
                                  child: Text(c,
                                      style: GoogleFonts.spaceGrotesk(
                                          fontSize: 12,
                                          color: _filterCategory == c
                                              ? AppTheme.neonGreen
                                              : AppTheme.textSecondary)),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── LIST ──
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'Nothing here!\nEither you\'re broke or you\'re lying 😂',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.spaceGrotesk(
                              color: AppTheme.textMuted, fontSize: 15),
                        ),
                      ),
                    )
                  else
                    ...filtered.map((tx) => _TxCard(tx: tx)),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatCard(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.textMuted, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value,
              style: GoogleFonts.spaceGrotesk(
                  color: color, fontWeight: FontWeight.w800, fontSize: 18)),
        ],
      ),
    );
  }
}

class _TxCard extends StatelessWidget {
  final AppTransaction tx;
  const _TxCard({required this.tx});

  @override
  Widget build(BuildContext context) {
    final fmt =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final date = DateFormat('d MMM yyyy • hh:mm a').format(tx.date);

    return GestureDetector(
      onLongPress: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: AppTheme.card,
            title: Text('Delete this? 🗑️',
                style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary)),
            content: Text('Balance will be reversed too. You sure bestie?',
                style: GoogleFonts.spaceGrotesk(color: AppTheme.textSecondary)),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text('Nah', style: GoogleFonts.spaceGrotesk())),
              TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text('Delete it 💀',
                      style:
                          GoogleFonts.spaceGrotesk(color: AppTheme.neonRed))),
            ],
          ),
        );
        if (confirm == true) await HiveService.deleteTransaction(tx);
      },
      child: Dismissible(
        key: Key(tx.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppTheme.neonRed.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text('🗑️', style: TextStyle(fontSize: 24)),
        ),
        confirmDismiss: (_) async {
          return await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  backgroundColor: AppTheme.card,
                  title: Text('Delete this? 😱',
                      style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.textPrimary)),
                  content: Text(
                      'This will also reverse the balance. U sure bestie?',
                      style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.textSecondary)),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text('Nah', style: GoogleFonts.spaceGrotesk())),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text('Delete it 🗑️',
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.neonRed))),
                  ],
                ),
              ) ??
              false;
        },
        onDismissed: (_) => HiveService.deleteTransaction(tx),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color:
                          (tx.isIncome ? AppTheme.neonGreen : AppTheme.neonRed)
                              .withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(tx.category.split(' ').first,
                          style: const TextStyle(fontSize: 20)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tx.where,
                            style: GoogleFonts.spaceGrotesk(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary)),
                        Text(tx.category,
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${tx.isIncome ? '+' : '-'}${fmt.format(tx.amount)}',
                        style: GoogleFonts.spaceGrotesk(
                          color: tx.isIncome
                              ? AppTheme.neonGreen
                              : AppTheme.neonRed,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(tx.accountName,
                          style: GoogleFonts.spaceGrotesk(
                              color: AppTheme.textMuted, fontSize: 10)),
                    ],
                  ),
                ],
              ),
              if (tx.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Text('📝', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text(tx.note,
                              style: GoogleFonts.spaceGrotesk(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12))),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Text(date,
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textMuted, fontSize: 10)),
            ],
          ),
        ),
      ), // Dismissible
    ); // GestureDetector
  }
}

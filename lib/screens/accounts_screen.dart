// lib/screens/accounts_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../database/hive_service.dart';
import '../models/account.dart';
import '../utils/app_theme.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveService.accounts.listenable(),
      builder: (ctx, _, __) {
        final accounts = HiveService.getAccounts();
        final fmt = NumberFormat.currency(
            locale: 'en_IN', symbol: '₹', decimalDigits: 0);
        final total = accounts.fold(0.0, (s, a) => s + a.balance);

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              title: Text('🏦 Accounts',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.neonGreen, fontWeight: FontWeight.w900)),
              actions: [
                IconButton(
                  icon: const Text('➕', style: TextStyle(fontSize: 22)),
                  onPressed: () => _showAddAccountDialog(context),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ── TOTAL ──
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.cardBorder),
                    ),
                    child: Column(
                      children: [
                        Text('💰 Total Across All Accounts',
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.textSecondary, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(fmt.format(total),
                            style: GoogleFonts.spaceGrotesk(
                                color: total >= 0
                                    ? AppTheme.neonGreen
                                    : AppTheme.neonRed,
                                fontSize: 34,
                                fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (accounts.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(40),
                      child: Center(
                        child: Column(
                          children: [
                            const Text('🏦', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 12),
                            Text(
                              'No accounts yet!\nAdd one using ➕ up there',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.spaceGrotesk(
                                  color: AppTheme.textMuted, fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...accounts.map((a) => _AccountCard(account: a)),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  static void _showAddAccountDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const _AddAccountSheet(),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final Account account;
  const _AccountCard({required this.account});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(
        locale: 'en_IN', symbol: '₹', decimalDigits: 2);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.neonGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(account.emoji,
                  style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(account.name,
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
                Text(account.type == 'cash' ? '💵 Cash' : '🏦 Bank Account',
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(fmt.format(account.balance),
                  style: GoogleFonts.spaceGrotesk(
                      color: account.balance >= 0
                          ? AppTheme.neonGreen
                          : AppTheme.neonRed,
                      fontWeight: FontWeight.w800,
                      fontSize: 17)),
              GestureDetector(
                onTap: () => _showAdjustDialog(context, account),
                child: Text('adjust ✏️',
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textMuted, fontSize: 11)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAdjustDialog(BuildContext context, Account account) {
    final ctrl = TextEditingController(text: account.balance.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.card,
        title: Text('Adjust Balance ✏️',
            style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary)),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary),
          decoration: InputDecoration(
            labelText: 'New Balance (₹)',
            prefixIcon: Padding(
              padding: const EdgeInsets.all(14),
              child: Text('₹',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.neonGreen, fontWeight: FontWeight.w800)),
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.spaceGrotesk())),
          ElevatedButton(
            onPressed: () async {
              final val = double.tryParse(ctrl.text);
              if (val != null) {
                account.balance = val;
                await account.save();
              }
              Navigator.pop(context);
            },
            child: Text('Save 💾', style: GoogleFonts.spaceGrotesk()),
          ),
        ],
      ),
    );
  }
}

class _AddAccountSheet extends StatefulWidget {
  const _AddAccountSheet();

  @override
  State<_AddAccountSheet> createState() => _AddAccountSheetState();
}

class _AddAccountSheetState extends State<_AddAccountSheet> {
  final _nameCtrl = TextEditingController();
  final _balCtrl = TextEditingController();
  String _selectedEmoji = '🏦';
  String _selectedType = 'bank';

  final List<String> _emojis = [
    '🏦', '💳', '💵', '💰', '🪙', '🏧', '💎', '🐷'
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('➕ Add Account',
              style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.neonGreen,
                  fontWeight: FontWeight.w900,
                  fontSize: 20)),
          const SizedBox(height: 20),

          // EMOJI PICKER
          Text('Pick a vibe:',
              style: GoogleFonts.spaceGrotesk(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            children: _emojis
                .map((e) => GestureDetector(
                      onTap: () => setState(() => _selectedEmoji = e),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(right: 8),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _selectedEmoji == e
                              ? AppTheme.neonGreen.withOpacity(0.2)
                              : AppTheme.card,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: _selectedEmoji == e
                                  ? AppTheme.neonGreen
                                  : AppTheme.cardBorder),
                        ),
                        child: Center(
                            child: Text(e,
                                style: const TextStyle(fontSize: 22))),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),

          // TYPE
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedType = 'bank'),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _selectedType == 'bank'
                          ? AppTheme.neonGreen.withOpacity(0.15)
                          : AppTheme.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: _selectedType == 'bank'
                              ? AppTheme.neonGreen
                              : AppTheme.cardBorder),
                    ),
                    child: Center(
                      child: Text('🏦 Bank',
                          style: GoogleFonts.spaceGrotesk(
                              color: _selectedType == 'bank'
                                  ? AppTheme.neonGreen
                                  : AppTheme.textMuted,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedType = 'cash'),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _selectedType == 'cash'
                          ? AppTheme.neonYellow.withOpacity(0.15)
                          : AppTheme.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: _selectedType == 'cash'
                              ? AppTheme.neonYellow
                              : AppTheme.cardBorder),
                    ),
                    child: Center(
                      child: Text('💵 Cash',
                          style: GoogleFonts.spaceGrotesk(
                              color: _selectedType == 'cash'
                                  ? AppTheme.neonYellow
                                  : AppTheme.textMuted,
                              fontWeight: FontWeight.w600)),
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
            decoration: InputDecoration(
              labelText: 'Account Name',
              hintText: 'SBI, HDFC, Wallet...',
              prefixIcon: Text('  $_selectedEmoji',
                  style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _balCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Current Balance (₹)',
              hintText: '0.00',
              prefixIcon: Icon(Icons.currency_rupee),
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (_nameCtrl.text.trim().isEmpty) return;
                final bal = double.tryParse(_balCtrl.text) ?? 0.0;
                final account = Account(
                  id: const Uuid().v4(),
                  name: _nameCtrl.text.trim(),
                  balance: bal,
                  emoji: _selectedEmoji,
                  type: _selectedType,
                );
                await HiveService.saveAccount(account);
                Navigator.pop(context);
              },
              child: Text('Add Account 🎉',
                  style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

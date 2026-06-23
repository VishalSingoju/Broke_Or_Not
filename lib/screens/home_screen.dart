// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../database/hive_service.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import '../utils/app_theme.dart';
import 'add_transaction_screen.dart';
import 'accounts_screen.dart';
import 'debts_screen.dart';
import 'transactions_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    _DashboardTab(),
    TransactionsScreen(),
    DebtsScreen(),
    AccountsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.cardBorder)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (i) => setState(() => _selectedIndex = i),
          items: const [
            BottomNavigationBarItem(
                icon: Text('🏠', style: TextStyle(fontSize: 22)),
                label: 'Home'),
            BottomNavigationBarItem(
                icon: Text('💸', style: TextStyle(fontSize: 22)),
                label: 'Transactions'),
            BottomNavigationBarItem(
                icon: Text('🤝', style: TextStyle(fontSize: 22)),
                label: 'Debts'),
            BottomNavigationBarItem(
                icon: Text('🏦', style: TextStyle(fontSize: 22)),
                label: 'Accounts'),
          ],
        ),
      ),
      floatingActionButton: _selectedIndex == 0 || _selectedIndex == 1
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
              ).then((_) => setState(() {})),
              backgroundColor: AppTheme.neonGreen,
              foregroundColor: AppTheme.bg,
              label: Text('+ Spend / Earn',
                  style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w800)),
              icon: const Text('💰', style: TextStyle(fontSize: 18)),
            )
          : null,
    );
  }
}

// ─── DASHBOARD TAB ────────────────────────────────────────────────────────────

class _DashboardTab extends StatefulWidget {
  const _DashboardTab();

  @override
  State<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<_DashboardTab> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveService.accounts.listenable(),
      builder: (ctx, _, __) {
        return ValueListenableBuilder(
          valueListenable: HiveService.transactions.listenable(),
          builder: (ctx, _, __) {
            final accounts = HiveService.getAccounts();
            final txs = HiveService.getTransactions();
            final totalBalance =
                accounts.fold(0.0, (sum, a) => sum + a.balance);
            final recentTxs = txs.take(5).toList();
            final txCount = txs.length;

            return CustomScrollView(
              slivers: [
                // ── APP BAR ──
                SliverAppBar(
                  expandedHeight: 0,
                  floating: true,
                  title: Row(
                    children: [
                      Text('💀', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 8),
                      Text('Broke Or Not',
                          style: GoogleFonts.spaceGrotesk(
                              color: AppTheme.neonGreen,
                              fontWeight: FontWeight.w900,
                              fontSize: 20)),
                    ],
                  ),
                  actions: [
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProfileScreen()),
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppTheme.neonGreen, width: 1.5),
                          color: AppTheme.neonGreen.withOpacity(0.1),
                        ),
                        child: ValueListenableBuilder(
                          valueListenable:
                              HiveService.profileStore.listenable(),
                          builder: (_, __, ___) {
                            final profile = HiveService.getProfile();
                            return Text(profile.avatarEmoji,
                                style: const TextStyle(fontSize: 18));
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // ── TOTAL BALANCE CARD ──
                      _TotalBalanceCard(total: totalBalance, txCount: txCount),
                      const SizedBox(height: 16),

                      // ── MEME BANNER (after 5 transactions) ──
                      if (txCount >= 5) ...[
                        _MemeBanner(txCount: txCount),
                        const SizedBox(height: 16),
                      ],

                      // ── ACCOUNT CHIPS ──
                      if (accounts.isNotEmpty) ...[
                        Text('💳 Your Accounts',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: AppTheme.textSecondary)),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 100,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: accounts.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (_, i) =>
                                _AccountMiniCard(account: accounts[i]),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── RECENT TRANSACTIONS ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('🕐 Recent Moves',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(color: AppTheme.textSecondary)),
                          if (txCount > 5)
                            Text('${txCount} total 💀',
                                style: GoogleFonts.spaceGrotesk(
                                    color: AppTheme.textMuted, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (recentTxs.isEmpty)
                        _EmptyState(
                            message:
                                'No transactions yet!\nAre you rich or just lazy? 😂')
                      else
                        ...recentTxs.map((tx) => _TxTile(tx: tx)),
                    ]),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ─── TOTAL BALANCE CARD ───────────────────────────────────────────────────────

class _TotalBalanceCard extends StatelessWidget {
  final double total;
  final int txCount;
  const _TotalBalanceCard({required this.total, required this.txCount});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: total >= 0
              ? [const Color(0xFF0F2A1E), const Color(0xFF1A3D2B)]
              : [const Color(0xFF2A0F0F), const Color(0xFF3D1A1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: total >= 0
              ? AppTheme.neonGreen.withOpacity(0.3)
              : AppTheme.neonRed.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('💰 Total Net Worth',
              style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          Text(fmt.format(total),
              style: GoogleFonts.spaceGrotesk(
                color: total >= 0 ? AppTheme.neonGreen : AppTheme.neonRed,
                fontSize: 38,
                fontWeight: FontWeight.w900,
              )),
          const SizedBox(height: 8),
          Text(MemeText.getBalanceQuip(total),
              style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}

// ─── MEME BANNER ──────────────────────────────────────────────────────────────

class _MemeBanner extends StatelessWidget {
  final int txCount;
  const _MemeBanner({required this.txCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.neonYellow.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.neonYellow.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Text('🤡', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$txCount transactions done bro.',
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.neonYellow,
                        fontWeight: FontWeight.w800,
                        fontSize: 13)),
                const SizedBox(height: 2),
                Text(MemeText.getSpendingMeme(),
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── ACCOUNT MINI CARD ────────────────────────────────────────────────────────

class _AccountMiniCard extends StatelessWidget {
  final Account account;
  const _AccountMiniCard({required this.account});

  @override
  Widget build(BuildContext context) {
    final fmt =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(account.emoji, style: const TextStyle(fontSize: 24)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(account.name,
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textSecondary, fontSize: 12),
                  overflow: TextOverflow.ellipsis),
              Text(fmt.format(account.balance),
                  style: GoogleFonts.spaceGrotesk(
                      color: account.balance >= 0
                          ? AppTheme.neonGreen
                          : AppTheme.neonRed,
                      fontWeight: FontWeight.w800,
                      fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── TX TILE ──────────────────────────────────────────────────────────────────

class _TxTile extends StatelessWidget {
  final AppTransaction tx;
  const _TxTile({required this.tx});

  @override
  Widget build(BuildContext context) {
    final fmt =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final date = DateFormat('MMM d, hh:mm a').format(tx.date);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (tx.isIncome ? AppTheme.neonGreen : AppTheme.neonRed)
                  .withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(tx.category.split(' ').first,
                  style: const TextStyle(fontSize: 18)),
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
                        color: AppTheme.textPrimary,
                        fontSize: 14),
                    overflow: TextOverflow.ellipsis),
                Text('${tx.accountName} • $date',
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
          Text(
            '${tx.isIncome ? '+' : '-'}${fmt.format(tx.amount)}',
            style: GoogleFonts.spaceGrotesk(
              color: tx.isIncome ? AppTheme.neonGreen : AppTheme.neonRed,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── EMPTY STATE ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Text(message,
            textAlign: TextAlign.center,
            style: GoogleFonts.spaceGrotesk(
                color: AppTheme.textMuted, fontSize: 15)),
      ),
    );
  }
}

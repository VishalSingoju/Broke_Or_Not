// lib/screens/add_transaction_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../database/hive_service.dart';
import '../models/transaction.dart';
import '../utils/app_theme.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _whereCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  bool _isIncome = false;
  DateTime _selectedDate = DateTime.now();
  String? _selectedAccountId;
  String? _selectedAccountName;
  String _selectedCategory = '🤔 Other';

  @override
  void dispose() {
    _amountCtrl.dispose();
    _whereCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.neonGreen),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _selectedDate = d);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bro pick an account first 🤦',
              style: GoogleFonts.spaceGrotesk()),
          backgroundColor: AppTheme.neonRed,
        ),
      );
      return;
    }

    final tx = AppTransaction(
      id: const Uuid().v4(),
      amount: double.parse(_amountCtrl.text.trim()),
      where: _whereCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
      date: _selectedDate,
      accountId: _selectedAccountId!,
      accountName: _selectedAccountName!,
      isIncome: _isIncome,
      category: _isIncome ? '💰 Income' : _selectedCategory,
    );

    final error = await HiveService.saveTransaction(tx);

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error, style: GoogleFonts.spaceGrotesk()),
          backgroundColor: AppTheme.neonRed,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            _isIncome ? MemeText.getRichMessage() : MemeText.getSpendingMeme(),
            style: GoogleFonts.spaceGrotesk()),
        backgroundColor:
            _isIncome ? AppTheme.neonGreen.withOpacity(0.8) : AppTheme.card,
        duration: const Duration(seconds: 2),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final accounts = HiveService.getAccounts();
    final fmt = DateFormat('EEE, d MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isIncome ? '💰 Add Income' : '💸 Add Expense'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── INCOME / EXPENSE TOGGLE ──
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isIncome = false),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: !_isIncome
                                ? AppTheme.neonRed.withOpacity(0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                            border: !_isIncome
                                ? Border.all(color: AppTheme.neonRed)
                                : null,
                          ),
                          child: Center(
                            child: Text('💸 Expense',
                                style: GoogleFonts.spaceGrotesk(
                                    fontWeight: FontWeight.w700,
                                    color: !_isIncome
                                        ? AppTheme.neonRed
                                        : AppTheme.textMuted)),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isIncome = true),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: _isIncome
                                ? AppTheme.neonGreen.withOpacity(0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                            border: _isIncome
                                ? Border.all(color: AppTheme.neonGreen)
                                : null,
                          ),
                          child: Center(
                            child: Text('💰 Income',
                                style: GoogleFonts.spaceGrotesk(
                                    fontWeight: FontWeight.w700,
                                    color: _isIncome
                                        ? AppTheme.neonGreen
                                        : AppTheme.textMuted)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── AMOUNT ──
              TextFormField(
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800),
                decoration: InputDecoration(
                  labelText: 'Amount (₹)',
                  hintText: '0.00',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text('₹',
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.neonGreen,
                            fontSize: 18,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Bruh enter an amount 🤦';
                  if (double.tryParse(v) == null)
                    return 'That\'s not a number lol';
                  if (double.parse(v) <= 0)
                    return 'Amount must be positive bestie';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── WHERE ──
              TextFormField(
                controller: _whereCtrl,
                style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Where? 🤔',
                  hintText: 'Swiggy, Petrol, Netflix...',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Where did it go?? 👀' : null,
              ),
              const SizedBox(height: 16),

              // ── NOTE ──
              TextFormField(
                controller: _noteCtrl,
                style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Note (optional) 📝',
                  hintText: 'Impulse buy again...',
                  prefixIcon: Icon(Icons.note_outlined),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // ── ACCOUNT SELECTOR ──
              _SectionLabel(label: '🏦 Which Account?'),
              const SizedBox(height: 8),
              if (accounts.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: AppTheme.neonRed.withOpacity(0.3)),
                  ),
                  child: Text(
                      'No accounts set up yet! Go add one first bruh 😭',
                      style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.textSecondary)),
                )
              else
                Wrap(
                  spacing: 8,
                  children: accounts
                      .map((a) => GestureDetector(
                            onTap: () => setState(() {
                              _selectedAccountId = a.id;
                              _selectedAccountName = a.name;
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: _selectedAccountId == a.id
                                    ? AppTheme.neonGreen.withOpacity(0.15)
                                    : AppTheme.card,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _selectedAccountId == a.id
                                      ? AppTheme.neonGreen
                                      : AppTheme.cardBorder,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(a.emoji,
                                      style: const TextStyle(fontSize: 16)),
                                  const SizedBox(width: 6),
                                  Text(a.name,
                                      style: GoogleFonts.spaceGrotesk(
                                          color: _selectedAccountId == a.id
                                              ? AppTheme.neonGreen
                                              : AppTheme.textPrimary,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ))
                      .toList(),
                ),
              const SizedBox(height: 16),

              // ── CATEGORY (only for expense) ──
              if (!_isIncome) ...[
                _SectionLabel(label: '🏷️ Category'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MemeText.categories
                      .where((c) => c != '💰 Income')
                      .map((c) => GestureDetector(
                            onTap: () => setState(() => _selectedCategory = c),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: _selectedCategory == c
                                    ? AppTheme.neonPurple.withOpacity(0.2)
                                    : AppTheme.card,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _selectedCategory == c
                                      ? AppTheme.neonPurple
                                      : AppTheme.cardBorder,
                                ),
                              ),
                              child: Text(c,
                                  style: GoogleFonts.spaceGrotesk(
                                      fontSize: 12,
                                      color: _selectedCategory == c
                                          ? AppTheme.neonPurple
                                          : AppTheme.textSecondary)),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
              ],

              // ── DATE PICKER ──
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Row(
                    children: [
                      const Text('📅', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Date',
                              style: GoogleFonts.spaceGrotesk(
                                  color: AppTheme.textMuted, fontSize: 12)),
                          Text(fmt.format(_selectedDate),
                              style: GoogleFonts.spaceGrotesk(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right,
                          color: AppTheme.textMuted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // ── SAVE BUTTON ──
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isIncome ? AppTheme.neonGreen : AppTheme.neonRed,
                    foregroundColor: AppTheme.bg,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    _isIncome
                        ? '💰 Add Income (let\'s gooo!)'
                        : '💸 Record Damage',
                    style: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Text(label,
      style: GoogleFonts.spaceGrotesk(
          color: AppTheme.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600));
}

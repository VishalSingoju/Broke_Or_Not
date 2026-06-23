// lib/utils/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─── COLORS ──────────────────────────────────────────────────────────────
  static const Color bg = Color(0xFF0D0D0D);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color card = Color(0xFF222222);
  static const Color cardBorder = Color(0xFF2E2E2E);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color neonRed = Color(0xFFFF3B5C);
  static const Color neonYellow = Color(0xFFFFE500);
  static const Color neonPurple = Color(0xFFB24BF3);
  static const Color neonBlue = Color(0xFF00D4FF);
  static const Color textPrimary = Color(0xFFF0F0F0);
  static const Color textSecondary = Color(0xFF888888);
  static const Color textMuted = Color(0xFF444444);

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: neonGreen,
          secondary: neonYellow,
          surface: surface,
          error: neonRed,
        ),
        textTheme: GoogleFonts.spaceGroteskTextTheme(
          const TextTheme(
            displayLarge: TextStyle(
                color: textPrimary, fontWeight: FontWeight.w900, fontSize: 36),
            displayMedium: TextStyle(
                color: textPrimary, fontWeight: FontWeight.w800, fontSize: 28),
            headlineMedium: TextStyle(
                color: textPrimary, fontWeight: FontWeight.w700, fontSize: 22),
            titleLarge: TextStyle(
                color: textPrimary, fontWeight: FontWeight.w700, fontSize: 18),
            bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
            bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: bg,
          elevation: 0,
          titleTextStyle: GoogleFonts.spaceGrotesk(
            color: neonGreen,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
          iconTheme: const IconThemeData(color: neonGreen),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: cardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: neonGreen, width: 2),
          ),
          labelStyle: const TextStyle(color: textSecondary),
          hintStyle: const TextStyle(color: textMuted),
          prefixIconColor: neonGreen,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: neonGreen,
            foregroundColor: bg,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.spaceGrotesk(
                fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: surface,
          selectedItemColor: neonGreen,
          unselectedItemColor: textMuted,
          type: BottomNavigationBarType.fixed,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: card,
          selectedColor: neonGreen.withOpacity(0.2),
          labelStyle: const TextStyle(color: textPrimary, fontSize: 13),
          side: const BorderSide(color: cardBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        useMaterial3: true,
      );
}

// ─── MEME UTILS ──────────────────────────────────────────────────────────────

class MemeText {
  static final List<String> _spendingMemes = [
    "Again?? Who do u think u are, Elon Musk? 🚀",
    "Bro really said 'treat yourself' every single day 💀",
    "Your wallet is crying in the corner rn 😭",
    "Spending money like you printed it yourself 🖨️",
    "The audacity. The AUDACITY. 👁️👄👁️",
    "Bestie your bank account needs therapy 🛋️",
    "Money go brr... out the door 💸💸💸",
    "Financial advisor has LEFT the chat 📵",
    "Sir/Ma'am this is a Wendy's, not a budget plan 🍔",
    "You and your wallet are in a toxic relationship 💔",
    "The economy is crashing? Nah just your savings 📉",
    "Your ancestors died for THIS?? 🫠",
  ];

  static final List<String> _brokeMessages = [
    "Bro ur literally built different (broke different) 💀",
    "Ramen szn has arrived 🍜",
    "Who needs savings when you have VIBES 🌊",
    "Your net worth is a personality trait at this point 😭",
    "Living like it's the last day... every day 🎉",
  ];

  static final List<String> _richMessages = [
    "Okay okay getting those bags 💰",
    "Look at you adding MONEY like a main character 😎",
    "Cash money secured 🤑",
    "The bag is being secured, I see you 👀",
    "Financial glow-up unlocked ✨",
  ];

  static final List<String> _debtMemes = [
    "Your friends owe you more than they owe their moms 😤",
    "Being the homie bank since forever 🏦",
    "IOU culture is real and YOU started it 📝",
    "Unpaid debts are just delayed betrayals 🔪 (jk)",
    "Your friends treat you like a PayTM wallet 😤",
  ];

  static String getSpendingMeme() {
    _spendingMemes.shuffle();
    return _spendingMemes.first;
  }

  static String getBrokeMessage() {
    _brokeMessages.shuffle();
    return _brokeMessages.first;
  }

  static String getRichMessage() {
    _richMessages.shuffle();
    return _richMessages.first;
  }

  static String getDebtMeme() {
    _debtMemes.shuffle();
    return _debtMemes.first;
  }

  static String getBalanceQuip(double balance) {
    if (balance < 0) return "You're literally in negative?? Main character moment 💀";
    if (balance < 500) return "Bro is running on fumes 🪫";
    if (balance < 2000) return "Surviving, not thriving 😐";
    if (balance < 10000) return "Mid balance energy but we move 🚶";
    if (balance < 50000) return "Okay not bad not bad 👀";
    return "Bestie is LOADED. Who are you?? 💰👑";
  }

  static List<String> categories = [
    '🍕 Food',
    '🚗 Transport',
    '🛍️ Shopping',
    '🎮 Fun',
    '💊 Health',
    '📚 Education',
    '🏠 Housing',
    '⚡ Bills',
    '✈️ Travel',
    '💰 Income',
    '🎁 Gift',
    '🤔 Other',
  ];
}

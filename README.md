# 💀 Broke Or Not — Your Meme-Powered Finance Tracker

> *"Again? Who do u think u are, Elon Musk?"*

A dark, funny, meme-filled personal finance tracker built with Flutter + Hive.
Because tracking money should at least be entertaining while you cry. 😭

---

## 📱 Features

| Feature | Status | Description |
|---------|--------|-------------|
| 💸 Transactions | ✅ | Add spend/income with amount, where, note, date, account |
| 🏦 Accounts | ✅ | Multiple bank accounts + cash, with live balances |
| 🤝 Debts | ✅ | Track who owes you & who you owe (no interest, bestie) |
| 🤡 Meme Mode | ✅ | Auto-triggered roasts after 5+ transactions |
| 📊 Dashboard | ✅ | Total balance, per-account breakdown, recent transactions |
| 🗑️ Delete & Reverse | ✅ | Swipe to delete; balance auto-corrects |
| 🏷️ Categories | ✅ | 11 categories with emoji |
| 🌑 Dark Theme | ✅ | Full neon-on-black design |

---

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK 3.0+  
- Dart 3.0+
- Android Studio / VS Code with Flutter extension

### Step 1 — Clone & Install

```bash
# Navigate to the project folder
cd broke_or_not

# Get dependencies
flutter pub get
```

### Step 2 — Generate Hive Adapters

The `.g.dart` files are already included (pre-generated). If you modify the models, regenerate them:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Step 3 — Run the App

```bash
# On connected Android device or emulator
flutter run

# Build APK for release
flutter build apk --release
```

### Step 4 — Install APK

```bash
# Find your APK at:
build/app/outputs/flutter-apk/app-release.apk

# Install via ADB:
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## 📂 Project Structure

```
lib/
├── main.dart                    # App entry, Hive init
├── models/
│   ├── account.dart             # Account model + Hive type
│   ├── account.g.dart           # Generated adapter
│   ├── transaction.dart         # Transaction model
│   ├── transaction.g.dart       # Generated adapter
│   ├── debt.dart                # Debt model
│   └── debt.g.dart              # Generated adapter
├── database/
│   └── hive_service.dart        # All Hive CRUD operations
├── screens/
│   ├── home_screen.dart         # Dashboard + bottom nav
│   ├── add_transaction_screen.dart  # Add income/expense
│   ├── transactions_screen.dart     # Full tx list with filters
│   ├── accounts_screen.dart         # Account management
│   └── debts_screen.dart            # Debt tracker (they owe me / I owe them)
└── utils/
    └── app_theme.dart           # Dark theme + meme text generator
```

---

## 🎨 Design

- **Colors**: Neon green `#00FF88` / Neon red `#FF3B5C` on pitch black `#0D0D0D`
- **Font**: Space Grotesk (chunky, bold, a little unhinged)
- **Vibe**: Dark hacker + broke college student + meme lord

---

## 📦 Dependencies

```yaml
hive: ^2.2.3              # NoSQL local database
hive_flutter: ^1.1.0      # Flutter bindings for Hive
fl_chart: ^0.68.0         # Charts (ready for future pie charts)
intl: ^0.19.0             # Currency formatting (₹)
uuid: ^4.3.3              # Unique IDs for records
local_auth: ^2.1.8        # Biometric lock (AndroidManifest included)
google_fonts: ^6.1.0      # Space Grotesk font
flutter_animate: ^4.5.0   # Smooth animations
```

---

## 🔮 Future Additions (PRs welcome)

- [ ] 📊 Pie chart by category (fl_chart is already installed!)
- [ ] 🔐 Biometric lock on app open (local_auth is installed!)
- [ ] 🔔 Monthly spending report
- [ ] 📤 Export to CSV (for your CA uncle 😅)
- [ ] 🌈 Budget limits per category

---

## ⚠️ Notes

- All data is stored **locally** on device using Hive
- No internet connection required
- No data is sent anywhere (unlike your money 😂)
- Currency is set to **INR (₹)** — change `locale: 'en_IN'` in `app_theme.dart` if needed

---

*Built with Flutter 💙 and existential dread about money 💀*

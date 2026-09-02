# 🥑 FreshKeeper - Smart Food & Expiry Tracker

[![Flutter Version](https://img.shields.io/badge/Flutter-3.x%2B-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart Version](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-4CAF50)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Privacy](https://img.shields.io/badge/Privacy-100%25%20Offline-blue.svg)](README.md)

**FreshKeeper** is an intuitive, privacy-first mobile application designed to help households track food expiration dates, eliminate food waste, save money, and cook delicious meals using ingredients already in their kitchen.

---

## ✨ Key Features

### 🧊 1. Multi-Location Storage (Fridge, Freezer, Pantry)
- Organize groceries into 3 distinct compartments:
  - **Fridge 🧊:** Daily essentials (Milk, Eggs, Vegetables, Leftovers).
  - **Freezer ❄️:** Long-term storage (Meat, Fish, Frozen goods).
  - **Pantry 🥫:** Dry and ambient goods (Bread, Rice, Pasta, Spices).
- Fast multi-level filtering on the Home Screen by location and category.

### ⏳ 2. Kitchen Pulse & Live Expiry Tracking
- Real-time dashboard showing the freshness status of your kitchen inventory.
- Visual color-coded indicators:
  - 🟢 **Fresh:** Safe with plenty of shelf life remaining.
  - 🟡 **Expiring Soon:** 3 days or less remaining — time to cook!
  - 🔴 **Overdue / Expired:** Needs prompt attention.
- Mark items as used with a single tap (with instant **Undo** capability).

### 🍳 3. Smart Recipe Matcher Engine
- **22+ Built-in Starter Recipes:** Handcrafted recipes tailored for everyday ingredients (Omelettes, Soups, Pasta, Stir-fries, Toasts, Pancakes, and more).
- **Ingredient Match Ratio:** Dynamically calculates which recipes you can cook right now with what is in stock.
- **Custom Recipe Builder:** Create, save, and manage your own family recipes with persistent offline storage.
- **Instant Search & Filter:** Filter recipes by "Ready To Cook", "My Recipes", or search by title and ingredient.

### ⚡ 4. Intelligent Auto-Expiry Presets
- Automatic shelf-life estimation based on food category and storage location.
- Quick date adjustment chips (`+3 Days`, `+1 Week`, `+2 Weeks`, `+1 Month`, `+3 Months`) + full calendar picker.

### 🔔 5. Local Push Reminders (No Cloud Required)
- Background local notifications scheduled before items expire.
- Play Store policy compliant (uses non-intrusive, battery-friendly alarms).

### 🔒 6. 100% Offline & Data Privacy
- Zero accounts, zero login screens, and zero trackers.
- All inventory and recipe data stays exclusively on your local device.

### 📋 7. Easy JSON Backup & Restore
- Export your entire inventory to formatted JSON with one tap.
- Easily restore your data when switching phones or resetting.

---

## 🛠️ Tech Stack & Architecture

- **Framework:** [Flutter](https://flutter.dev) (Material 3 Design)
- **Language:** [Dart](https://dart.dev)
- **State Management:** `ChangeNotifier` + `ListenableBuilder` (reactive, clean & lightweight)
- **Local Persistence:** `shared_preferences` (JSON serialization with backward compatibility)
- **Notifications:** `flutter_local_notifications` + `timezone`
- **Typography & Styling:** Google Fonts (`Space Grotesk`, `Inter`, `JetBrains Mono`)

---

## 📁 Project Structure

```text
lib/
├── app.dart                   # Root MaterialApp configuration & theme setup
├── main.dart                  # Entry point, global theme colors & typography
├── data/
│   └── food_store.dart        # Core reactive store, persistence & backup engine
├── models/
│   └── food_item.dart         # FoodItem model, StorageLocation & smart shelf-life
├── screens/
│   ├── alerts_screen.dart     # Dedicated screen for urgent & expiring items
│   ├── food_form.dart         # Add / Edit food form with smart date defaults
│   ├── home_screen.dart       # Dashboard, kitchen pulse & multi-filter inventory
│   ├── profile_screen.dart    # Kitchen snapshot, backup export/restore & settings
│   ├── recipe_detail.dart     # Step-by-step cooking guide & ingredient checklist
│   ├── recipes_screen.dart    # Smart recipe engine & custom recipe manager
│   └── shell_screen.dart      # Bottom navigation shell with badges
├── services/
│   └── notification_service.dart # Local notification scheduling & permissions
└── widgets/
    └── food_widgets.dart      # Custom reusable tickets, badges & chips
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version 3.4.0 or higher)
- [Android Studio](https://developer.android.com/studio) or [VS Code](https://code.visualstudio.com/) with Flutter extension
- An Android physical device or emulator

### Installation & Run

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/freshkeeper.git
   cd freshkeeper
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run unit & widget tests:**
   ```bash
   flutter test
   ```

4. **Launch the application:**
   ```bash
   flutter run
   ```

---

## 📦 Building for Google Play Store

For detailed step-by-step instructions on creating a release keystore, building an Android App Bundle (`.aab`), and configuring the Google Play Console, check out our **[Google Play Store Publishing Guide](PLAY_STORE_GUIDE.md)**.

```bash
# Generate release App Bundle
flutter build appbundle --release
```

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

# PocketKhata 💰

**PocketKhata** is an offline-first personal finance management application built with Flutter. It helps users track daily income and expenses, manage borrowed and lent money (Udhaar), record repayments, and monitor their financial balance.

The application uses SQLite for local data storage, allowing users to manage their finances without requiring an internet connection.

## ✨ Features

### Financial Management

- Track daily income and expenses.
- Organize transactions using categories.
- Add, update, and delete transactions.
- View transaction history.
- Monitor income, expenses, and available balance.

### Udhaar Management

- Record money lent to others.
- Record money borrowed from others.
- Track repayments.
- Calculate total repaid and remaining amounts.
- Automatically mark Udhaar as settled when fully repaid.

### Settings

- Set an initial opening balance.
- Configure the preferred currency.
- Store application settings locally.

### Dashboard

- View current financial balance.
- See income and expense summaries.
- View recent transactions.
- Monitor lent and borrowed amounts.

> Note: The database and Provider foundation have been implemented. UI screens and feature integration are under development.

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Programming language |
| SQLite | Local database |
| SQFlite | SQLite integration in Flutter |
| Provider | State management |

## 🏗️ Project Architecture

PocketKhata follows a layered architecture to separate UI, state management, business logic, and database operations.

```text
lib/
│
├── core/
│   ├── constants/
│   │   └── app_colors.dart
│   └── theme/
│       └── app_theme.dart
│
├── database/
│   └── database_helper.dart
│
├── models/
│   ├── category_model.dart
│   ├── transaction_model.dart
│   ├── udhaar_model.dart
│   ├── repayment_model.dart
│   └── settings_model.dart
│
├── providers/
│   ├── category_provider.dart
│   ├── transaction_provider.dart
│   ├── udhaar_provider.dart
│   ├── repayment_provider.dart
│   └── settings_provider.dart
│
├── screens/
│
├── widgets/
│
└── main.dart
```

### Data Flow

```text
User Interface
      ↓
   Provider
      ↓
 DatabaseHelper
      ↓
    SQLite
```

- **Models:** Represent application data.
- **Providers:** Manage application state and communicate with the database.
- **DatabaseHelper:** Handles SQLite operations.
- **Screens and Widgets:** Display information and handle user interactions.

## 🗄️ Database Structure

PocketKhata uses SQLite with the following tables:

| Table | Description |
|---|---|
| `categories` | Stores income and expense categories |
| `transactions` | Stores income and expense records |
| `udhaar` | Stores lent and borrowed money records |
| `repayments` | Stores repayment records |
| `settings` | Stores opening balance and currency |

### Database Highlights

- Foreign key constraints maintain relational integrity.
- Categories use soft deletion.
- Udhaar records are retained after settlement.
- Repayments are handled using SQLite transactions.
- Repayment validation prevents overpayment.
- Monetary values are stored as integer paisa to avoid floating-point precision issues.

## 📊 Financial Balance Calculation

The application's financial balance follows this formula:

```text
Current Balance =
    Opening Balance
  + Total Income
  - Total Expenses
  - Money Lent
  + Repayments Received
  + Money Borrowed
  - Repayments Paid
```

The opening balance is maintained separately and is not counted as income.

## 🚀 Getting Started

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android SDK or another supported Flutter platform

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/YOUR_USERNAME/pocket-khata.git
```

**2. Navigate to the project directory**

```bash
cd pocket-khata
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Run the application**

```bash
flutter run
```

## 📦 Dependencies

The main packages used in this project include:

- [provider](https://pub.dev/packages/provider) — State management.
- [sqflite](https://pub.dev/packages/sqflite) — SQLite database integration.
- [path](https://pub.dev/packages/path) — Database file path management.

## 🔒 Data Storage

PocketKhata uses a local SQLite database to store financial records.

- No internet connection is required for local database operations.
- Financial records remain stored on the device.
- The application does not currently depend on Firebase or cloud synchronization.

## 🎯 Project Goal

The goal of PocketKhata is to provide a simple, reliable, and user-friendly way to manage personal finances without depending on an internet connection.

## 👨‍💻 Developer

Developed as a Flutter application project.

**PocketKhata — Track. Manage. Grow.**

---

*Built with Flutter ❤️*
# FinTrack - Personal Finance Management App 💰

[![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)](https://dart.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A comprehensive, offline-first personal finance management application built with Flutter. Track your accounts, expenses, budgets, loans, and projects all in one place with a beautiful Material 3 UI.

## ✨ Features

### 📊 Core Features (11/11 Complete)

1. **Account Management** 💳
   - Multi-account support (Cash, Bank, Credit Card, Mobile Wallet)
   - Account transfers with atomic transactions
   - Real-time balance calculation
   - Credit card specific fields

2. **Expense Tracking** 🛒
   - Record expenses with categories and accounts
   - Date grouping with daily totals
   - Recurring expense support
   - Filter by category, account, or date range

3. **Budget Management** 🎯
   - Set budgets for expense categories
   - Period-based budgeting (monthly, yearly)
   - Real-time usage tracking
   - Color-coded progress indicators
   - Budget exceeded alerts

4. **Loan Management** 💸
   - Track loans given and taken
   - Repayment tracking with overpayment prevention
   - Interest payment tracking
   - Automatic loan closure
   - Due date reminders

5. **Project Management** 📁
   - Track projects with payments and expenses
   - Calculate project profitability
   - Client linkage

6. **Category Management** 🏷️
   - Hierarchical category structure
   - Three types: Expense, Income, Both
   - Color coding
   - Parent-child relationships

7. **Contact & Client Management** 👥
   - Manage contacts for loans
   - Manage clients for projects
   - Store contact information
   - Search functionality

8. **Dashboard** 📈
   - Total balance summary
   - Monthly expense tracking
   - Budget status overview
   - Active loan summaries
   - Quick actions

9. **Reports** 📊
   - Expense summary with monthly comparison
   - Budget performance metrics
   - Account summary
   - Real-time calculations

10. **Notifications** 🔔
    - Budget exceeded alerts
    - Budget warning notifications
    - Loan due soon reminders
    - Loan overdue alerts

## 🏗️ Architecture

This project follows **Clean Architecture** principles with three distinct layers:

```
lib/
├── core/                    # Core utilities and constants
│   ├── constants/          # App-wide constants
│   ├── database/           # Database helper
│   ├── error/              # Error handling
│   └── router/             # Navigation
│
├── features/               # Feature modules
│   ├── account/
│   │   ├── domain/        # Entities, repositories, use cases
│   │   ├── data/          # Models, data sources, repository impl
│   │   └── presentation/  # Providers, screens
│   ├── expense/
│   ├── budget/
│   ├── loan/
│   ├── category/
│   ├── contact/
│   ├── client/
│   ├── project/
│   ├── dashboard/
│   ├── reports/
│   └── notifications/
│
└── main.dart              # App entry point
```

### Tech Stack

- **Framework**: Flutter 3.0+
- **Language**: Dart 3.0+
- **State Management**: Riverpod
- **Database**: sqflite (local SQLite)
- **Routing**: go_router
- **Error Handling**: dartz (Either pattern)
- **ID Generation**: uuid
- **Design**: Material 3

### Design Patterns

- Clean Architecture
- Repository Pattern
- Use Case Pattern
- Provider Pattern
- Stream Pattern
- Derived Data (calculated on-the-fly)

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- Android Studio / VS Code with Flutter extensions
- iOS development tools (for iOS builds)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/fin_track.git
   cd fin_track
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   # For development
   flutter run

   # For specific device
   flutter run -d <device_id>

   # For release build
   flutter run --release
   ```

### Building

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle:**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

## 📱 Usage

See [USER_GUIDE.md](USER_GUIDE.md) for detailed usage instructions.

### Quick Start

1. **Create an Account**: Start by adding your first account (cash, bank, etc.)
2. **Add Categories**: Set up expense categories to organize your spending
3. **Set Budgets**: Create budgets for your categories to track spending limits
4. **Record Expenses**: Track your daily expenses
5. **View Dashboard**: Monitor your financial health at a glance

## 🗄️ Database Schema

The app uses SQLite for local data storage with the following tables:

- `accounts` - Account information
- `card_details` - Credit card details
- `transactions` - General ledger for account balances
- `expenses` - Expense records
- `budgets` - Budget limits
- `categories` - Category hierarchy
- `loans` - Loan information
- `loan_transactions` - Loan repayment/interest records
- `contacts` - Contact information
- `clients` - Client information
- `projects` - Project information
- `project_payments` - Project payment records
- `project_expenses` - Project expense records

All tables support soft delete (is_deleted flag) for data recovery.

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/features/account/account_test.dart
```

## 📖 Documentation

- [Architecture Guide](ARCHITECTURE.md) - Detailed architecture documentation
- [Implementation Guide](IMPLEMENTATION_GUIDE.md) - Feature implementation details
- [User Guide](USER_GUIDE.md) - End-user documentation
- [Setup Instructions](SETUP_INSTRUCTIONS.md) - Detailed setup guide

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Coding Standards

- Follow Clean Architecture principles
- Use Riverpod for state management
- Write meaningful commit messages
- Add tests for new features
- Update documentation

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Your Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- Email: your.email@example.com

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Riverpod for excellent state management
- Material Design team for beautiful UI components

## 📞 Support

If you have any questions or need help, please:
- Open an issue on GitHub
- Email: support@example.com

## 🗺️ Roadmap

### Future Enhancements

- [ ] Data visualization with charts
- [ ] Data export (CSV, PDF)
- [ ] Multi-currency support
- [ ] Cloud backup/sync
- [ ] Biometric authentication
- [ ] Dark mode
- [ ] Recurring transactions automation
- [ ] Budget templates
- [ ] Spending insights with AI

## 📸 Screenshots

### Dashboard
![Dashboard](screenshots/dashboard.png)

### Expense Tracking
![Expenses](screenshots/expenses.png)

### Budget Management
![Budgets](screenshots/budgets.png)

### Reports
![Reports](screenshots/reports.png)

---

**Made with ❤️ using Flutter**

/// Database constants
class DatabaseConstants {
  static const String databaseName = 'fin_track.db';
  static const int databaseVersion = 1;

  // Table names
  static const String tableCategory = 'categories';
  static const String tableAccount = 'accounts';
  static const String tableCardDetail = 'card_details';
  static const String tableClient = 'clients';
  static const String tableContact = 'contacts';
  static const String tableProject = 'projects';
  static const String tableProjectPayment = 'project_payments';
  static const String tableProjectExpense = 'project_expenses';
  static const String tableLoan = 'loans';
  static const String tableLoanTransaction = 'loan_transactions';
  static const String tableExpense = 'expenses';
  static const String tableBudget = 'budgets';
  static const String tableTransaction = 'transactions';
}

/// App constants
class AppConstants {
  static const String appName = 'FinTrack';
  static const String currencySymbol = '\$';

  // Date formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String displayDateFormat = 'MMM dd, yyyy';

  // Notification channels
  static const String notificationChannelId = 'fin_track_notifications';
  static const String notificationChannelName = 'FinTrack Notifications';
  static const String notificationChannelDescription = 'Notifications for budgets, loans, and recurring expenses';
}

/// Enums
enum CategoryType {
  expense,
  income,
  both;

  String toJson() => name;
  static CategoryType fromJson(String json) => CategoryType.values.byName(json);
}

enum AccountType {
  cash,
  bank,
  card,
  mfs;

  String toJson() => name;
  static AccountType fromJson(String json) => AccountType.values.byName(json);
}

enum ProjectStatus {
  active,
  completed,
  paused;

  String toJson() => name;
  static ProjectStatus fromJson(String json) => ProjectStatus.values.byName(json);
}

enum ContactType {
  person,
  organization;

  String toJson() => name;
  static ContactType fromJson(String json) => ContactType.values.byName(json);
}

enum LoanType {
  given,
  taken;

  String toJson() => name;
  static LoanType fromJson(String json) => LoanType.values.byName(json);
}

enum LoanStatus {
  active,
  closed;

  String toJson() => name;
  static LoanStatus fromJson(String json) => LoanStatus.values.byName(json);
}

enum TransactionType {
  income,
  expense,
  loan,
  transfer;

  String toJson() => name;
  static TransactionType fromJson(String json) => TransactionType.values.byName(json);
}

enum LoanTransactionType {
  repayment,
  interest;

  String toJson() => name;
  static LoanTransactionType fromJson(String json) => LoanTransactionType.values.byName(json);
}

enum BudgetPeriod {
  monthly,
  yearly;

  String toJson() => name;
  static BudgetPeriod fromJson(String json) => BudgetPeriod.values.byName(json);
}

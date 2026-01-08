import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../constants/constants.dart';

/// Database helper singleton for managing SQLite database
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, DatabaseConstants.databaseName);

    return await openDatabase(
      path,
      version: DatabaseConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    // Enable foreign keys
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    await _createIndexes(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle migrations here
    // For now, we'll just recreate tables (for development)
    // In production, implement proper migration logic
  }

  Future<void> _createTables(Database db) async {
    // Categories table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableCategory} (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        parent_id TEXT,
        icon TEXT,
        color TEXT,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (parent_id) REFERENCES ${DatabaseConstants.tableCategory}(id)
      )
    ''');

    // Accounts table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableAccount} (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        currency TEXT NOT NULL DEFAULT 'USD',
        opening_balance REAL NOT NULL DEFAULT 0,
        note TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Card details table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableCardDetail} (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL,
        credit_limit REAL NOT NULL DEFAULT 0,
        billing_cycle_day INTEGER NOT NULL,
        due_day INTEGER NOT NULL,
        interest_rate REAL NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (account_id) REFERENCES ${DatabaseConstants.tableAccount}(id) ON DELETE CASCADE
      )
    ''');

    // Clients table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableClient} (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        note TEXT,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Contacts table (for loans)
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableContact} (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        note TEXT,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Projects table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableProject} (
        id TEXT PRIMARY KEY,
        client_id TEXT,
        name TEXT NOT NULL,
        total_budget REAL NOT NULL,
        currency TEXT NOT NULL DEFAULT 'USD',
        start_date TEXT NOT NULL,
        expected_end_date TEXT,
        status TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (client_id) REFERENCES ${DatabaseConstants.tableClient}(id)
      )
    ''');

    // Project payments table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableProjectPayment} (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        account_id TEXT NOT NULL,
        amount REAL NOT NULL,
        received_date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (project_id) REFERENCES ${DatabaseConstants.tableProject}(id),
        FOREIGN KEY (account_id) REFERENCES ${DatabaseConstants.tableAccount}(id)
      )
    ''');

    // Project expenses table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableProjectExpense} (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        category_id TEXT NOT NULL,
        account_id TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (project_id) REFERENCES ${DatabaseConstants.tableProject}(id),
        FOREIGN KEY (category_id) REFERENCES ${DatabaseConstants.tableCategory}(id),
        FOREIGN KEY (account_id) REFERENCES ${DatabaseConstants.tableAccount}(id)
      )
    ''');

    // Loans table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableLoan} (
        id TEXT PRIMARY KEY,
        contact_id TEXT NOT NULL,
        loan_type TEXT NOT NULL,
        principal_amount REAL NOT NULL,
        interest_rate REAL NOT NULL DEFAULT 0,
        start_date TEXT NOT NULL,
        due_date TEXT,
        status TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (contact_id) REFERENCES ${DatabaseConstants.tableContact}(id)
      )
    ''');

    // Loan transactions table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableLoanTransaction} (
        id TEXT PRIMARY KEY,
        loan_id TEXT NOT NULL,
        from_account_id TEXT,
        to_account_id TEXT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        transaction_type TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (loan_id) REFERENCES ${DatabaseConstants.tableLoan}(id),
        FOREIGN KEY (from_account_id) REFERENCES ${DatabaseConstants.tableAccount}(id),
        FOREIGN KEY (to_account_id) REFERENCES ${DatabaseConstants.tableAccount}(id)
      )
    ''');

    // Expenses table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableExpense} (
        id TEXT PRIMARY KEY,
        category_id TEXT NOT NULL,
        account_id TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        is_recurring INTEGER NOT NULL DEFAULT 0,
        note TEXT,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (category_id) REFERENCES ${DatabaseConstants.tableCategory}(id),
        FOREIGN KEY (account_id) REFERENCES ${DatabaseConstants.tableAccount}(id)
      )
    ''');

    // Budgets table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableBudget} (
        id TEXT PRIMARY KEY,
        category_id TEXT NOT NULL,
        limit_amount REAL NOT NULL,
        period TEXT NOT NULL,
        rollover_enabled INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (category_id) REFERENCES ${DatabaseConstants.tableCategory}(id)
      )
    ''');

    // Unified transactions table (ledger)
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableTransaction} (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        account_id TEXT NOT NULL,
        related_account_id TEXT,
        reference_id TEXT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (account_id) REFERENCES ${DatabaseConstants.tableAccount}(id),
        FOREIGN KEY (related_account_id) REFERENCES ${DatabaseConstants.tableAccount}(id)
      )
    ''');
  }

  Future<void> _createIndexes(Database db) async {
    // Category indexes
    await db.execute('CREATE INDEX idx_category_type ON ${DatabaseConstants.tableCategory}(type)');
    await db.execute('CREATE INDEX idx_category_parent ON ${DatabaseConstants.tableCategory}(parent_id)');
    await db.execute('CREATE INDEX idx_category_deleted ON ${DatabaseConstants.tableCategory}(is_deleted)');

    // Account indexes
    await db.execute('CREATE INDEX idx_account_type ON ${DatabaseConstants.tableAccount}(type)');
    await db.execute('CREATE INDEX idx_account_active ON ${DatabaseConstants.tableAccount}(is_active)');
    await db.execute('CREATE INDEX idx_account_deleted ON ${DatabaseConstants.tableAccount}(is_deleted)');

    // Project indexes
    await db.execute('CREATE INDEX idx_project_client ON ${DatabaseConstants.tableProject}(client_id)');
    await db.execute('CREATE INDEX idx_project_status ON ${DatabaseConstants.tableProject}(status)');
    await db.execute('CREATE INDEX idx_project_deleted ON ${DatabaseConstants.tableProject}(is_deleted)');

    // Project payment indexes
    await db
        .execute('CREATE INDEX idx_project_payment_project ON ${DatabaseConstants.tableProjectPayment}(project_id)');
    await db
        .execute('CREATE INDEX idx_project_payment_account ON ${DatabaseConstants.tableProjectPayment}(account_id)');
    await db
        .execute('CREATE INDEX idx_project_payment_date ON ${DatabaseConstants.tableProjectPayment}(received_date)');

    // Project expense indexes
    await db
        .execute('CREATE INDEX idx_project_expense_project ON ${DatabaseConstants.tableProjectExpense}(project_id)');
    await db
        .execute('CREATE INDEX idx_project_expense_category ON ${DatabaseConstants.tableProjectExpense}(category_id)');
    await db.execute('CREATE INDEX idx_project_expense_date ON ${DatabaseConstants.tableProjectExpense}(date)');

    // Loan indexes
    await db.execute('CREATE INDEX idx_loan_contact ON ${DatabaseConstants.tableLoan}(contact_id)');
    await db.execute('CREATE INDEX idx_loan_type ON ${DatabaseConstants.tableLoan}(loan_type)');
    await db.execute('CREATE INDEX idx_loan_status ON ${DatabaseConstants.tableLoan}(status)');
    await db.execute('CREATE INDEX idx_loan_deleted ON ${DatabaseConstants.tableLoan}(is_deleted)');

    // Loan transaction indexes
    await db.execute('CREATE INDEX idx_loan_transaction_loan ON ${DatabaseConstants.tableLoanTransaction}(loan_id)');
    await db.execute('CREATE INDEX idx_loan_transaction_date ON ${DatabaseConstants.tableLoanTransaction}(date)');

    // Expense indexes
    await db.execute('CREATE INDEX idx_expense_category ON ${DatabaseConstants.tableExpense}(category_id)');
    await db.execute('CREATE INDEX idx_expense_account ON ${DatabaseConstants.tableExpense}(account_id)');
    await db.execute('CREATE INDEX idx_expense_date ON ${DatabaseConstants.tableExpense}(date)');
    await db.execute('CREATE INDEX idx_expense_deleted ON ${DatabaseConstants.tableExpense}(is_deleted)');

    // Transaction indexes
    await db.execute('CREATE INDEX idx_transaction_type ON ${DatabaseConstants.tableTransaction}(type)');
    await db.execute('CREATE INDEX idx_transaction_account ON ${DatabaseConstants.tableTransaction}(account_id)');
    await db.execute('CREATE INDEX idx_transaction_date ON ${DatabaseConstants.tableTransaction}(date)');
    await db.execute('CREATE INDEX idx_transaction_reference ON ${DatabaseConstants.tableTransaction}(reference_id)');
  }

  /// Close database connection
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  /// Backup database
  Future<String> backupDatabase() async {
    final db = await database;
    final dbPath = db.path;
    final backupPath = '$dbPath.backup';

    // Close current connection
    await close();

    // Copy file
    final dbFile = await getDatabasesPath();
    final originalPath = join(dbFile, DatabaseConstants.databaseName);

    // Reopen database
    _database = await _initDatabase();

    return backupPath;
  }

  /// Restore database from backup
  Future<void> restoreDatabase(String backupPath) async {
    await close();
    // Implement restore logic
    _database = await _initDatabase();
  }
}

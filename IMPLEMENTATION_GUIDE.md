# Implementation Guide

## Quick Start

### 1. Install Dependencies

```bash
cd /Users/jewelrana/Project/Personal/fin_track
flutter pub get
```

### 2. Run the App

```bash
flutter run
```

The database will be automatically created on first run.

## What's Implemented

### ✅ Complete Features

#### Project Management
- **Domain Layer**: Entities, repository interface, use cases
- **Data Layer**: Models, data source (DAO), repository implementation
- **Presentation Layer**: Providers, screens, widgets
- **Operations**:
  - Create project
  - Add project payment (with budget validation)
  - Add project expense
  - View projects with derived financials (profit, remaining)
  - Soft delete/restore

#### Transaction Ledger
- Unified transaction table
- Data source with derived balance calculations
- Monthly category totals

### ✅ Core Infrastructure
- Database helper with all tables
- Foreign keys and indexes
- Soft delete support
- Error handling (Failure classes)
- Constants and enums
- Main app with Material 3 theme

### ✅ Domain Entities
All domain entities created:
- Category
- Account (with CardDetail)
- Client
- Contact
- Project (with ProjectPayment, ProjectExpense)
- Loan (with LoanTransaction)
- Expense
- Budget
- Transaction

### ✅ Loan Management (COMPLETED)
- **Domain Layer**: Entities, repository interface, use cases (CreateLoan, AddLoanRepayment, AddInterestPayment)
- **Data Layer**: Models, data source (DAO), repository implementation
- **Presentation Layer**: Providers, screens (LoanListScreen, CreateLoanScreen, AddLoanRepaymentScreen)
- **Operations**:
  - Create loan (given or taken)
  - Add loan repayment (with overpayment prevention)
  - Add interest payment
  - View loans with derived balances
  - Automatic loan closure when fully repaid
  - Soft delete/restore

### ✅ Account Management (COMPLETED)
- **Domain Layer**: Entities, repository interface, use cases (CreateAccount, CreateCardAccount, TransferBetweenAccounts)
- **Data Layer**: Models, data source (DAO), repository implementation
- **Presentation Layer**: Providers, screens (AccountListScreen, CreateAccountScreen, TransferScreen)
- **Operations**:
  - Create regular account (cash, bank, mobile wallet)
  - Create card account with credit details
  - Transfer between accounts (with balance validation)
  - View accounts with derived balances
  - Soft delete/restore

### ✅ Contact Management (COMPLETED)
- **Domain Layer**: Entity, repository interface, use case (CreateContact)
- **Data Layer**: Model, data source (DAO), repository implementation
- **Presentation Layer**: Providers, screens (ContactListScreen, CreateContactScreen)
- **Operations**:
  - Create contact (person or organization)
  - View contacts separated by type
  - Search contacts by name
  - Email and phone validation
  - Soft delete/restore

### ✅ Category Management (COMPLETED)
- **Domain Layer**: Entity, repository interface, use case (CreateCategory)
- **Data Layer**: Model, data source (DAO), repository implementation
- **Presentation Layer**: Providers, screens (CategoryListScreen, CreateCategoryScreen)
- **Operations**:
  - Create category (expense, income, or both)
  - Hierarchical categories (parent-child relationships)
  - View categories organized by type
  - Color coding for categories
  - Prevent deletion of categories with subcategories
  - Soft delete/restore

### ✅ Expense Tracking (COMPLETED)
- **Domain Layer**: Entity, repository interface, use case (CreateExpense)
- **Data Layer**: Model, data source (DAO), repository implementation
- **Presentation Layer**: Providers, screens (ExpenseListScreen, CreateExpenseScreen)
- **Operations**:
  - Create expense with category and account
  - View expenses grouped by date
  - Filter by category, account, or date range
  - Recurring expense support
  - Total expense calculations
  - Soft delete/restore

### ✅ Budget Management (COMPLETED)
- **Domain Layer**: Entity, repository interface, use case (CreateBudget)
- **Data Layer**: Model, data source (DAO), repository implementation
- **Presentation Layer**: Providers, screens (BudgetListScreen, CreateBudgetScreen)
- **Operations**:
  - Create budget for expense categories
  - Set budget periods (daily, weekly, monthly, yearly)
  - Track budget usage from expenses
  - Visual progress indicators
  - Rollover support
  - Budget exceeded alerts
  - Soft delete/restore

### ✅ Dashboard (COMPLETED)
- **Presentation Layer**: Enhanced dashboard screen with real-time data
- **Features**:
  - Total balance summary across all accounts
  - Monthly expense tracking
  - Budget status overview
  - Active loan summaries (lent and owed)
  - Quick actions for common tasks
  - Feature navigation cards
  - Pull-to-refresh functionality
  - Real-time data updates

### ✅ Client Management (COMPLETED)
- **Domain Layer**: Entity, repository interface, use case (CreateClient)
- **Data Layer**: Model, data source (DAO), repository implementation
- **Presentation Layer**: Providers, screens (ClientListScreen, CreateClientScreen)
- **Operations**:
  - Create and manage clients
  - Store client contact information
  - Search clients by name
  - Soft delete/restore

### ✅ Reports (COMPLETED)
- **Presentation Layer**: Reports screen with analytics
- **Features**:
  - Expense summary (monthly comparison)
  - Budget performance metrics
  - Account summary
  - Real-time calculations
  - Color-coded indicators

### ✅ Notifications (COMPLETED)
- **Presentation Layer**: Notifications screen with alerts
- **Features**:
  - Budget exceeded alerts
  - Budget warning notifications (90%+ used)
  - Loan due soon reminders
  - Loan overdue alerts
  - Real-time notification generation

## 🎉 ALL FEATURES COMPLETED! (11/11 - 100%)

## Implementation Pattern

Follow this pattern for each feature (Project is the reference):

### Step 1: Domain Layer

```dart
// 1. Entity (already created)
class Feature extends Equatable { ... }

// 2. Repository interface
abstract class FeatureRepository {
  Stream<Either<Failure, List<Feature>>> watchFeatures();
  Future<Either<Failure, Feature>> getById(String id);
  Future<Either<Failure, String>> create(...);
  Future<Either<Failure, void>> update(Feature feature);
  Future<Either<Failure, void>> delete(String id);
}

// 3. Use cases
class CreateFeature {
  final FeatureRepository _repository;
  CreateFeature(this._repository);
  
  Future<Either<Failure, String>> call({...}) async {
    // Validation
    if (name.isEmpty) return Left(ValidationFailure('...'));
    
    // Delegate to repository
    return await _repository.create(...);
  }
}
```

### Step 2: Data Layer

```dart
// 1. Model
class FeatureModel {
  // Fields matching database columns
  
  factory FeatureModel.fromEntity(Feature entity) { ... }
  Feature toEntity() { ... }
  factory FeatureModel.fromMap(Map<String, dynamic> map) { ... }
  Map<String, dynamic> toMap() { ... }
}

// 2. Data source (DAO)
class FeatureLocalDataSource {
  final DatabaseHelper _databaseHelper;
  
  Future<List<FeatureModel>> getAll() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(tableName, where: 'is_deleted = ?', whereArgs: [0]);
    return maps.map((map) => FeatureModel.fromMap(map)).toList();
  }
  
  Future<void> insert(FeatureModel model) async {
    final db = await _databaseHelper.database;
    await db.insert(tableName, model.toMap());
  }
  
  // ... other CRUD operations
}

// 3. Repository implementation
class FeatureRepositoryImpl implements FeatureRepository {
  final FeatureLocalDataSource _localDataSource;
  final Uuid _uuid;
  
  @override
  Stream<Either<Failure, List<Feature>>> watchFeatures() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAll();
        yield Right(models.map((m) => m.toEntity()).toList());
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }
  
  @override
  Future<Either<Failure, String>> create(...) async {
    try {
      // Validation
      // Create model
      // Insert
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
```

### Step 3: Presentation Layer

```dart
// 1. Providers
final featureLocalDataSourceProvider = Provider<FeatureLocalDataSource>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return FeatureLocalDataSource(db);
});

final featureRepositoryProvider = Provider<FeatureRepository>((ref) {
  final dataSource = ref.watch(featureLocalDataSourceProvider);
  final uuid = ref.watch(uuidProvider);
  return FeatureRepositoryImpl(dataSource, uuid);
});

final createFeatureUseCaseProvider = Provider<CreateFeature>((ref) {
  final repository = ref.watch(featureRepositoryProvider);
  return CreateFeature(repository);
});

final featuresStreamProvider = StreamProvider<List<Feature>>((ref) async* {
  final repository = ref.watch(featureRepositoryProvider);
  await for (final result in repository.watchFeatures()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (features) => features,
    );
  }
});

// 2. Screen
class FeatureListScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featuresAsync = ref.watch(featuresStreamProvider);
    
    return Scaffold(
      appBar: AppBar(title: Text('Features')),
      body: featuresAsync.when(
        data: (features) => ListView.builder(...),
        loading: () => CircularProgressIndicator(),
        error: (error, stack) => Text('Error: $error'),
      ),
    );
  }
}
```

## Key Concepts

### 1. Derived Data

**NEVER store calculated values**. Always calculate from source data.

```dart
// ❌ WRONG - Storing balance
await db.insert('accounts', {
  'id': id,
  'balance': 1000.0, // Don't do this!
});

// ✅ CORRECT - Calculate balance
Future<double> calculateBalance(String accountId) async {
  final opening = await getOpeningBalance(accountId);
  final income = await sumTransactions(accountId, 'income');
  final expenses = await sumTransactions(accountId, 'expense');
  return opening + income - expenses;
}
```

### 2. Transactional Operations

Use SQLite transactions for multi-step operations:

```dart
Future<String> addPayment(...) async {
  final paymentId = uuid.v4();
  final transactionId = uuid.v4();
  
  await _localDataSource.executeTransaction((txn) async {
    // Step 1: Insert payment
    await txn.insert('payments', payment.toMap());
    
    // Step 2: Insert ledger entry
    await txn.insert('transactions', transaction.toMap());
    
    // Both succeed or both fail
  });
  
  return paymentId;
}
```

### 3. Validation Strategy

Three layers:

```dart
// Layer 1: UI (Form validation)
TextFormField(
  validator: (value) {
    if (value == null || value.isEmpty) return 'Required';
    return null;
  },
)

// Layer 2: Use Case (Business rules)
if (amount <= 0) {
  return Left(ValidationFailure('Amount must be > 0'));
}

// Layer 3: Repository (Complex validation)
if (totalPayments + amount > budget) {
  return Left(BusinessLogicFailure('Exceeds budget'));
}
```

### 4. Soft Delete

```dart
// Delete
Future<void> delete(String id) async {
  await db.update(
    tableName,
    {'is_deleted': 1},
    where: 'id = ?',
    whereArgs: [id],
  );
}

// Restore
Future<void> restore(String id) async {
  await db.update(
    tableName,
    {'is_deleted': 0},
    where: 'id = ?',
    whereArgs: [id],
  );
}

// Query (always filter deleted)
final maps = await db.query(
  tableName,
  where: 'is_deleted = ?',
  whereArgs: [0],
);
```

## Testing

### Unit Tests

```dart
// Test use case
test('should return ValidationFailure when name is empty', () async {
  final useCase = CreateProject(mockRepository);
  
  final result = await useCase(name: '', ...);
  
  expect(result.isLeft(), true);
  result.fold(
    (failure) => expect(failure, isA<ValidationFailure>()),
    (_) => fail('Should return failure'),
  );
});
```

### Integration Tests

```dart
// Test repository
test('should insert and retrieve project', () async {
  final repository = ProjectRepositoryImpl(...);
  
  final result = await repository.createProject(name: 'Test', ...);
  
  expect(result.isRight(), true);
  
  final id = result.getOrElse(() => '');
  final project = await repository.getProjectById(id);
  
  expect(project.isRight(), true);
});
```

## Common Patterns

### Pattern 1: Stream Provider for Reactive UI

```dart
final itemsStreamProvider = StreamProvider<List<Item>>((ref) async* {
  final repository = ref.watch(repositoryProvider);
  await for (final result in repository.watchItems()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (items) => items,
    );
  }
});
```

### Pattern 2: Family Provider for Individual Items

```dart
final itemProvider = FutureProvider.family<Item, String>((ref, id) async {
  final repository = ref.watch(repositoryProvider);
  final result = await repository.getById(id);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (item) => item,
  );
});
```

### Pattern 3: Transactional Operation

```dart
Future<Either<Failure, String>> performOperation(...) async {
  try {
    final id = uuid.v4();
    
    await _dataSource.executeTransaction((txn) async {
      await txn.insert('table1', data1);
      await txn.insert('table2', data2);
      await txn.update('table3', data3, where: '...', whereArgs: [...]);
    });
    
    return Right(id);
  } catch (e) {
    return Left(DatabaseFailure(e.toString()));
  }
}
```

## Troubleshooting

### Issue: Database not created
**Solution**: Database is created on first access. Make sure to call a repository method.

### Issue: Foreign key constraint failed
**Solution**: Ensure foreign keys are enabled and referenced records exist.

### Issue: Stream not updating UI
**Solution**: Check that you're using `ref.watch()` not `ref.read()` in build method.

### Issue: Validation not working
**Solution**: Ensure you're calling `_formKey.currentState!.validate()` before submission.

## Next Steps

1. **Complete Account Feature**
   - Implement full data layer
   - Create use cases for transfers
   - Build UI screens

2. **Complete Loan Feature**
   - Implement data layer
   - Create repayment use case
   - Build UI screens

3. **Implement Expense Feature**
   - Follow project pattern
   - Add recurring expense logic

4. **Implement Budget Feature**
   - Calculate usage from expenses
   - Add alert logic

5. **Build Dashboard**
   - Aggregate data from all features
   - Show summary cards
   - Display recent transactions

6. **Add Notifications**
   - Budget exceeded alerts
   - Loan due reminders
   - Recurring expense reminders

7. **Implement Reports**
   - Monthly reports
   - Category breakdowns
   - Account statements

8. **Add Backup/Restore**
   - Export database
   - Import database
   - Data validation

## Resources

- **Clean Architecture**: [Uncle Bob's Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- **Riverpod**: [Official Documentation](https://riverpod.dev/)
- **sqflite**: [Package Documentation](https://pub.dev/packages/sqflite)
- **Either Pattern**: [dartz Package](https://pub.dev/packages/dartz)

## Support

For questions or issues:
1. Check ARCHITECTURE.md for design decisions
2. Review FOLDER_STRUCTURE.md for organization
3. Look at Project feature as reference implementation
4. Follow the patterns documented here

The foundation is solid. Each new feature can be added independently following the established patterns.

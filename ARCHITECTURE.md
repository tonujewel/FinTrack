# FinTrack Architecture Documentation

## Overview
This is a comprehensive offline-first personal finance mobile application built with Flutter, implementing strict Clean Architecture principles. It's designed as a local accounting engine, not a simple expense tracker.

## Architecture Decisions

### 1. Clean Architecture Layers

```
┌─────────────────────────────────────────┐
│         Presentation Layer              │
│  (UI, Widgets, Riverpod Providers)     │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│          Domain Layer                   │
│  (Entities, Repositories, Use Cases)    │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│           Data Layer                    │
│  (Models, Data Sources, Repo Impl)      │
└─────────────────────────────────────────┘
```

**Key Principles:**
- **Dependency Rule**: Dependencies point inward. Domain layer has no dependencies on outer layers.
- **Entity Purity**: Domain entities are pure Dart objects with no framework dependencies.
- **Repository Pattern**: Domain defines interfaces, data layer implements them.
- **Use Cases**: Each business operation is encapsulated in a use case.

### 2. Derived Data Philosophy

**Critical Rule: Never store calculated values**

All balances, totals, profits, and remaining amounts are **calculated on-demand** from the unified transaction ledger.

#### Examples:

**Account Balance (DERIVED)**
```sql
Balance = opening_balance 
        + SUM(income transactions)
        + SUM(transfers in)
        - SUM(expense transactions)
        - SUM(transfers out)
```

**Project Remaining Amount (DERIVED)**
```sql
Remaining = total_budget - SUM(payments_received)
```

**Project Profit (DERIVED)**
```sql
Profit = SUM(payments_received) - SUM(expenses)
```

**Loan Balance (DERIVED)**
```sql
Remaining = principal_amount - SUM(repayments)
```

**Why?**
- Single source of truth (the ledger)
- No synchronization issues
- Audit trail is complete
- Easy to recalculate if needed

### 3. Unified Transaction Ledger

The `transactions` table is the **single source of truth** for all money movements.

**Every financial operation creates a ledger entry:**
- Project payment → Transaction (type: income)
- Project expense → Transaction (type: expense)
- Loan disbursement → Transaction (type: loan)
- Loan repayment → Transaction (type: loan)
- Account transfer → Transaction (type: transfer)
- Regular expense → Transaction (type: expense)

**Benefits:**
- Complete audit trail
- Easy to generate reports
- Account balances always accurate
- Can reconstruct financial state at any point in time

### 4. Transactional Integrity

All multi-step operations use SQLite transactions to ensure atomicity.

**Example: Adding a Project Payment**
```dart
await db.transaction((txn) async {
  // Step 1: Insert project payment record
  await txn.insert('project_payments', payment.toMap());
  
  // Step 2: Create ledger entry
  await txn.insert('transactions', transaction.toMap());
  
  // Both succeed or both fail - no partial state
});
```

**Operations that use transactions:**
- Add project payment
- Add project expense
- Add loan repayment
- Account-to-account transfer
- Any operation affecting multiple tables

### 5. Soft Delete Pattern

**Never hard delete data**. All entities have an `is_deleted` flag.

**Benefits:**
- Data recovery
- Audit trail preservation
- Referential integrity maintained
- Can show "deleted" items if needed

**Implementation:**
```sql
-- Soft delete
UPDATE projects SET is_deleted = 1 WHERE id = ?

-- Restore
UPDATE projects SET is_deleted = 0 WHERE id = ?

-- Query active only
SELECT * FROM projects WHERE is_deleted = 0
```

### 6. Validation Strategy

**Three layers of validation:**

1. **UI Layer**: Basic input validation (not empty, format)
2. **Use Case Layer**: Business rules (amount > 0, date not in future)
3. **Repository Layer**: Complex validations (payment doesn't exceed budget)

**Example: Add Project Payment**
```dart
// UI: Form validation
validator: (value) => value.isEmpty ? 'Required' : null

// Use Case: Business rules
if (amount <= 0) return ValidationFailure('Amount must be > 0');

// Repository: Complex validation
if (newTotal > budget) return BusinessLogicFailure('Exceeds budget');
```

### 7. Overpayment Prevention

**Projects**: Validate that total payments don't exceed budget
```dart
final newTotal = currentPayments + newPayment;
if (newTotal > project.totalBudget) {
  return BusinessLogicFailure('Payment would exceed budget');
}
```

**Loans**: Validate that total repayments don't exceed principal + interest
```dart
final newTotal = currentRepayments + newRepayment;
if (newTotal > loan.principalAmount) {
  return BusinessLogicFailure('Repayment would exceed loan amount');
}
```

### 8. Database Design

**Key Features:**
- Foreign keys enabled (`PRAGMA foreign_keys = ON`)
- Indexes on frequently queried columns
- Versioned migrations
- UUID primary keys (not auto-increment)

**Why UUID?**
- Offline-first friendly (no server coordination needed)
- Can generate IDs before database insert
- Easier to merge data if needed in future

**Indexes Strategy:**
```sql
-- Index on foreign keys for JOIN performance
CREATE INDEX idx_project_payment_project ON project_payments(project_id);

-- Index on date columns for range queries
CREATE INDEX idx_transaction_date ON transactions(date);

-- Index on soft delete flag
CREATE INDEX idx_project_deleted ON projects(is_deleted);
```

### 9. Riverpod State Management

**Provider Hierarchy:**
```
Core Providers (DatabaseHelper, UUID)
    ↓
Data Source Providers
    ↓
Repository Providers
    ↓
Use Case Providers
    ↓
Stream/Future Providers (for UI)
```

**Stream Providers for Reactive UI:**
```dart
final projectsStreamProvider = StreamProvider<List<Project>>((ref) async* {
  final repository = ref.watch(projectRepositoryProvider);
  await for (final result in repository.watchProjects()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (projects) => projects,
    );
  }
});
```

**Benefits:**
- Automatic UI updates when data changes
- Dependency injection
- Easy testing (mock providers)
- Clear separation of concerns

### 10. Error Handling

**Either Pattern (from dartz package):**
```dart
Future<Either<Failure, String>> createProject(...) async {
  try {
    // Validation
    if (name.isEmpty) {
      return Left(ValidationFailure('Name required'));
    }
    
    // Operation
    final id = await repository.insert(project);
    return Right(id);
  } catch (e) {
    return Left(DatabaseFailure(e.toString()));
  }
}
```

**Failure Types:**
- `ValidationFailure`: Input validation errors
- `BusinessLogicFailure`: Business rule violations
- `DatabaseFailure`: Database operation errors
- `NotFoundFailure`: Entity not found

**UI Handling:**
```dart
result.fold(
  (failure) => showError(failure.message),
  (success) => showSuccess(),
);
```

## Key Flows

### Flow 1: Add Project Payment

```
User Input (UI)
    ↓
Form Validation (Presentation)
    ↓
AddProjectPayment Use Case (Domain)
    ↓ (validates business rules)
ProjectRepository.addProjectPayment (Domain Interface)
    ↓
ProjectRepositoryImpl.addProjectPayment (Data)
    ↓ (checks budget constraint)
SQLite Transaction:
    1. Insert ProjectPayment
    2. Insert Transaction (ledger)
    ↓
Success/Failure
    ↓
UI Update (via Stream Provider)
```

### Flow 2: Calculate Account Balance

```
UI requests balance
    ↓
AccountRepository.getAccountWithBalance
    ↓
TransactionDataSource.calculateAccountBalance
    ↓
SQL Query:
    SELECT opening_balance FROM accounts WHERE id = ?
    SELECT SUM(amount) FROM transactions WHERE type = 'income'
    SELECT SUM(amount) FROM transactions WHERE type = 'expense'
    ... (transfers in/out)
    ↓
Calculate: opening + income + transfers_in - expenses - transfers_out
    ↓
Return AccountWithBalance entity
    ↓
UI displays balance
```

### Flow 3: Add Loan Repayment

```
User Input
    ↓
Validation (Use Case)
    ↓
Check remaining balance (Repository)
    ↓ (prevent overpayment)
SQLite Transaction:
    1. Insert LoanTransaction (type: repayment)
    2. Insert Transaction (ledger)
       - For loan given: type = income (money coming back)
       - For loan taken: type = expense (money going out)
    ↓
Update loan status if fully repaid
    ↓
Success
```

## Testing Strategy

### Unit Tests
- Domain entities (pure objects)
- Use cases (business logic)
- Validation logic

### Integration Tests
- Repository implementations
- Database operations
- Transactional integrity

### Widget Tests
- UI components
- Form validation
- User interactions

### Mock Strategy
```dart
// Mock repository for testing use cases
class MockProjectRepository extends Mock implements ProjectRepository {}

// Test
test('should return ValidationFailure when amount is zero', () async {
  final useCase = AddProjectPayment(mockRepository);
  final result = await useCase(amount: 0, ...);
  expect(result.isLeft(), true);
});
```

## Performance Considerations

### Database Optimization
1. **Indexes**: All foreign keys and frequently queried columns
2. **Batch Operations**: Use transactions for multiple inserts
3. **Lazy Loading**: Load details only when needed
4. **Pagination**: For large lists

### UI Optimization
1. **Stream Debouncing**: Avoid excessive rebuilds
2. **Const Widgets**: Use const constructors where possible
3. **ListView.builder**: For efficient list rendering
4. **Cached Providers**: Riverpod caches provider results

## Future Enhancements

### Potential Features
1. **Recurring Transactions**: Automated expense/income creation
2. **Budget Alerts**: Notifications when approaching limits
3. **Reports**: PDF generation for financial reports
4. **Data Export**: CSV/Excel export
5. **Multi-Currency**: Exchange rate support
6. **Backup Encryption**: Encrypted database backups
7. **Biometric Auth**: Fingerprint/Face ID

### Scalability
- Current design supports 10,000+ transactions
- Indexes ensure query performance
- Can add pagination for very large datasets
- Database can be optimized with VACUUM periodically

## Architectural Benefits

### Testability
- Pure domain logic (no framework dependencies)
- Easy to mock repositories
- Use cases are isolated and testable

### Maintainability
- Clear separation of concerns
- Each layer has single responsibility
- Easy to locate and fix bugs

### Flexibility
- Can swap data sources (e.g., add cloud sync later)
- Can change UI framework (domain/data unchanged)
- Can add new features without breaking existing code

### Reliability
- Transactional integrity prevents data corruption
- Derived data eliminates sync issues
- Soft delete prevents accidental data loss

## Conclusion

This architecture provides a solid foundation for a production-ready personal finance application. It prioritizes:
- **Data Integrity**: Through transactions and derived calculations
- **Maintainability**: Through clean architecture and separation of concerns
- **Testability**: Through dependency injection and pure business logic
- **Offline-First**: Through local SQLite database
- **Scalability**: Through proper indexing and optimization

The codebase is structured to grow with new features while maintaining code quality and reliability.

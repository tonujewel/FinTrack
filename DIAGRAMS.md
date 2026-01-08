# FinTrack Architecture Diagrams

## Clean Architecture Layers

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Screens    │  │   Widgets    │  │  Providers   │      │
│  │              │  │              │  │  (Riverpod)  │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│         │                  │                  │              │
│         └──────────────────┴──────────────────┘              │
│                            │                                 │
└────────────────────────────┼─────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│                      DOMAIN LAYER                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Entities   │  │  Use Cases   │  │ Repositories │      │
│  │   (Pure)     │  │  (Business)  │  │ (Interfaces) │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│         │                  │                  │              │
│         └──────────────────┴──────────────────┘              │
│                            │                                 │
└────────────────────────────┼─────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│                       DATA LAYER                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │    Models    │  │ Data Sources │  │ Repositories │      │
│  │  (DB Maps)   │  │    (DAO)     │  │    (Impl)    │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│         │                  │                  │              │
│         └──────────────────┴──────────────────┘              │
│                            │                                 │
└────────────────────────────┼─────────────────────────────────┘
                             │
                             ▼
                    ┌────────────────┐
                    │  SQLite DB     │
                    │  (Local Only)  │
                    └────────────────┘
```

## Data Flow: Add Project Payment

```
┌─────────────────────────────────────────────────────────────┐
│ 1. USER INPUT                                                │
│    AddProjectPaymentScreen                                   │
│    - Form validation                                         │
│    - User enters amount, account, date                       │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ 2. USE CASE                                                  │
│    AddProjectPayment                                         │
│    ✓ Validate amount > 0                                     │
│    ✓ Validate date not in future                            │
│    ✓ Validate required fields                               │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ 3. REPOSITORY                                                │
│    ProjectRepositoryImpl.addProjectPayment()                 │
│    ✓ Check budget constraint                                 │
│    ✓ Validate payment won't exceed budget                    │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ 4. TRANSACTION (Atomic)                                      │
│    db.transaction((txn) async {                              │
│      // Step 1: Insert project payment                       │
│      await txn.insert('project_payments', {                  │
│        'id': uuid,                                           │
│        'project_id': projectId,                              │
│        'account_id': accountId,                              │
│        'amount': amount,                                     │
│        ...                                                   │
│      });                                                     │
│                                                              │
│      // Step 2: Insert ledger entry                         │
│      await txn.insert('transactions', {                      │
│        'id': uuid,                                           │
│        'type': 'income',                                     │
│        'account_id': accountId,                              │
│        'reference_id': paymentId,                            │
│        'amount': amount,                                     │
│        ...                                                   │
│      });                                                     │
│    });                                                       │
│    // Both succeed or both fail                             │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ 5. UI UPDATE                                                 │
│    Stream provider detects change                            │
│    → UI rebuilds automatically                               │
│    → Shows updated project financials                        │
└─────────────────────────────────────────────────────────────┘
```

## Derived Data Calculation: Account Balance

```
┌─────────────────────────────────────────────────────────────┐
│ REQUEST: Get Account Balance                                 │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ STEP 1: Get Opening Balance                                  │
│ SELECT opening_balance FROM accounts WHERE id = ?            │
│ Result: $1000                                                │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ STEP 2: Calculate Income                                     │
│ SELECT SUM(amount) FROM transactions                         │
│ WHERE account_id = ? AND type = 'income'                     │
│ Result: $500                                                 │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ STEP 3: Calculate Expenses                                   │
│ SELECT SUM(amount) FROM transactions                         │
│ WHERE account_id = ? AND type = 'expense'                    │
│ Result: $300                                                 │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ STEP 4: Calculate Transfers                                  │
│ Transfers Out: $100                                          │
│ Transfers In: $50                                            │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ STEP 5: Calculate Final Balance                              │
│ Balance = Opening + Income + TransfersIn                     │
│         - Expenses - TransfersOut                            │
│         = 1000 + 500 + 50 - 300 - 100                        │
│         = $1150                                              │
│                                                              │
│ ⚠️  NEVER STORED - Always calculated on demand               │
└─────────────────────────────────────────────────────────────┘
```

## Database Schema Relationships

```
┌──────────────┐
│  categories  │
│──────────────│
│ id (PK)      │◄──┐
│ name         │   │
│ type         │   │
│ parent_id    │───┘ (self-reference)
│ is_deleted   │
└──────────────┘
       │
       │ (used by)
       │
       ├─────────────────┐
       │                 │
       ▼                 ▼
┌──────────────┐   ┌──────────────┐
│   expenses   │   │project_exp.  │
│──────────────│   │──────────────│
│ id (PK)      │   │ id (PK)      │
│ category_id  │───┤ category_id  │
│ account_id   │   │ project_id   │
│ amount       │   │ account_id   │
│ date         │   │ amount       │
│ is_deleted   │   │ is_deleted   │
└──────────────┘   └──────────────┘

┌──────────────┐
│   accounts   │
│──────────────│
│ id (PK)      │◄──┐
│ name         │   │
│ type         │   │ (used by all)
│ opening_bal  │   │
│ is_deleted   │   │
└──────────────┘   │
       │           │
       ▼           │
┌──────────────┐   │
│ card_details │   │
│──────────────│   │
│ id (PK)      │   │
│ account_id   │───┘
│ credit_limit │
│ billing_day  │
└──────────────┘

┌──────────────┐
│   clients    │
│──────────────│
│ id (PK)      │◄──┐
│ name         │   │
│ phone        │   │
│ is_deleted   │   │
└──────────────┘   │
                   │
┌──────────────┐   │
│   projects   │   │
│──────────────│   │
│ id (PK)      │   │
│ client_id    │───┘
│ name         │
│ total_budget │
│ status       │
│ is_deleted   │
└──────────────┘
       │
       │ (has many)
       │
       ├─────────────────┐
       │                 │
       ▼                 ▼
┌──────────────┐   ┌──────────────┐
│project_pay.  │   │project_exp.  │
│──────────────│   │──────────────│
│ id (PK)      │   │ id (PK)      │
│ project_id   │   │ project_id   │
│ account_id   │   │ account_id   │
│ amount       │   │ amount       │
│ is_deleted   │   │ is_deleted   │
└──────────────┘   └──────────────┘

┌──────────────┐
│   contacts   │
│──────────────│
│ id (PK)      │◄──┐
│ name         │   │
│ type         │   │
│ is_deleted   │   │
└──────────────┘   │
                   │
┌──────────────┐   │
│    loans     │   │
│──────────────│   │
│ id (PK)      │   │
│ contact_id   │───┘
│ loan_type    │
│ principal    │
│ interest_rate│
│ status       │
│ is_deleted   │
└──────────────┘
       │
       │ (has many)
       │
       ▼
┌──────────────┐
│loan_trans.   │
│──────────────│
│ id (PK)      │
│ loan_id      │
│ from_acct_id │
│ to_acct_id   │
│ amount       │
│ type         │
│ is_deleted   │
└──────────────┘

┌──────────────────────────────────────┐
│         transactions (LEDGER)         │
│──────────────────────────────────────│
│ id (PK)                               │
│ type (income/expense/loan/transfer)   │
│ account_id                            │
│ related_account_id (for transfers)    │
│ reference_id (links to source)        │
│ amount                                │
│ date                                  │
│ is_deleted                            │
└──────────────────────────────────────┘
         ▲
         │
         │ (created by all operations)
         │
    ┌────┴────┬────────┬────────┬────────┐
    │         │        │        │        │
 Payments  Expenses  Loans  Transfers  Income
```

## Riverpod Provider Hierarchy

```
┌────────────────────────────────────────┐
│        Core Providers                  │
│  - DatabaseHelper                      │
│  - UUID                                │
└────────────┬───────────────────────────┘
             │
             ▼
┌────────────────────────────────────────┐
│     Data Source Providers              │
│  - ProjectLocalDataSource              │
│  - TransactionLocalDataSource          │
│  - AccountLocalDataSource              │
│  - ...                                 │
└────────────┬───────────────────────────┘
             │
             ▼
┌────────────────────────────────────────┐
│      Repository Providers              │
│  - ProjectRepository                   │
│  - TransactionRepository               │
│  - AccountRepository                   │
│  - ...                                 │
└────────────┬───────────────────────────┘
             │
             ▼
┌────────────────────────────────────────┐
│       Use Case Providers               │
│  - CreateProject                       │
│  - AddProjectPayment                   │
│  - TransferBetweenAccounts             │
│  - ...                                 │
└────────────┬───────────────────────────┘
             │
             ▼
┌────────────────────────────────────────┐
│    Stream/Future Providers (UI)        │
│  - projectsStreamProvider              │
│  - projectWithFinancialsProvider       │
│  - accountsWithBalancesProvider        │
│  - ...                                 │
└────────────────────────────────────────┘
             │
             ▼
        ┌────────┐
        │   UI   │
        └────────┘
```

## Validation Flow

```
┌─────────────────────────────────────────────────────────────┐
│ LAYER 1: UI VALIDATION                                       │
│ TextFormField(                                               │
│   validator: (value) {                                       │
│     if (value == null || value.isEmpty)                      │
│       return 'Required';                                     │
│     if (!isNumeric(value))                                   │
│       return 'Must be a number';                             │
│     return null;                                             │
│   }                                                          │
│ )                                                            │
│                                                              │
│ ✓ Not empty                                                  │
│ ✓ Correct format                                             │
│ ✓ Basic type checking                                        │
└────────────────────┬────────────────────────────────────────┘
                     │ PASS
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ LAYER 2: USE CASE VALIDATION                                 │
│ Future<Either<Failure, String>> call(...) {                  │
│   if (amount <= 0)                                           │
│     return Left(ValidationFailure('Amount must be > 0'));    │
│   if (date.isAfter(DateTime.now()))                          │
│     return Left(ValidationFailure('Date in future'));        │
│   ...                                                        │
│ }                                                            │
│                                                              │
│ ✓ Business rules                                             │
│ ✓ Value constraints                                          │
│ ✓ Date logic                                                 │
└────────────────────┬────────────────────────────────────────┘
                     │ PASS
                     ▼
┌─────────────────────────────────────────────────────────────┐
│ LAYER 3: REPOSITORY VALIDATION                               │
│ Future<Either<Failure, String>> addPayment(...) {            │
│   final project = await getProject(projectId);               │
│   final totalPayments = await calculateTotalPayments();      │
│                                                              │
│   if (totalPayments + amount > project.budget)               │
│     return Left(BusinessLogicFailure('Exceeds budget'));     │
│   ...                                                        │
│ }                                                            │
│                                                              │
│ ✓ Complex validations                                        │
│ ✓ Database constraints                                       │
│ ✓ Business logic constraints                                 │
└────────────────────┬────────────────────────────────────────┘
                     │ PASS
                     ▼
                ┌─────────┐
                │ SUCCESS │
                └─────────┘
```

## Key Concepts Summary

### ✅ Derived Data
```
NEVER STORE:
- Account balances
- Project remaining amounts
- Project profits
- Loan balances
- Budget usage

ALWAYS CALCULATE from:
- Opening balances
- Transaction ledger
- Source records
```

### ✅ Transactional Operations
```
ATOMIC OPERATIONS:
- Add payment → Insert payment + Insert transaction
- Add expense → Insert expense + Insert transaction
- Transfer → Insert transaction (from) + Insert transaction (to)
- Loan repayment → Insert loan_transaction + Insert transaction

ALL OR NOTHING - No partial states
```

### ✅ Soft Delete
```
DELETE: UPDATE table SET is_deleted = 1
RESTORE: UPDATE table SET is_deleted = 0
QUERY: SELECT * FROM table WHERE is_deleted = 0

NEVER: DELETE FROM table WHERE id = ?
```

This architecture ensures data integrity, maintainability, and scalability.

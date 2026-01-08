# Quick Reference Guide

## 🚀 Getting Started

```bash
# Navigate to project
cd /Users/jewelrana/Project/Personal/fin_track

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── core/                        # Shared utilities
│   ├── constants/              # Enums, constants
│   ├── database/               # Database setup
│   └── error/                  # Error handling
└── features/                    # Feature modules
    ├── project/                # ✅ Complete reference
    ├── transaction/            # ✅ Partial
    ├── account/                # 🚧 In progress
    └── ...                     # ❌ To implement
```

## 📚 Documentation Files

| File | Purpose |
|------|---------|
| **README.md** | Project overview |
| **ARCHITECTURE.md** | Design decisions & philosophy |
| **FOLDER_STRUCTURE.md** | Complete file organization |
| **IMPLEMENTATION_GUIDE.md** | Step-by-step how-to |
| **DIAGRAMS.md** | Visual architecture diagrams |
| **SUMMARY.md** | Implementation status |
| **QUICK_REFERENCE.md** | This file |

## 🎯 Core Principles (Must Remember!)

### 1. Derived Data ⚠️
```dart
// ❌ NEVER DO THIS
await db.insert('accounts', {'balance': 1000});

// ✅ ALWAYS DO THIS
Future<double> calculateBalance(String accountId) {
  // Calculate from transactions
}
```

### 2. Transactional Operations ⚠️
```dart
// ✅ Use transactions for multi-step operations
await db.transaction((txn) async {
  await txn.insert('payments', ...);
  await txn.insert('transactions', ...);
});
```

### 3. Soft Delete ⚠️
```dart
// ❌ NEVER hard delete
await db.delete('table', where: 'id = ?', whereArgs: [id]);

// ✅ ALWAYS soft delete
await db.update('table', {'is_deleted': 1}, where: 'id = ?', whereArgs: [id]);
```

## 🏗️ Feature Implementation Checklist

When adding a new feature, follow this order:

### Domain Layer
- [ ] Entity already exists (check `/domain/entities/`)
- [ ] Create repository interface (`/domain/repositories/`)
- [ ] Create use cases (`/domain/usecases/`)

### Data Layer
- [ ] Create model (`/data/models/`)
  - [ ] `fromEntity()` method
  - [ ] `toEntity()` method
  - [ ] `fromMap()` method
  - [ ] `toMap()` method
- [ ] Create data source (`/data/datasources/`)
  - [ ] CRUD operations
  - [ ] Derived calculations
- [ ] Implement repository (`/data/repositories/`)
  - [ ] Implement interface
  - [ ] Add validation
  - [ ] Use transactions

### Presentation Layer
- [ ] Create providers (`/presentation/providers/`)
  - [ ] Data source provider
  - [ ] Repository provider
  - [ ] Use case providers
  - [ ] Stream providers
- [ ] Create screens (`/presentation/screens/`)
- [ ] Create widgets (`/presentation/widgets/`)

## 📝 Code Templates

### Entity Template
```dart
import 'package:equatable/equatable.dart';

class Feature extends Equatable {
  final String id;
  final String name;
  final bool isDeleted;
  final DateTime createdAt;

  const Feature({
    required this.id,
    required this.name,
    required this.isDeleted,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, name, isDeleted, createdAt];
}
```

### Repository Interface Template
```dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/feature.dart';

abstract class FeatureRepository {
  Stream<Either<Failure, List<Feature>>> watchFeatures();
  Future<Either<Failure, Feature>> getById(String id);
  Future<Either<Failure, String>> create({...});
  Future<Either<Failure, void>> update(Feature feature);
  Future<Either<Failure, void>> delete(String id);
}
```

### Use Case Template
```dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/feature_repository.dart';

class CreateFeature {
  final FeatureRepository _repository;
  CreateFeature(this._repository);

  Future<Either<Failure, String>> call({
    required String name,
  }) async {
    // Validation
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Name is required'));
    }

    // Delegate to repository
    return await _repository.create(name: name);
  }
}
```

### Model Template
```dart
import '../../domain/entities/feature.dart';

class FeatureModel {
  final String id;
  final String name;
  final int isDeleted;
  final String createdAt;

  FeatureModel({
    required this.id,
    required this.name,
    required this.isDeleted,
    required this.createdAt,
  });

  factory FeatureModel.fromEntity(Feature entity) {
    return FeatureModel(
      id: entity.id,
      name: entity.name,
      isDeleted: entity.isDeleted ? 1 : 0,
      createdAt: entity.createdAt.toIso8601String(),
    );
  }

  Feature toEntity() {
    return Feature(
      id: id,
      name: name,
      isDeleted: isDeleted == 1,
      createdAt: DateTime.parse(createdAt),
    );
  }

  factory FeatureModel.fromMap(Map<String, dynamic> map) {
    return FeatureModel(
      id: map['id'] as String,
      name: map['name'] as String,
      isDeleted: map['is_deleted'] as int,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'is_deleted': isDeleted,
      'created_at': createdAt,
    };
  }
}
```

### Data Source Template
```dart
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/constants/constants.dart';
import '../models/feature_model.dart';

class FeatureLocalDataSource {
  final DatabaseHelper _databaseHelper;
  FeatureLocalDataSource(this._databaseHelper);

  Future<List<FeatureModel>> getAll() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'table_name',
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => FeatureModel.fromMap(map)).toList();
  }

  Future<FeatureModel?> getById(String id) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'table_name',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return FeatureModel.fromMap(maps.first);
  }

  Future<void> insert(FeatureModel model) async {
    final db = await _databaseHelper.database;
    await db.insert('table_name', model.toMap());
  }

  Future<void> update(FeatureModel model) async {
    final db = await _databaseHelper.database;
    await db.update(
      'table_name',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'table_name',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
```

### Provider Template
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasources/feature_local_data_source.dart';
import '../../data/repositories/feature_repository_impl.dart';
import '../../domain/repositories/feature_repository.dart';
import '../../domain/usecases/create_feature.dart';
import '../../domain/entities/feature.dart';

// Data source
final featureLocalDataSourceProvider = Provider<FeatureLocalDataSource>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return FeatureLocalDataSource(db);
});

// Repository
final featureRepositoryProvider = Provider<FeatureRepository>((ref) {
  final dataSource = ref.watch(featureLocalDataSourceProvider);
  final uuid = ref.watch(uuidProvider);
  return FeatureRepositoryImpl(dataSource, uuid);
});

// Use case
final createFeatureUseCaseProvider = Provider<CreateFeature>((ref) {
  final repository = ref.watch(featureRepositoryProvider);
  return CreateFeature(repository);
});

// Stream provider
final featuresStreamProvider = StreamProvider<List<Feature>>((ref) async* {
  final repository = ref.watch(featureRepositoryProvider);
  await for (final result in repository.watchFeatures()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (features) => features,
    );
  }
});
```

### Screen Template
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/feature_providers.dart';

class FeatureListScreen extends ConsumerWidget {
  const FeatureListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featuresAsync = ref.watch(featuresStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Features'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Navigate to add screen
            },
          ),
        ],
      ),
      body: featuresAsync.when(
        data: (features) {
          if (features.isEmpty) {
            return const Center(
              child: Text('No items yet'),
            );
          }
          return ListView.builder(
            itemCount: features.length,
            itemBuilder: (context, index) {
              final feature = features[index];
              return ListTile(
                title: Text(feature.name),
                onTap: () {
                  // Navigate to detail
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
```

## 🔍 Common Queries

### Get all non-deleted records
```dart
final maps = await db.query(
  'table_name',
  where: 'is_deleted = ?',
  whereArgs: [0],
);
```

### Get with date range
```dart
final maps = await db.query(
  'table_name',
  where: 'date >= ? AND date <= ? AND is_deleted = ?',
  whereArgs: [startDate, endDate, 0],
);
```

### Calculate sum
```dart
final result = await db.rawQuery('''
  SELECT COALESCE(SUM(amount), 0) as total
  FROM table_name
  WHERE condition = ? AND is_deleted = 0
''', [value]);

final total = (result.first['total'] as num).toDouble();
```

### Join query
```dart
final result = await db.rawQuery('''
  SELECT a.*, b.name as related_name
  FROM table_a a
  LEFT JOIN table_b b ON a.b_id = b.id
  WHERE a.is_deleted = 0
''');
```

## 🐛 Debugging Tips

### Check database
```dart
// Print all records
final db = await DatabaseHelper.instance.database;
final maps = await db.query('table_name');
print(maps);
```

### Check provider state
```dart
// In widget
final state = ref.read(providerName);
print(state);
```

### Check transaction ledger
```dart
final transactions = await db.query('transactions', 
  where: 'account_id = ?', 
  whereArgs: [accountId]
);
print('Transactions: $transactions');
```

## 🎯 Next Feature to Implement

**Recommended Order:**

1. **Account** (needed by everything)
   - Complete data layer
   - Implement balance calculation
   - Build UI

2. **Expense** (simpler, good practice)
   - Follow project pattern
   - Integrate with ledger

3. **Loan** (more complex)
   - Complete partial implementation
   - Add repayment logic

4. **Budget** (depends on expense)
   - Calculate usage
   - Add alerts

## 📞 Need Help?

1. **Architecture questions** → Read `ARCHITECTURE.md`
2. **Implementation help** → Read `IMPLEMENTATION_GUIDE.md`
3. **Visual understanding** → Read `DIAGRAMS.md`
4. **Code examples** → Study `lib/features/project/`
5. **Quick lookup** → This file

## ✅ Pre-commit Checklist

Before committing new feature:

- [ ] Domain layer has no dependencies on outer layers
- [ ] All balances are calculated, not stored
- [ ] Multi-step operations use transactions
- [ ] Soft delete implemented
- [ ] Three-layer validation present
- [ ] Providers follow hierarchy
- [ ] UI uses streams for reactivity
- [ ] Error handling with Either pattern
- [ ] Code follows existing patterns

## 🚀 Common Commands

```bash
# Get dependencies
flutter pub get

# Run app
flutter run

# Run on specific device
flutter run -d <device-id>

# Build APK
flutter build apk

# Clean build
flutter clean && flutter pub get

# Check for updates
flutter pub outdated

# Format code
dart format lib/

# Analyze code
flutter analyze
```

---

**Remember:** The Project feature is your complete reference. When in doubt, look at how it's implemented there!

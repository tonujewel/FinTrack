import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasources/contact_local_data_source.dart';
import '../../data/repositories/contact_repository_impl.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/contact_repository.dart';
import '../../domain/usecases/create_contact.dart';

// ============================================================================
// Data Layer Providers
// ============================================================================

/// Provider for DatabaseHelper
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

/// Provider for Contact local data source
final contactLocalDataSourceProvider = Provider<ContactLocalDataSource>((ref) {
  final databaseHelper = ref.watch(databaseHelperProvider);
  return ContactLocalDataSource(databaseHelper);
});

// ============================================================================
// Repository Providers
// ============================================================================

/// Provider for UUID generator
final uuidProvider = Provider<Uuid>((ref) => const Uuid());

/// Provider for Contact repository
final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  final localDataSource = ref.watch(contactLocalDataSourceProvider);
  final uuid = ref.watch(uuidProvider);
  return ContactRepositoryImpl(localDataSource, uuid);
});

// ============================================================================
// Use Case Providers
// ============================================================================

/// Provider for CreateContact use case
final createContactUseCaseProvider = Provider<CreateContact>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return CreateContact(repository);
});

// ============================================================================
// Stream Providers
// ============================================================================

/// Stream provider for all contacts
final contactsStreamProvider = StreamProvider<List<Contact>>((ref) async* {
  final repository = ref.watch(contactRepositoryProvider);
  await for (final result in repository.watchContacts()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (contacts) => contacts,
    );
  }
});

/// Family provider for individual contact
final contactProvider = FutureProvider.family<Contact, String>((ref, contactId) async {
  final repository = ref.watch(contactRepositoryProvider);
  final result = await repository.getContactById(contactId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (contact) => contact,
  );
});

/// Provider for contact search
final contactSearchProvider = FutureProvider.family<List<Contact>, String>((ref, query) async {
  final repository = ref.watch(contactRepositoryProvider);
  final result = await repository.searchContacts(query);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (contacts) => contacts,
  );
});

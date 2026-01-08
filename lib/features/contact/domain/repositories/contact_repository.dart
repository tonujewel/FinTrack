import 'package:dartz/dartz.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../entities/contact.dart';

/// Contact repository interface
abstract class ContactRepository {
  /// Watch all contacts
  Stream<Either<Failure, List<Contact>>> watchContacts();

  /// Get contact by ID
  Future<Either<Failure, Contact>> getContactById(String id);

  /// Create contact
  Future<Either<Failure, String>> createContact({
    required String name,
    required ContactType type,
    String? phone,
    String? email,
    String? note,
  });

  /// Update contact
  Future<Either<Failure, void>> updateContact(Contact contact);

  /// Soft delete contact
  Future<Either<Failure, void>> deleteContact(String id);

  /// Restore contact
  Future<Either<Failure, void>> restoreContact(String id);

  /// Search contacts by name
  Future<Either<Failure, List<Contact>>> searchContacts(String query);
}

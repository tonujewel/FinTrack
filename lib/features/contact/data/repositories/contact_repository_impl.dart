import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/contact_repository.dart';
import '../datasources/contact_local_data_source.dart';
import '../models/contact_model.dart';

/// Contact repository implementation
class ContactRepositoryImpl implements ContactRepository {
  final ContactLocalDataSource _localDataSource;
  final Uuid _uuid;

  ContactRepositoryImpl(this._localDataSource, this._uuid);

  @override
  Stream<Either<Failure, List<Contact>>> watchContacts() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAllContacts();
        yield Right(models.map((model) => model.toEntity()).toList());
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Contact>> getContactById(String id) async {
    try {
      final model = await _localDataSource.getContactById(id);
      if (model == null) {
        return const Left(DatabaseFailure('Contact not found'));
      }
      return Right(model.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createContact({
    required String name,
    required ContactType type,
    String? phone,
    String? email,
    String? note,
  }) async {
    try {
      // Validation
      if (name.trim().isEmpty) {
        return const Left(ValidationFailure('Contact name is required'));
      }

      // Email validation
      if (email != null && email.isNotEmpty) {
        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        if (!emailRegex.hasMatch(email)) {
          return const Left(ValidationFailure('Invalid email format'));
        }
      }

      final contactId = _uuid.v4();
      final now = DateTime.now();

      final model = ContactModel(
        id: contactId,
        name: name.trim(),
        type: type.name,
        phone: phone?.trim(),
        email: email?.trim(),
        note: note?.trim(),
        createdAt: now.toIso8601String(),
        isDeleted: 0,
      );

      await _localDataSource.insertContact(model);
      return Right(contactId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateContact(Contact contact) async {
    try {
      final model = ContactModel.fromEntity(contact);
      await _localDataSource.updateContact(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteContact(String id) async {
    try {
      await _localDataSource.deleteContact(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> restoreContact(String id) async {
    try {
      await _localDataSource.restoreContact(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Contact>>> searchContacts(String query) async {
    try {
      if (query.trim().isEmpty) {
        final models = await _localDataSource.getAllContacts();
        return Right(models.map((model) => model.toEntity()).toList());
      }

      final models = await _localDataSource.searchContacts(query.trim());
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}

import 'package:dartz/dartz.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../repositories/contact_repository.dart';

/// Use case for creating a new contact
class CreateContact {
  final ContactRepository _repository;

  CreateContact(this._repository);

  Future<Either<Failure, String>> call({
    required String name,
    required ContactType type,
    String? phone,
    String? email,
    String? note,
  }) async {
    // Validation
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Contact name is required'));
    }

    // Email validation (basic)
    if (email != null && email.isNotEmpty) {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(email)) {
        return const Left(ValidationFailure('Invalid email format'));
      }
    }

    // Phone validation (basic - just check if not empty if provided)
    if (phone != null && phone.isNotEmpty && phone.trim().length < 3) {
      return const Left(ValidationFailure('Phone number too short'));
    }

    // Delegate to repository
    return await _repository.createContact(
      name: name,
      type: type,
      phone: phone,
      email: email,
      note: note,
    );
  }
}

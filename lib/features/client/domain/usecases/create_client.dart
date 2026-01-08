import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/client_repository.dart';

class CreateClient {
  final ClientRepository _repository;

  CreateClient(this._repository);

  Future<Either<Failure, String>> call({
    required String name,
    String? phone,
    String? email,
    String? note,
  }) async {
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Client name is required'));
    }

    if (email != null && email.isNotEmpty) {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(email)) {
        return const Left(ValidationFailure('Invalid email format'));
      }
    }

    return await _repository.createClient(
      name: name,
      phone: phone,
      email: email,
      note: note,
    );
  }
}

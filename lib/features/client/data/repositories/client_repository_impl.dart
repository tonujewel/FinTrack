import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';
import '../datasources/client_local_data_source.dart';
import '../models/client_model.dart';

class ClientRepositoryImpl implements ClientRepository {
  final ClientLocalDataSource _localDataSource;
  final Uuid _uuid;

  ClientRepositoryImpl(this._localDataSource, this._uuid);

  @override
  Stream<Either<Failure, List<Client>>> watchClients() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAllClients();
        yield Right(models.map((model) => model.toEntity()).toList());
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Client>> getClientById(String id) async {
    try {
      final model = await _localDataSource.getClientById(id);
      if (model == null) {
        return const Left(DatabaseFailure('Client not found'));
      }
      return Right(model.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createClient({
    required String name,
    String? phone,
    String? email,
    String? note,
  }) async {
    try {
      if (name.trim().isEmpty) {
        return const Left(ValidationFailure('Client name is required'));
      }

      if (email != null && email.isNotEmpty) {
        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        if (!emailRegex.hasMatch(email)) {
          return const Left(ValidationFailure('Invalid email format'));
        }
      }

      final clientId = _uuid.v4();
      final now = DateTime.now();

      final model = ClientModel(
        id: clientId,
        name: name.trim(),
        phone: phone?.trim(),
        email: email?.trim(),
        note: note?.trim(),
        createdAt: now.toIso8601String(),
        isDeleted: 0,
      );

      await _localDataSource.insertClient(model);
      return Right(clientId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateClient(Client client) async {
    try {
      final model = ClientModel.fromEntity(client);
      await _localDataSource.updateClient(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteClient(String id) async {
    try {
      await _localDataSource.deleteClient(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> restoreClient(String id) async {
    try {
      await _localDataSource.restoreClient(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Client>>> searchClients(String query) async {
    try {
      if (query.trim().isEmpty) {
        final models = await _localDataSource.getAllClients();
        return Right(models.map((model) => model.toEntity()).toList());
      }

      final models = await _localDataSource.searchClients(query.trim());
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}

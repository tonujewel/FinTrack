import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/client.dart';

/// Client repository interface
abstract class ClientRepository {
  /// Watch all clients
  Stream<Either<Failure, List<Client>>> watchClients();

  /// Get client by ID
  Future<Either<Failure, Client>> getClientById(String id);

  /// Create client
  Future<Either<Failure, String>> createClient({
    required String name,
    String? phone,
    String? email,
    String? note,
  });

  /// Update client
  Future<Either<Failure, void>> updateClient(Client client);

  /// Soft delete client
  Future<Either<Failure, void>> deleteClient(String id);

  /// Restore client
  Future<Either<Failure, void>> restoreClient(String id);

  /// Search clients by name
  Future<Either<Failure, List<Client>>> searchClients(String query);
}

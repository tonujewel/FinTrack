import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasources/client_local_data_source.dart';
import '../../data/repositories/client_repository_impl.dart';
import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/usecases/create_client.dart';

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

final clientLocalDataSourceProvider = Provider<ClientLocalDataSource>((ref) {
  final databaseHelper = ref.watch(databaseHelperProvider);
  return ClientLocalDataSource(databaseHelper);
});

final uuidProvider = Provider<Uuid>((ref) => const Uuid());

final clientRepositoryProvider = Provider<ClientRepository>((ref) {
  final localDataSource = ref.watch(clientLocalDataSourceProvider);
  final uuid = ref.watch(uuidProvider);
  return ClientRepositoryImpl(localDataSource, uuid);
});

final createClientUseCaseProvider = Provider<CreateClient>((ref) {
  final repository = ref.watch(clientRepositoryProvider);
  return CreateClient(repository);
});

final clientsStreamProvider = StreamProvider<List<Client>>((ref) async* {
  final repository = ref.watch(clientRepositoryProvider);
  await for (final result in repository.watchClients()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (clients) => clients,
    );
  }
});

final clientProvider = FutureProvider.family<Client, String>((ref, clientId) async {
  final repository = ref.watch(clientRepositoryProvider);
  final result = await repository.getClientById(clientId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (client) => client,
  );
});

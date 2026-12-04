import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/client_model.dart';
import 'package:code_way/core/repositories/base_collection_repository.dart';
import 'package:code_way/core/services/storage_service.dart';

class ClientsRepository extends BaseOrderedCollectionRepository<ClientModel> {
  final StorageService _storageService;

  ClientsRepository({
    super.firestore,
    StorageService? storageService,
  })  : _storageService = storageService ?? StorageService(),
        super(
          collectionName: 'clients',
          fromFirestore: ClientModel.fromFirestore,
        );

  Future<String> saveClient(ClientModel client, {bool isNew = false}) async {
    if (isNew || client.id.isEmpty) {
      final docRef = collection.doc();
      await docRef.set(client.toMap(isNew: true));
      return docRef.id;
    }
    await collection.doc(client.id).set(
          client.toMap(isNew: false),
          SetOptions(merge: true),
        );
    return client.id;
  }

  Future<void> updateLogoFile(String id, Map<String, dynamic> fileRefMap) async {
    await collection.doc(id).set(
      {
        'logoFile': fileRefMap,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<bool> isMediaReferencedElsewhere(
    String referenceKey, {
    String? excludingClientId,
  }) async {
    if (referenceKey.isEmpty) return false;
    final all = await fetchAllAdmin();
    return all.any((c) =>
        (excludingClientId == null || c.id != excludingClientId) &&
        c.logoFile.referenceKey == referenceKey);
  }

  Future<void> deleteClientWithMedia(ClientModel client) async {
    final key = client.logoFile.referenceKey;
    if (key.isNotEmpty) {
      final stillUsed = await isMediaReferencedElsewhere(
        key,
        excludingClientId: client.id,
      );
      if (!stillUsed) {
        await _storageService.deleteMedia(client.logoFile);
      }
    }
    await delete(client.id);
  }
}

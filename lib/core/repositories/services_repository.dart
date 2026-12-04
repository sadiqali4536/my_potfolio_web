import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/service_model.dart';
import 'package:code_way/core/repositories/base_collection_repository.dart';
import 'package:code_way/core/services/storage_service.dart';

class ServicesRepository extends BaseOrderedCollectionRepository<ServiceModel> {
  final StorageService _storageService;

  ServicesRepository({
    super.firestore,
    StorageService? storageService,
  })  : _storageService = storageService ?? StorageService(),
        super(
          collectionName: 'services',
          fromFirestore: ServiceModel.fromFirestore,
        );

  Future<String> saveService(ServiceModel service, {bool isNew = false}) async {
    if (isNew || service.id.isEmpty) {
      final docRef = collection.doc();
      await docRef.set(service.toMap(isNew: true));
      return docRef.id;
    }
    await collection.doc(service.id).set(
          service.toMap(isNew: false),
          SetOptions(merge: true),
        );
    return service.id;
  }

  Future<void> updateIconFile(String id, Map<String, dynamic> fileRefMap) async {
    await collection.doc(id).set(
      {
        'iconFile': fileRefMap,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<bool> isMediaReferencedElsewhere(
    String referenceKey, {
    String? excludingServiceId,
  }) async {
    if (referenceKey.isEmpty) return false;
    final all = await fetchAllAdmin();
    return all.any((s) =>
        (excludingServiceId == null || s.id != excludingServiceId) &&
        s.iconFile.referenceKey == referenceKey);
  }

  Future<void> deleteServiceWithMedia(ServiceModel service) async {
    final key = service.iconFile.referenceKey;
    if (key.isNotEmpty) {
      final stillUsed = await isMediaReferencedElsewhere(
        key,
        excludingServiceId: service.id,
      );
      if (!stillUsed) {
        await _storageService.deleteMedia(service.iconFile);
      }
    }
    await delete(service.id);
  }
}

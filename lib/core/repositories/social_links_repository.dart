import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/social_link_model.dart';
import 'package:code_way/core/models/storage_file_ref.dart';
import 'package:code_way/core/repositories/base_collection_repository.dart';
import 'package:code_way/core/services/storage_service.dart';

class SocialLinksRepository
    extends BaseOrderedCollectionRepository<SocialLinkModel> {
  final StorageService _storageService;

  SocialLinksRepository({
    super.firestore,
    StorageService? storageService,
  })  : _storageService = storageService ?? StorageService(),
        super(
          collectionName: 'social_links',
          fromFirestore: SocialLinkModel.fromFirestore,
        );

  Future<String> saveSocialLink(
    SocialLinkModel link, {
    bool isNew = false,
  }) async {
    if (isNew || link.id.isEmpty) {
      final docRef = collection.doc();
      await docRef.set(link.toMap(isNew: true));
      return docRef.id;
    }
    await collection.doc(link.id).set(
          link.toMap(isNew: false),
          SetOptions(merge: true),
        );
    return link.id;
  }

  Future<void> updateIconFile(String id, StorageFileRef ref) async {
    await collection.doc(id).set(
      {
        'iconFile': ref.toMap(includeServerTimestamp: true),
        'imageUrl': ref.downloadUrl,
        'imageKitFileId': ref.imageKitFileId,
        'imageFileName': ref.fileName,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<bool> isMediaReferencedElsewhere(
    String referenceKey, {
    String? excludingId,
  }) async {
    if (referenceKey.isEmpty) return false;
    final all = await fetchAllAdmin();
    return all.any((s) =>
        (excludingId == null || s.id != excludingId) &&
        s.iconFile.referenceKey == referenceKey);
  }

  Future<void> deleteSocialLinkWithMedia(SocialLinkModel item) async {
    final key = item.iconFile.referenceKey;
    if (key.isNotEmpty) {
      final stillUsed = await isMediaReferencedElsewhere(
        key,
        excludingId: item.id,
      );
      if (!stillUsed) {
        await _storageService.deleteMedia(item.iconFile);
      }
    }
    await delete(item.id);
  }
}

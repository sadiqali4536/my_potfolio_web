import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/skill_model.dart';
import 'package:code_way/core/repositories/base_collection_repository.dart';
import 'package:code_way/core/services/storage_service.dart';

class SkillsRepository extends BaseOrderedCollectionRepository<SkillModel> {
  final StorageService _storageService;

  SkillsRepository({
    super.firestore,
    StorageService? storageService,
  })  : _storageService = storageService ?? StorageService(),
        super(
          collectionName: 'skills',
          fromFirestore: SkillModel.fromFirestore,
        );

  Future<String> saveSkill(SkillModel skill, {bool isNew = false}) async {
    if (isNew || skill.id.isEmpty) {
      final docRef = collection.doc();
      await docRef.set(skill.toMap(isNew: true));
      return docRef.id;
    }
    await collection.doc(skill.id).set(
          skill.toMap(isNew: false),
          SetOptions(merge: true),
        );
    return skill.id;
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
    String? excludingSkillId,
  }) async {
    if (referenceKey.isEmpty) return false;
    final all = await fetchAllAdmin();
    return all.any((s) =>
        (excludingSkillId == null || s.id != excludingSkillId) &&
        s.iconFile.referenceKey == referenceKey);
  }

  Future<void> deleteSkillWithMedia(SkillModel skill) async {
    final key = skill.iconFile.referenceKey;
    if (key.isNotEmpty) {
      final stillUsed = await isMediaReferencedElsewhere(
        key,
        excludingSkillId: skill.id,
      );
      if (!stillUsed) {
        await _storageService.deleteMedia(skill.iconFile);
      }
    }
    await delete(skill.id);
  }
}

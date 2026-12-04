import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/project_model.dart';
import 'package:code_way/core/repositories/base_collection_repository.dart';
import 'package:code_way/core/services/storage_service.dart';

class ProjectsRepository extends BaseOrderedCollectionRepository<ProjectModel> {
  final StorageService _storageService;

  ProjectsRepository({
    super.firestore,
    StorageService? storageService,
  })  : _storageService = storageService ?? StorageService(),
        super(
          collectionName: 'projects',
          fromFirestore: ProjectModel.fromFirestore,
        );

  Future<ProjectModel?> fetchById(String id) async {
    final snap = await collection.doc(id).get();
    if (!snap.exists) return null;
    return ProjectModel.fromFirestore(snap);
  }

  Future<String> saveProject(ProjectModel project, {bool isNew = false}) async {
    if (isNew || project.id.isEmpty) {
      final docRef = collection.doc();
      await docRef.set(project.toMap(isNew: true));
      return docRef.id;
    }
    await collection.doc(project.id).set(
          project.toMap(isNew: false),
          SetOptions(merge: true),
        );
    return project.id;
  }

  Future<void> updateCoverImage(String id, dynamic fileRefMap) async {
    await collection.doc(id).set(
      {
        'coverImage': fileRefMap,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> updateGallery(String id, List<Map<String, dynamic>> gallery) async {
    await collection.doc(id).set(
      {
        'gallery': gallery,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Checks if an ImageKit `fileId` or legacy `storagePath` is still referenced
  /// by any other project document.
  Future<bool> isMediaReferencedElsewhere(
    String referenceKey, {
    String? excludingProjectId,
  }) async {
    if (referenceKey.isEmpty) return false;
    final all = await fetchAllAdmin(limit: 300);
    for (final p in all) {
      if (excludingProjectId != null && p.id == excludingProjectId) continue;
      if (p.coverImage.referenceKey == referenceKey) return true;
      if (p.gallery.any((g) => g.referenceKey == referenceKey)) return true;
    }
    return false;
  }

  /// Deletes unreferenced ImageKit / Storage assets FIRST, then deletes the
  /// Firestore document so failed remote deletions do not leave orphaned media.
  Future<void> deleteProjectWithMedia(ProjectModel project) async {
    final refsToDelete = <dynamic>[
      if (project.coverImage.isNotEmpty &&
          project.coverImage.referenceKey.isNotEmpty)
        project.coverImage,
      ...project.gallery
          .where((g) => g.isNotEmpty && g.referenceKey.isNotEmpty),
    ];

    final seenKeys = <String>{};
    for (final ref in refsToDelete) {
      final key = ref.referenceKey as String;
      if (!seenKeys.add(key)) continue;
      final stillUsed = await isMediaReferencedElsewhere(
        key,
        excludingProjectId: project.id,
      );
      if (!stillUsed) {
        await _storageService.deleteMedia(ref);
      }
    }

    await delete(project.id);
  }
}

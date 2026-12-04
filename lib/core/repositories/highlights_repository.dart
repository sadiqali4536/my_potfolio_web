import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/highlight_model.dart';
import 'package:code_way/core/repositories/base_collection_repository.dart';

class HighlightsRepository
    extends BaseOrderedCollectionRepository<HighlightModel> {
  HighlightsRepository({super.firestore})
      : super(
          collectionName: 'highlights',
          fromFirestore: HighlightModel.fromFirestore,
        );

  Future<String> saveHighlight(
    HighlightModel highlight, {
    bool isNew = false,
  }) async {
    if (isNew || highlight.id.isEmpty) {
      final docRef = collection.doc();
      await docRef.set(highlight.toMap(isNew: true));
      return docRef.id;
    }
    await collection.doc(highlight.id).set(
          highlight.toMap(isNew: false),
          SetOptions(merge: true),
        );
    return highlight.id;
  }
}

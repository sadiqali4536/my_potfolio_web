import 'package:cloud_firestore/cloud_firestore.dart';

class PaginatedResult<T> {
  final List<T> items;
  final DocumentSnapshot<Map<String, dynamic>>? lastDocument;
  final bool hasMore;

  const PaginatedResult({
    required this.items,
    required this.lastDocument,
    required this.hasMore,
  });
}

/// Shared Firestore repository for ordered, toggleable portfolio collections.
class BaseOrderedCollectionRepository<T> {
  final FirebaseFirestore firestore;
  final String collectionName;
  final T Function(DocumentSnapshot<Map<String, dynamic>> doc) fromFirestore;

  BaseOrderedCollectionRepository({
    FirebaseFirestore? firestore,
    required this.collectionName,
    required this.fromFirestore,
  }) : firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get collection =>
      firestore.collection(collectionName);

  Future<List<T>> fetchPublic({int limit = 100}) async {
    final snap = await collection
        .where('isVisible', isEqualTo: true)
        .orderBy('sortOrder')
        .limit(limit)
        .get();
    return snap.docs.map(fromFirestore).toList();
  }

  Future<List<T>> fetchAllAdmin({int limit = 200}) async {
    final snap = await collection.orderBy('sortOrder').limit(limit).get();
    return snap.docs.map(fromFirestore).toList();
  }

  Future<PaginatedResult<T>> fetchPageAdmin({
    int pageSize = 20,
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
  }) async {
    Query<Map<String, dynamic>> query =
        collection.orderBy('sortOrder').limit(pageSize);
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }
    final snap = await query.get();
    final items = snap.docs.map(fromFirestore).toList();
    return PaginatedResult<T>(
      items: items,
      lastDocument: snap.docs.isNotEmpty ? snap.docs.last : null,
      hasMore: snap.docs.length == pageSize,
    );
  }

  Future<bool> hasAnyDocuments() async {
    final snap = await collection.limit(1).get();
    return snap.docs.isNotEmpty;
  }

  Future<String> create(Map<String, dynamic> data, {String? customId}) async {
    if (customId != null && customId.isNotEmpty) {
      await collection.doc(customId).set(data);
      return customId;
    }
    final docRef = await collection.add(data);
    return docRef.id;
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    await collection.doc(id).update(data);
  }

  Future<void> set(String id, Map<String, dynamic> data, {bool merge = true}) async {
    await collection.doc(id).set(data, SetOptions(merge: merge));
  }

  Future<void> toggleVisibility(String id, bool isVisible) async {
    await collection.doc(id).update({
      'isVisible': isVisible,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String id) async {
    await collection.doc(id).delete();
  }

  Future<void> updateSortOrders(List<String> orderedIds) async {
    final batch = firestore.batch();
    for (int i = 0; i < orderedIds.length; i++) {
      batch.update(collection.doc(orderedIds[i]), {
        'sortOrder': i + 1,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}

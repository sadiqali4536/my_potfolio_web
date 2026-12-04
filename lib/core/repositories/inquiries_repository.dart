import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/inquiry_model.dart';
import 'package:code_way/core/repositories/base_collection_repository.dart';

class InquiriesRepository {
  final FirebaseFirestore _firestore;
  static const String collectionName = 'inquiries';

  InquiriesRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(collectionName);

  /// Public visitor contact form submission.
  /// Security rules enforce `isRead == false`, `isReplied == false`, and server timestamp.
  Future<void> submitInquiry({
    required String name,
    required String email,
    required String project,
  }) async {
    final model = InquiryModel(
      id: '',
      name: name.trim(),
      email: email.trim(),
      project: project.trim(),
    );
    await _collection.add(model.toCreateMap());
  }

  /// Admin-only paginated inquiry list.
  Future<PaginatedResult<InquiryModel>> fetchInquiriesPage({
    bool descending = true,
    int pageSize = 25,
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
  }) async {
    Query<Map<String, dynamic>> query = _collection
        .orderBy('createdAt', descending: descending)
        .limit(pageSize);
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }
    final snap = await query.get();
    final items = snap.docs.map(InquiryModel.fromFirestore).toList();
    return PaginatedResult<InquiryModel>(
      items: items,
      lastDocument: snap.docs.isNotEmpty ? snap.docs.last : null,
      hasMore: snap.docs.length == pageSize,
    );
  }

  Future<List<InquiryModel>> fetchAllInquiries({
    bool descending = true,
    int limit = 200,
  }) async {
    final snap = await _collection
        .orderBy('createdAt', descending: descending)
        .limit(limit)
        .get();
    return snap.docs.map(InquiryModel.fromFirestore).toList();
  }

  Future<void> markRead(String id, bool isRead) async {
    await _collection.doc(id).update({'isRead': isRead});
  }

  Future<void> markReplied(String id, bool isReplied) async {
    await _collection.doc(id).update({
      'isReplied': isReplied,
      'repliedAt': isReplied ? FieldValue.serverTimestamp() : null,
      if (isReplied) 'isRead': true,
    });
  }

  Future<void> deleteInquiry(String id) async {
    await _collection.doc(id).delete();
  }
}

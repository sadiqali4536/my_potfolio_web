import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/models/portfolio_profile_model.dart';
import 'package:code_way/core/models/storage_file_ref.dart';

class PortfolioRepository {
  final FirebaseFirestore _firestore;
  static const String collectionName = 'portfolio';
  static const String mainDocId = 'main';

  PortfolioRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _docRef =>
      _firestore.collection(collectionName).doc(mainDocId);

  Future<PortfolioProfileModel?> fetchPublicProfile() async {
    final snap = await _docRef.get();
    if (!snap.exists || snap.data() == null) return null;
    final model = PortfolioProfileModel.fromMap(snap.data()!);
    return model.isVisible ? model : null;
  }

  Future<PortfolioProfileModel> fetchAdminProfile() async {
    final snap = await _docRef.get();
    if (!snap.exists || snap.data() == null) {
      return DefaultPortfolioData.profile;
    }
    return PortfolioProfileModel.fromMap(snap.data()!);
  }

  Future<bool> exists() async {
    final snap = await _docRef.get();
    return snap.exists;
  }

  Future<void> saveProfile(PortfolioProfileModel profile) async {
    await _docRef.set(
      profile.toMap(includeServerTimestamp: true),
      SetOptions(merge: true),
    );
  }

  Future<void> updateProfileImage(StorageFileRef ref) async {
    await _docRef.set(
      {
        'profileImage': ref.toMap(includeServerTimestamp: true),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> updateResumeFile(StorageFileRef ref) async {
    await _docRef.set(
      {
        'resumeFile': ref.toMap(includeServerTimestamp: true),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}

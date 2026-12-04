import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/models/site_settings_model.dart';

class SettingsRepository {
  final FirebaseFirestore _firestore;
  static const String collectionName = 'settings';
  static const String generalDocId = 'general';

  SettingsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _docRef =>
      _firestore.collection(collectionName).doc(generalDocId);

  Future<SiteSettingsModel?> fetchPublicSettings() async {
    final snap = await _docRef.get();
    if (!snap.exists || snap.data() == null) return null;
    final model = SiteSettingsModel.fromMap(snap.data()!);
    return model.isVisible ? model : null;
  }

  Future<SiteSettingsModel> fetchAdminSettings() async {
    final snap = await _docRef.get();
    if (!snap.exists || snap.data() == null) {
      return DefaultPortfolioData.settings;
    }
    return SiteSettingsModel.fromMap(snap.data()!);
  }

  Future<bool> exists() async {
    final snap = await _docRef.get();
    return snap.exists;
  }

  Future<void> saveSettings(SiteSettingsModel settings) async {
    await _docRef.set(
      settings.toMap(includeServerTimestamp: true),
      SetOptions(merge: true),
    );
  }
}

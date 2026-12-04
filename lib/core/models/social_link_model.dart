import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/storage_file_ref.dart';

class SocialLinkModel {
  final String id;
  final String platform;
  final String label;
  final String url;
  final String iconKey;
  final StorageFileRef iconFile;
  final String assetPath;
  final int sortOrder;
  final bool isVisible;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SocialLinkModel({
    required this.id,
    required this.platform,
    required this.label,
    required this.url,
    this.iconKey = '',
    this.iconFile = const StorageFileRef(),
    this.assetPath = '',
    this.sortOrder = 0,
    this.isVisible = true,
    this.createdAt,
    this.updatedAt,
  });

  factory SocialLinkModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? {};
    return SocialLinkModel.fromMap(map, id: doc.id);
  }

  factory SocialLinkModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final parsedIconFile = map['iconFile'] != null
        ? StorageFileRef.fromMap(map['iconFile'])
        : StorageFileRef.fromMap({
            'imageUrl': map['imageUrl'] ?? '',
            'imageKitFileId': map['imageKitFileId'] ?? '',
            'fileName': map['imageFileName'] ?? '',
          });

    return SocialLinkModel(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      platform: (map['platform'] ?? 'other').toString(),
      label: (map['label'] ?? '').toString(),
      url: (map['url'] ?? '').toString(),
      iconKey: (map['iconKey'] ?? '').toString(),
      iconFile: parsedIconFile,
      assetPath: (map['assetPath'] ?? '').toString(),
      sortOrder:
          (map['sortOrder'] is num) ? (map['sortOrder'] as num).toInt() : 0,
      isVisible: map['isVisible'] is bool
          ? map['isVisible'] as bool
          : (map['isActive'] is bool ? map['isActive'] as bool : true),
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: (map['updatedAt'] is Timestamp)
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'platform': platform,
      'label': label,
      'url': url,
      'iconKey': iconKey,
      'iconFile': iconFile.toMap(),
      'imageUrl': iconFile.downloadUrl,
      'imageKitFileId': iconFile.imageKitFileId,
      'imageFileName': iconFile.fileName,
      'assetPath': assetPath,
      'sortOrder': sortOrder,
      'isVisible': isVisible,
      'isActive': isVisible,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  SocialLinkModel copyWith({
    String? id,
    String? platform,
    String? label,
    String? url,
    String? iconKey,
    StorageFileRef? iconFile,
    String? assetPath,
    int? sortOrder,
    bool? isVisible,
  }) {
    return SocialLinkModel(
      id: id ?? this.id,
      platform: platform ?? this.platform,
      label: label ?? this.label,
      url: url ?? this.url,
      iconKey: iconKey ?? this.iconKey,
      iconFile: iconFile ?? this.iconFile,
      assetPath: assetPath ?? this.assetPath,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

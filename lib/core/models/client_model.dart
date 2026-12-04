import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/storage_file_ref.dart';

class ClientModel {
  final String id;
  final String name;
  final StorageFileRef logoFile;
  final String assetPath;
  final String websiteUrl;
  final String playStoreUrl;
  final String appStoreUrl;
  final String description;
  final int sortOrder;
  final bool isVisible;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ClientModel({
    required this.id,
    required this.name,
    this.logoFile = const StorageFileRef(),
    this.assetPath = '',
    this.websiteUrl = '',
    this.playStoreUrl = '',
    this.appStoreUrl = '',
    this.description = '',
    this.sortOrder = 0,
    this.isVisible = true,
    this.createdAt,
    this.updatedAt,
  });

  factory ClientModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? {};
    return ClientModel.fromMap(map, id: doc.id);
  }

  factory ClientModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return ClientModel(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      logoFile: StorageFileRef.fromMap(map['logoFile']),
      assetPath: (map['assetPath'] ?? '').toString(),
      websiteUrl: (map['websiteUrl'] ?? '').toString(),
      playStoreUrl: (map['playStoreUrl'] ?? '').toString(),
      appStoreUrl: (map['appStoreUrl'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      sortOrder:
          (map['sortOrder'] is num) ? (map['sortOrder'] as num).toInt() : 0,
      isVisible: map['isVisible'] is bool ? map['isVisible'] as bool : true,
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
      'name': name,
      'logoFile': logoFile.toMap(),
      'assetPath': assetPath,
      'websiteUrl': websiteUrl,
      'playStoreUrl': playStoreUrl,
      'appStoreUrl': appStoreUrl,
      'description': description,
      'sortOrder': sortOrder,
      'isVisible': isVisible,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  ClientModel copyWith({
    String? id,
    String? name,
    StorageFileRef? logoFile,
    String? assetPath,
    String? websiteUrl,
    String? playStoreUrl,
    String? appStoreUrl,
    String? description,
    int? sortOrder,
    bool? isVisible,
  }) {
    return ClientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      logoFile: logoFile ?? this.logoFile,
      assetPath: assetPath ?? this.assetPath,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      playStoreUrl: playStoreUrl ?? this.playStoreUrl,
      appStoreUrl: appStoreUrl ?? this.appStoreUrl,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

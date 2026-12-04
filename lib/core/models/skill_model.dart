import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/storage_file_ref.dart';

class SkillModel {
  final String id;
  final String name;
  final String category;
  final String iconKey;
  final StorageFileRef iconFile;
  final String assetPath;
  final int sortOrder;
  final bool isVisible;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SkillModel({
    required this.id,
    required this.name,
    this.category = 'Mobile',
    this.iconKey = '',
    this.iconFile = const StorageFileRef(),
    this.assetPath = '',
    this.sortOrder = 0,
    this.isVisible = true,
    this.createdAt,
    this.updatedAt,
  });

  factory SkillModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? {};
    return SkillModel.fromMap(map, id: doc.id);
  }

  factory SkillModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return SkillModel(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      category: (map['category'] ?? 'Mobile').toString(),
      iconKey: (map['iconKey'] ?? '').toString(),
      iconFile: StorageFileRef.fromMap(map['iconFile']),
      assetPath: (map['assetPath'] ?? '').toString(),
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
      'category': category,
      'iconKey': iconKey,
      'iconFile': iconFile.toMap(),
      'assetPath': assetPath,
      'sortOrder': sortOrder,
      'isVisible': isVisible,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  SkillModel copyWith({
    String? id,
    String? name,
    String? category,
    String? iconKey,
    StorageFileRef? iconFile,
    String? assetPath,
    int? sortOrder,
    bool? isVisible,
  }) {
    return SkillModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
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

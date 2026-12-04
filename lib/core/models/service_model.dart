import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:code_way/core/models/storage_file_ref.dart';

class ServiceModel {
  final String id;
  final String title;
  final String shortDescription;
  final String fullDescription;
  final String iconKey;
  final StorageFileRef iconFile;
  final int bgColorHex;
  final int iconColorHex;
  final List<String> features;
  final int sortOrder;
  final bool isVisible;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ServiceModel({
    required this.id,
    required this.title,
    required this.shortDescription,
    this.fullDescription = '',
    this.iconKey = 'phone_android',
    this.iconFile = const StorageFileRef(),
    this.bgColorHex = 0xFFE8F3FF,
    this.iconColorHex = 0xFF007BFF,
    this.features = const [],
    this.sortOrder = 0,
    this.isVisible = true,
    this.createdAt,
    this.updatedAt,
  });

  Color get bgColor => Color(bgColorHex);
  Color get iconColor => Color(iconColorHex);
  IconData get iconData => iconFromKey(iconKey);

  static IconData iconFromKey(String key) {
    switch (key) {
      case 'phone_android':
        return Icons.phone_android;
      case 'web':
        return Icons.web;
      case 'desktop_mac_outlined':
        return Icons.desktop_mac_outlined;
      case 'brush':
        return Icons.brush;
      case 'cloud':
        return Icons.cloud;
      case 'settings_suggest':
        return Icons.settings_suggest;
      case 'code':
        return Icons.code;
      case 'security':
        return Icons.security;
      case 'storage':
        return Icons.storage;
      default:
        return Icons.phone_android;
    }
  }

  static const List<MapEntry<String, String>> availableIconKeys = [
    MapEntry('phone_android', 'Mobile App'),
    MapEntry('web', 'Web App'),
    MapEntry('desktop_mac_outlined', 'Desktop App'),
    MapEntry('brush', 'UI/UX Design'),
    MapEntry('cloud', 'API & Cloud'),
    MapEntry('settings_suggest', 'Custom Solutions'),
    MapEntry('code', 'Code'),
    MapEntry('security', 'Security'),
    MapEntry('storage', 'Database'),
  ];

  factory ServiceModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? {};
    return ServiceModel.fromMap(map, id: doc.id);
  }

  factory ServiceModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawFeatures = map['features'];
    final featuresList = rawFeatures is List
        ? rawFeatures
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    return ServiceModel(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      shortDescription:
          (map['shortDescription'] ?? map['description'] ?? '').toString(),
      fullDescription: (map['fullDescription'] ?? '').toString(),
      iconKey: (map['iconKey'] ?? 'phone_android').toString(),
      iconFile: StorageFileRef.fromMap(map['iconFile']),
      bgColorHex: (map['bgColorHex'] is num)
          ? (map['bgColorHex'] as num).toInt()
          : 0xFFE8F3FF,
      iconColorHex: (map['iconColorHex'] is num)
          ? (map['iconColorHex'] as num).toInt()
          : 0xFF007BFF,
      features: featuresList,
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
      'title': title,
      'shortDescription': shortDescription,
      'fullDescription': fullDescription,
      'description': shortDescription,
      'iconKey': iconKey,
      'iconFile': iconFile.toMap(),
      'bgColorHex': bgColorHex,
      'iconColorHex': iconColorHex,
      'features': features,
      'sortOrder': sortOrder,
      'isVisible': isVisible,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toLegacyMap() {
    return {
      'id': id,
      'title': title,
      'description': shortDescription,
      'fullDescription': fullDescription,
      'icon': iconData,
      'iconUrl': iconFile.downloadUrl,
      'bgColor': bgColor,
      'iconColor': iconColor,
      'features': features,
    };
  }

  ServiceModel copyWith({
    String? id,
    String? title,
    String? shortDescription,
    String? fullDescription,
    String? iconKey,
    StorageFileRef? iconFile,
    int? bgColorHex,
    int? iconColorHex,
    List<String>? features,
    int? sortOrder,
    bool? isVisible,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      title: title ?? this.title,
      shortDescription: shortDescription ?? this.shortDescription,
      fullDescription: fullDescription ?? this.fullDescription,
      iconKey: iconKey ?? this.iconKey,
      iconFile: iconFile ?? this.iconFile,
      bgColorHex: bgColorHex ?? this.bgColorHex,
      iconColorHex: iconColorHex ?? this.iconColorHex,
      features: features ?? this.features,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

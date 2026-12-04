import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:code_way/core/models/storage_file_ref.dart';

class ProjectModel {
  final String id;
  final String title;
  final String shortDescription;
  final String fullDescription;
  final String category;
  final StorageFileRef coverImage;
  final List<String> technologies;
  final List<String> features;
  final List<StorageFileRef> gallery;
  final String githubUrl;
  final String playStoreUrl;
  final String appStoreUrl;
  final String websiteUrl;
  final int accentColorValue;
  final int sortOrder;
  final bool isVisible;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProjectModel({
    required this.id,
    required this.title,
    required this.shortDescription,
    this.fullDescription = '',
    this.category = 'Mobile App',
    this.coverImage = const StorageFileRef(),
    this.technologies = const [],
    this.features = const [],
    this.gallery = const [],
    this.githubUrl = '',
    this.playStoreUrl = '',
    this.appStoreUrl = '',
    this.websiteUrl = '',
    this.accentColorValue = 0xFF007BFF,
    this.sortOrder = 0,
    this.isVisible = true,
    this.createdAt,
    this.updatedAt,
  });

  String get displayDescription =>
      fullDescription.trim().isNotEmpty ? fullDescription : shortDescription;

  List<String> get galleryUrls => gallery
      .map((g) => g.downloadUrl)
      .where((url) => url.isNotEmpty)
      .toList();

  factory ProjectModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ProjectModel.fromMap(data, id: doc.id);
  }

  factory ProjectModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return ProjectModel(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      shortDescription:
          (map['shortDescription'] ?? map['description'] ?? '').toString(),
      fullDescription:
          (map['fullDescription'] ?? map['description'] ?? '').toString(),
      category: (map['category'] ?? 'Mobile App').toString(),
      coverImage: StorageFileRef.fromMap(map['coverImage'] ?? map['image']),
      technologies: _stringList(map['technologies'] ?? map['tech']),
      features: _stringList(map['features']),
      gallery: _galleryList(map['gallery']),
      githubUrl: (map['githubUrl'] ?? '').toString(),
      playStoreUrl: (map['playStoreUrl'] ?? '').toString(),
      appStoreUrl: (map['appStoreUrl'] ?? '').toString(),
      websiteUrl: (map['websiteUrl'] ?? '').toString(),
      accentColorValue: (map['accentColorValue'] is num)
          ? (map['accentColorValue'] as num).toInt()
          : 0xFF007BFF,
      sortOrder:
          (map['sortOrder'] is num) ? (map['sortOrder'] as num).toInt() : 0,
      isVisible: map['isVisible'] is bool ? map['isVisible'] as bool : true,
      createdAt: _parseTimestamp(map['createdAt']),
      updatedAt: _parseTimestamp(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'title': title,
      'shortDescription': shortDescription,
      'fullDescription': fullDescription,
      'description': shortDescription,
      'category': category,
      'coverImage': coverImage.toMap(),
      'technologies': technologies,
      'features': features,
      'gallery': gallery.map((g) => g.toMap()).toList(),
      'githubUrl': githubUrl,
      'playStoreUrl': playStoreUrl,
      'appStoreUrl': appStoreUrl,
      'websiteUrl': websiteUrl,
      'accentColorValue': accentColorValue,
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
      'fullDescription': displayDescription,
      'category': category,
      'image': coverImage.downloadUrl,
      'tech': technologies,
      'features': features,
      'gallery': galleryUrls,
      'githubUrl': githubUrl,
      'playStoreUrl': playStoreUrl,
      'appStoreUrl': appStoreUrl,
      'websiteUrl': websiteUrl,
      'color': Color(accentColorValue),
    };
  }

  ProjectModel copyWith({
    String? id,
    String? title,
    String? shortDescription,
    String? fullDescription,
    String? category,
    StorageFileRef? coverImage,
    List<String>? technologies,
    List<String>? features,
    List<StorageFileRef>? gallery,
    String? githubUrl,
    String? playStoreUrl,
    String? appStoreUrl,
    String? websiteUrl,
    int? accentColorValue,
    int? sortOrder,
    bool? isVisible,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      title: title ?? this.title,
      shortDescription: shortDescription ?? this.shortDescription,
      fullDescription: fullDescription ?? this.fullDescription,
      category: category ?? this.category,
      coverImage: coverImage ?? this.coverImage,
      technologies: technologies ?? this.technologies,
      features: features ?? this.features,
      gallery: gallery ?? this.gallery,
      githubUrl: githubUrl ?? this.githubUrl,
      playStoreUrl: playStoreUrl ?? this.playStoreUrl,
      appStoreUrl: appStoreUrl ?? this.appStoreUrl,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

List<String> _stringList(dynamic raw) {
  if (raw is List) {
    return raw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
  }
  return [];
}

List<StorageFileRef> _galleryList(dynamic raw) {
  if (raw is List) {
    return raw
        .map((e) => StorageFileRef.fromMap(e))
        .where((ref) => ref.isNotEmpty)
        .toList();
  }
  return [];
}

DateTime? _parseTimestamp(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}

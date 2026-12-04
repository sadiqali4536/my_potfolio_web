import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HighlightModel {
  final String id;
  final String title;
  final String value;
  final String description;
  final String iconKey;
  final int colorHex;
  final int sortOrder;
  final bool isVisible;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const HighlightModel({
    required this.id,
    required this.title,
    required this.value,
    this.description = '',
    this.iconKey = '',
    this.colorHex = 0xFFFFC107,
    this.sortOrder = 0,
    this.isVisible = true,
    this.createdAt,
    this.updatedAt,
  });

  Color get color => Color(colorHex);

  factory HighlightModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? {};
    return HighlightModel.fromMap(map, id: doc.id);
  }

  factory HighlightModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return HighlightModel(
      id: id.isNotEmpty ? id : (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      value: (map['value'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      iconKey: (map['iconKey'] ?? '').toString(),
      colorHex:
          (map['colorHex'] is num) ? (map['colorHex'] as num).toInt() : 0xFF2196F3,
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
      'value': value,
      'description': description,
      'iconKey': iconKey,
      'colorHex': colorHex,
      'sortOrder': sortOrder,
      'isVisible': isVisible,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  HighlightModel copyWith({
    String? id,
    String? title,
    String? value,
    String? description,
    String? iconKey,
    int? colorHex,
    int? sortOrder,
    bool? isVisible,
  }) {
    return HighlightModel(
      id: id ?? this.id,
      title: title ?? this.title,
      value: value ?? this.value,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

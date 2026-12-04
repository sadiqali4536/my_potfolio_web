import 'package:cloud_firestore/cloud_firestore.dart';

class InquiryModel {
  final String id;
  final String name;
  final String email;
  final String project;
  final bool isRead;
  final bool isReplied;
  final DateTime? createdAt;
  final DateTime? repliedAt;

  const InquiryModel({
    required this.id,
    required this.name,
    required this.email,
    required this.project,
    this.isRead = false,
    this.isReplied = false,
    this.createdAt,
    this.repliedAt,
  });

  factory InquiryModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? {};
    return InquiryModel(
      id: doc.id,
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      project: (map['project'] ?? '').toString(),
      isRead: map['isRead'] is bool ? map['isRead'] as bool : false,
      isReplied: map['isReplied'] is bool ? map['isReplied'] as bool : false,
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
      repliedAt: (map['repliedAt'] is Timestamp)
          ? (map['repliedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'name': name,
      'email': email,
      'project': project,
      'isRead': false,
      'isReplied': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

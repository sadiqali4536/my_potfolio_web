import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_way/core/models/storage_file_ref.dart';

class PortfolioProfileModel {
  final String fullName;
  final String designation;
  final String professionalTitle;
  final String heroHeadline;
  final String heroSubtitle;
  final String aboutBiography;
  final String focusStatement;
  final String experienceYears;
  final String location;
  final String emailAddress;
  final String phoneNumber;
  final String resumeUrl;
  final StorageFileRef profileImage;
  final StorageFileRef resumeFile;
  final String fallbackProfileAsset;
  final bool isVisible;
  final DateTime? updatedAt;

  const PortfolioProfileModel({
    required this.fullName,
    required this.designation,
    required this.professionalTitle,
    required this.heroHeadline,
    required this.heroSubtitle,
    required this.aboutBiography,
    required this.focusStatement,
    required this.experienceYears,
    this.location = '',
    required this.emailAddress,
    required this.phoneNumber,
    required this.resumeUrl,
    this.profileImage = const StorageFileRef(),
    this.resumeFile = const StorageFileRef(),
    this.fallbackProfileAsset = 'assets/images/Sadiq_Ali_Business_Profile.png',
    this.isVisible = true,
    this.updatedAt,
  });

  String get effectiveResumeUrl =>
      resumeFile.downloadUrl.isNotEmpty ? resumeFile.downloadUrl : resumeUrl;

  String get effectiveProfileImageUrl => profileImage.downloadUrl;

  factory PortfolioProfileModel.fromMap(Map<String, dynamic> map) {
    DateTime? parsedUpdatedAt;
    final rawUpdated = map['updatedAt'];
    if (rawUpdated is Timestamp) {
      parsedUpdatedAt = rawUpdated.toDate();
    } else if (rawUpdated is String) {
      parsedUpdatedAt = DateTime.tryParse(rawUpdated);
    }

    return PortfolioProfileModel(
      fullName: (map['fullName'] ?? 'Sadiqali N.M').toString(),
      designation: (map['designation'] ?? 'Flutter Developer').toString(),
      professionalTitle: (map['professionalTitle'] ??
              'Flutter Developer | Mobile Application Developer')
          .toString(),
      heroHeadline: (map['heroHeadline'] ??
              'Building Powerful Mobile Experiences with Flutter.')
          .toString(),
      heroSubtitle: (map['heroSubtitle'] ??
              'Flutter Developer specializing in Android and iOS application development.')
          .toString(),
      aboutBiography: (map['aboutBiography'] ?? '').toString(),
      focusStatement: (map['focusStatement'] ?? '').toString(),
      experienceYears: (map['experienceYears'] ?? '1.6').toString(),
      location: (map['location'] ?? '').toString(),
      emailAddress: (map['emailAddress'] ?? '').toString(),
      phoneNumber: (map['phoneNumber'] ?? '').toString(),
      resumeUrl: (map['resumeUrl'] ?? '').toString(),
      profileImage: StorageFileRef.fromMap(map['profileImage']),
      resumeFile: StorageFileRef.fromMap(map['resumeFile']),
      fallbackProfileAsset: (map['fallbackProfileAsset'] ??
              'assets/images/Sadiq_Ali_Business_Profile.png')
          .toString(),
      isVisible: map['isVisible'] is bool ? map['isVisible'] as bool : true,
      updatedAt: parsedUpdatedAt,
    );
  }

  Map<String, dynamic> toMap({bool includeServerTimestamp = false}) {
    return {
      'fullName': fullName,
      'designation': designation,
      'professionalTitle': professionalTitle,
      'heroHeadline': heroHeadline,
      'heroSubtitle': heroSubtitle,
      'aboutBiography': aboutBiography,
      'focusStatement': focusStatement,
      'experienceYears': experienceYears,
      'location': location,
      'emailAddress': emailAddress,
      'phoneNumber': phoneNumber,
      'resumeUrl': resumeUrl,
      'profileImage': profileImage.toMap(),
      'resumeFile': resumeFile.toMap(),
      'fallbackProfileAsset': fallbackProfileAsset,
      'isVisible': isVisible,
      if (includeServerTimestamp) 'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  PortfolioProfileModel copyWith({
    String? fullName,
    String? designation,
    String? professionalTitle,
    String? heroHeadline,
    String? heroSubtitle,
    String? aboutBiography,
    String? focusStatement,
    String? experienceYears,
    String? location,
    String? emailAddress,
    String? phoneNumber,
    String? resumeUrl,
    StorageFileRef? profileImage,
    StorageFileRef? resumeFile,
    String? fallbackProfileAsset,
    bool? isVisible,
    DateTime? updatedAt,
  }) {
    return PortfolioProfileModel(
      fullName: fullName ?? this.fullName,
      designation: designation ?? this.designation,
      professionalTitle: professionalTitle ?? this.professionalTitle,
      heroHeadline: heroHeadline ?? this.heroHeadline,
      heroSubtitle: heroSubtitle ?? this.heroSubtitle,
      aboutBiography: aboutBiography ?? this.aboutBiography,
      focusStatement: focusStatement ?? this.focusStatement,
      experienceYears: experienceYears ?? this.experienceYears,
      location: location ?? this.location,
      emailAddress: emailAddress ?? this.emailAddress,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      resumeUrl: resumeUrl ?? this.resumeUrl,
      profileImage: profileImage ?? this.profileImage,
      resumeFile: resumeFile ?? this.resumeFile,
      fallbackProfileAsset: fallbackProfileAsset ?? this.fallbackProfileAsset,
      isVisible: isVisible ?? this.isVisible,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

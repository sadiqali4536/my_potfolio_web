import 'package:cloud_firestore/cloud_firestore.dart';

class FooterLinkItem {
  final String label;
  final String url;

  const FooterLinkItem({required this.label, required this.url});

  factory FooterLinkItem.fromMap(Map<String, dynamic> map) {
    return FooterLinkItem(
      label: (map['label'] ?? '').toString(),
      url: (map['url'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {'label': label, 'url': url};
}

class SiteSettingsModel {
  final String footerTagline;
  final String footerDescription;
  final String copyrightText;
  final String copyrightYear;
  final List<FooterLinkItem> additionalLinks;
  final bool showSocialLinks;
  final bool isVisible;
  final DateTime? updatedAt;

  const SiteSettingsModel({
    required this.footerTagline,
    this.footerDescription = '',
    required this.copyrightText,
    this.copyrightYear = '2026',
    this.additionalLinks = const [],
    this.showSocialLinks = true,
    this.isVisible = true,
    this.updatedAt,
  });

  factory SiteSettingsModel.fromMap(Map<String, dynamic> map) {
    final rawLinks = map['additionalLinks'];
    final links = rawLinks is List
        ? rawLinks
            .whereType<Map>()
            .map((m) => FooterLinkItem.fromMap(Map<String, dynamic>.from(m)))
            .where((l) => l.label.isNotEmpty && l.url.isNotEmpty)
            .toList()
        : <FooterLinkItem>[];

    return SiteSettingsModel(
      footerTagline: (map['footerTagline'] ??
              'Flutter Developer | Building Cross-Platform Mobile Applications')
          .toString(),
      footerDescription: (map['footerDescription'] ?? '').toString(),
      copyrightText: (map['copyrightText'] ??
              '© 2026 Sadiqali N.M All Rights Reserved.')
          .toString(),
      copyrightYear: (map['copyrightYear'] ?? '2026').toString(),
      additionalLinks: links,
      showSocialLinks:
          map['showSocialLinks'] is bool ? map['showSocialLinks'] as bool : true,
      isVisible: map['isVisible'] is bool ? map['isVisible'] as bool : true,
      updatedAt: (map['updatedAt'] is Timestamp)
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap({bool includeServerTimestamp = false}) {
    return {
      'footerTagline': footerTagline,
      'footerDescription': footerDescription,
      'copyrightText': copyrightText,
      'copyrightYear': copyrightYear,
      'additionalLinks': additionalLinks.map((e) => e.toMap()).toList(),
      'showSocialLinks': showSocialLinks,
      'isVisible': isVisible,
      if (includeServerTimestamp) 'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  SiteSettingsModel copyWith({
    String? footerTagline,
    String? footerDescription,
    String? copyrightText,
    String? copyrightYear,
    List<FooterLinkItem>? additionalLinks,
    bool? showSocialLinks,
    bool? isVisible,
  }) {
    return SiteSettingsModel(
      footerTagline: footerTagline ?? this.footerTagline,
      footerDescription: footerDescription ?? this.footerDescription,
      copyrightText: copyrightText ?? this.copyrightText,
      copyrightYear: copyrightYear ?? this.copyrightYear,
      additionalLinks: additionalLinks ?? this.additionalLinks,
      showSocialLinks: showSocialLinks ?? this.showSocialLinks,
      isVisible: isVisible ?? this.isVisible,
      updatedAt: updatedAt,
    );
  }
}

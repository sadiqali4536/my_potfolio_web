import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/models/skill_model.dart';

/// ---------- MAIN RESPONSIVE WIDGET ----------
class SkillSection extends StatelessWidget {
  final List<SkillModel> skills;

  const SkillSection({
    super.key,
    this.skills = DefaultPortfolioData.skills,
  });

  @override
  Widget build(BuildContext context) {
    if (skills.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    // ---- Responsive Adjustments ----
    double fontSize;
    double subFont;
    double horizontal;
    double vertical;
    double spacing;
    double runSpacing;

    if (width < 600) {
      fontSize = 36;
      subFont = 14;
      horizontal = 14;
      vertical = 8;
      spacing = 12;
      runSpacing = 12;
    } else if (width < 1024) {
      fontSize = 36;
      subFont = 16;
      horizontal = 18;
      vertical = 12;
      spacing = 16;
      runSpacing = 16;
    } else {
      fontSize = 40;
      subFont = 20;
      horizontal = 24;
      vertical = 12;
      spacing = 24;
      runSpacing = 20;
    }

    final containerHeight = min(height * 0.55, 550.0);

    return Container(
      constraints: const BoxConstraints(minHeight: 350),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF00A8E8), Color(0xFF0085C7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: containerHeight * 0.15),
            _titleSection(fontSize: fontSize, subFont: subFont),
            SizedBox(height: containerHeight * 0.05),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: spacing,
              runSpacing: runSpacing,
              children: skills.map((s) {
                return _SkillBadge(
                  title: s.name,
                  iconUrl: s.iconFile.downloadUrl,
                  imagePath: s.assetPath,
                  iconKey: s.iconKey,
                  horizontal: horizontal,
                  vertical: vertical,
                );
              }).toList(),
            ),
            SizedBox(height: containerHeight * 0.1),
          ],
        ),
      ),
    );
  }
}

/// ---------- TITLE SECTION ----------
Widget _titleSection({required double fontSize, required double subFont}) {
  return Column(
    children: [
      RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "Technical ",
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            TextSpan(
              text: "Skills",
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFFFE048),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Text(
        "Tools and technologies I work with",
        style: GoogleFonts.poppins(
          fontSize: subFont,
          color: Colors.white,
        ),
      ),
    ],
  );
}

/// ---------- BADGE WIDGET ----------
class _SkillBadge extends StatelessWidget {
  final String title;
  final String iconUrl;
  final String imagePath;
  final String iconKey;
  final double horizontal;
  final double vertical;

  const _SkillBadge({
    required this.title,
    this.iconUrl = '',
    this.imagePath = '',
    this.iconKey = '',
    required this.horizontal,
    required this.vertical,
  });

  @override
  Widget build(BuildContext context) {
    Widget leading;
    final fallbackIcon = _getSkillIcon(iconKey.isNotEmpty ? iconKey : title);

    if (iconUrl.isNotEmpty) {
      leading = Image.network(
        iconUrl,
        width: 22,
        height: 22,
        errorBuilder: (context, error, stackTrace) =>
            Icon(fallbackIcon.key, color: fallbackIcon.value, size: 22),
      );
    } else if (imagePath.isNotEmpty) {
      leading = Image.asset(
        imagePath,
        width: 22,
        height: 22,
        errorBuilder: (context, error, stackTrace) =>
            Icon(fallbackIcon.key, color: fallbackIcon.value, size: 22),
      );
    } else {
      leading = Icon(fallbackIcon.key, color: fallbackIcon.value, size: 22);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// ---------- ICON LOGIC ----------
  MapEntry<IconData, Color> _getSkillIcon(String title) {
    switch (title.toLowerCase()) {
      case 'flutter':
        return const MapEntry(Icons.flutter_dash, Color(0xFF02569B));
      case 'dart':
        return const MapEntry(Icons.code, Color(0xFF0175C2));
      case 'getx':
        return const MapEntry(Icons.bolt, Color(0xFF7C4DFF));
      case 'bloc':
        return const MapEntry(Icons.view_module, Color(0xFF00D0FF));
      case 'rest api integration':
      case 'api':
        return const MapEntry(Icons.api, Color(0xFFFF6F00));
      case 'firebase':
        return const MapEntry(Icons.local_fire_department, Color(0xFFFFCA28));
      case 'razorpay':
      case 'razorpay integration':
        return const MapEntry(Icons.payment, Color(0xFF072654));
      case 'zoom sdk':
        return const MapEntry(Icons.videocam, Color(0xFF2D8CFF));
      case 'vimeo integration':
        return const MapEntry(Icons.play_circle_filled, Color(0xFF1AB7EA));
      case 'git':
        return const MapEntry(Icons.merge_type, Color(0xFFF05032));
      case 'github':
        return const MapEntry(Icons.code_outlined, Color(0xFF181717));
      case 'android':
        return const MapEntry(Icons.android, Color(0xFF3DDC84));
      case 'ios':
        return const MapEntry(Icons.phone_iphone, Color(0xFF1A1A1A));
      case 'push notifications':
        return const MapEntry(Icons.notifications_active, Color(0xFFFF9800));
      case 'play store deployment':
        return const MapEntry(Icons.shop, Color(0xFF01875F));
      case 'app store deployment':
        return const MapEntry(Icons.apple, Color(0xFF0D96F6));
      case 'authentication':
        return const MapEntry(Icons.verified_user, Color(0xFF4CAF50));
      case 'state management':
        return const MapEntry(Icons.settings_suggest, Color(0xFF6200EA));
      default:
        return const MapEntry(Icons.star, Colors.blueAccent);
    }
  }
}

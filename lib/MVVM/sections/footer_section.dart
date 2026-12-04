import 'package:code_way/MVVM/model/mydata.dart';
import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/models/site_settings_model.dart';
import 'package:code_way/core/models/social_link_model.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ---------- RESPONSIVE FOOTER ----------
class FooterSection extends StatelessWidget {
  final String ownerName;
  final SiteSettingsModel settings;
  final List<SocialLinkModel> socialLinks;

  const FooterSection({
    super.key,
    this.ownerName = 'Sadiqali N.M',
    this.settings = DefaultPortfolioData.settings,
    this.socialLinks = DefaultPortfolioData.socialLinks,
  });

  Future<void> _launchURL(String url) async {
    await Mydata.launchUrlLink(url);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Define responsive values
    double brandFontSize;
    double taglineFontSize;
    double innerIconSize;
    double innerIconBorderRadius;
    double spacingBetweenIcons;
    double dividerWidth;
    double verticalPadding;

    if (screenWidth < 600) {
      // Mobile
      brandFontSize = 20;
      taglineFontSize = 14;
      innerIconSize = 28;
      innerIconBorderRadius = 14;
      spacingBetweenIcons = 10;
      dividerWidth = screenWidth * 0.9;
      verticalPadding = 40;
    } else if (screenWidth < 1024) {
      // Tablet
      brandFontSize = 22;
      taglineFontSize = 15;
      innerIconSize = 32;
      innerIconBorderRadius = 16;
      spacingBetweenIcons = 12;
      dividerWidth = screenWidth * 0.85;
      verticalPadding = 45;
    } else if (screenWidth < 1440) {
      // Desktop
      brandFontSize = 24;
      taglineFontSize = 16;
      innerIconSize = 36;
      innerIconBorderRadius = 18;
      spacingBetweenIcons = 14;
      dividerWidth = 1000;
      verticalPadding = 50;
    } else {
      // Large Desktop
      brandFontSize = 26;
      taglineFontSize = 18;
      innerIconSize = 40;
      innerIconBorderRadius = 20;
      spacingBetweenIcons = 16;
      dividerWidth = 1280;
      verticalPadding = 60;
    }

    return FooterBase(
      ownerName: ownerName,
      settings: settings,
      socialLinks: socialLinks,
      brandFontSize: brandFontSize,
      taglineFontSize: taglineFontSize,
      innerIconSize: innerIconSize,
      innerIconBorderRadius: innerIconBorderRadius,
      spacingBetweenIcons: spacingBetweenIcons,
      dividerWidth: dividerWidth,
      verticalPadding: verticalPadding,
      onLaunch: _launchURL,
    );
  }
}

/// ---------- BASE FOOTER WIDGET ----------
class FooterBase extends StatelessWidget {
  final String ownerName;
  final SiteSettingsModel settings;
  final List<SocialLinkModel> socialLinks;
  final double brandFontSize;
  final double taglineFontSize;
  final double innerIconSize;
  final double innerIconBorderRadius;
  final double spacingBetweenIcons;
  final double dividerWidth;
  final double verticalPadding;
  final Function(String) onLaunch;

  const FooterBase({
    super.key,
    required this.ownerName,
    required this.settings,
    required this.socialLinks,
    required this.brandFontSize,
    required this.taglineFontSize,
    required this.innerIconSize,
    required this.innerIconBorderRadius,
    required this.spacingBetweenIcons,
    required this.dividerWidth,
    required this.verticalPadding,
    required this.onLaunch,
  });

  List<SocialLinkModel> get _footerSocials {
    // Preserve footer's clean icon set (exclude whatsapp unless added as footer social,
    // or show non-whatsapp socials first, falling back to all if custom links exist).
    final nonWhatsapp = socialLinks
        .where((s) => s.platform.toLowerCase() != 'whatsapp' && s.url.isNotEmpty)
        .toList();
    return nonWhatsapp.isNotEmpty ? nonWhatsapp : socialLinks;
  }

  IconData _fallbackIconFor(String platform) {
    switch (platform.toLowerCase()) {
      case 'github':
        return Icons.code;
      case 'linkedin':
        return Icons.work_outline;
      case 'instagram':
        return Icons.camera_alt_outlined;
      case 'email':
        return Icons.email_outlined;
      case 'whatsapp':
        return Icons.chat_outlined;
      default:
        return Icons.link;
    }
  }

  @override
  Widget build(BuildContext context) {
    final socialsToShow = _footerSocials;

    return Container(
      width: double.infinity,
      color: const Color(0xFF111111),
      padding: EdgeInsets.symmetric(vertical: verticalPadding, horizontal: 20),
      child: Column(
        children: [
          // Brand Title
          Text(
            ownerName,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: brandFontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          // Tagline
          Text(
            settings.footerTagline,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: taglineFontSize,
                color: const Color.fromRGBO(182, 182, 182, 1)),
          ),
          if (settings.footerDescription.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              settings.footerDescription,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: taglineFontSize - 2,
                  color: const Color.fromRGBO(150, 150, 150, 1)),
            ),
          ],
          if (settings.showSocialLinks && socialsToShow.isNotEmpty) ...[
            SizedBox(height: verticalPadding / 2),
            // Social Icons
            Wrap(
              alignment: WrapAlignment.center,
              spacing: spacingBetweenIcons,
              children: socialsToShow.map((link) {
                final isInstagram =
                    link.platform.toLowerCase() == 'instagram';
                final imgSize =
                    isInstagram ? innerIconSize - 14 : innerIconSize - 8;
                return SocialHoverIcon(
                  iconUrl: link.iconFile.downloadUrl,
                  iconPath: link.assetPath,
                  fallbackIcon: _fallbackIconFor(link.platform),
                  tooltip: link.label,
                  onTap: () => onLaunch(link.url),
                  innerWidth: innerIconSize,
                  innerHeight: innerIconSize,
                  innerBorderRadius: innerIconBorderRadius,
                  imageWidth: imgSize > 10 ? imgSize : 14,
                  imageHeight: imgSize > 10 ? imgSize : 14,
                );
              }).toList(),
            ),
          ],
          if (settings.additionalLinks.isNotEmpty) ...[
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              children: settings.additionalLinks
                  .map(
                    (item) => TextButton(
                      onPressed: () => onLaunch(item.url),
                      child: Text(
                        item.label,
                        style: GoogleFonts.poppins(
                          fontSize: taglineFontSize - 1,
                          color: const Color.fromRGBO(182, 182, 182, 1),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          SizedBox(height: verticalPadding / 2),
          // Divider
          Container(
            width: dividerWidth,
            height: 1,
            color: const Color.fromRGBO(55, 65, 81, 1),
          ),
          SizedBox(height: verticalPadding / 3),
          // Footer Text
          Text(
            settings.copyrightText,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: taglineFontSize,
                color: const Color.fromRGBO(182, 182, 182, 1)),
          ),
        ],
      ),
    );
  }
}

/// ---------- SOCIAL ICON ----------
class SocialHoverIcon extends StatefulWidget {
  final String iconUrl;
  final String iconPath;
  final IconData fallbackIcon;
  final String tooltip;
  final VoidCallback onTap;
  final double innerWidth;
  final double innerHeight;
  final double innerBorderRadius;
  final double imageWidth;
  final double imageHeight;

  const SocialHoverIcon({
    super.key,
    this.iconUrl = '',
    required this.iconPath,
    this.fallbackIcon = Icons.link,
    this.tooltip = '',
    required this.onTap,
    this.innerWidth = 32,
    this.innerHeight = 32,
    this.innerBorderRadius = 16,
    required this.imageWidth,
    required this.imageHeight,
  });

  @override
  State<SocialHoverIcon> createState() => _SocialHoverIconState();
}

class _SocialHoverIconState extends State<SocialHoverIcon> {
  bool _isHover = false;

  @override
  Widget build(BuildContext context) {
    final child = MouseRegion(
      onEnter: (_) => setState(() => _isHover = true),
      onExit: (_) => setState(() => _isHover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: widget.innerWidth + 16,
        height: widget.innerHeight + 16,
        decoration: BoxDecoration(
          color: _isHover
              ? const Color.fromARGB(255, 5, 72, 143)
              : const Color.fromRGBO(0, 123, 255, 0.10),
          borderRadius: BorderRadius.circular(8),
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(8),
          child: Center(
            child: AnimatedScale(
              scale: _isHover ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              child: Container(
                width: widget.innerWidth,
                height: widget.innerHeight,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(widget.innerBorderRadius),
                ),
                child: Center(
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(widget.innerBorderRadius),
                    child: widget.iconUrl.isNotEmpty
                        ? Image.network(
                            widget.iconUrl,
                            width: widget.imageWidth,
                            height: widget.imageHeight,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                _buildAssetOrFallbackIcon(),
                          )
                        : _buildAssetOrFallbackIcon(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip.isNotEmpty) {
      return Tooltip(message: widget.tooltip, child: child);
    }
    return child;
  }

  Widget _buildAssetOrFallbackIcon() {
    if (widget.iconPath.isNotEmpty) {
      return Image.asset(
        widget.iconPath,
        width: widget.imageWidth,
        height: widget.imageHeight,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(
          widget.fallbackIcon,
          size: widget.imageWidth,
          color: const Color(0xFF111111),
        ),
      );
    }
    return Icon(
      widget.fallbackIcon,
      size: widget.imageWidth,
      color: const Color(0xFF111111),
    );
  }
}

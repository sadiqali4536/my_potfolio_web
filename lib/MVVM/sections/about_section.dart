import 'package:code_way/MVVM/model/mydata.dart';
import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/models/portfolio_profile_model.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutSection extends StatefulWidget {
  final PortfolioProfileModel profile;

  const AboutSection({super.key, this.profile = DefaultPortfolioData.profile});

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
  Future<void> _launchUrl(String urlString) async {
    await Mydata.launchUrlLink(urlString);
  }

  Future<void> _makePhoneCall(BuildContext context) async {
    if (widget.profile.phoneNumber.isNotEmpty) {
      await _launchUrl('tel:${widget.profile.phoneNumber}');
    }
  }

  Future<void> _sendEmail() async {
    if (widget.profile.emailAddress.isNotEmpty) {
      await _launchUrl('mailto:${widget.profile.emailAddress}');
    }
  }

  Future<void> downloadPDF(String url) async {
    await _launchUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 600) {
      return _Mobile_About(
        profile: widget.profile,
        sendEmail: _sendEmail,
        makePhoneCall: () => _makePhoneCall(context),
        downloadCV: downloadPDF,
      );
    } else if (screenWidth < 1024) {
      return _Tablet_About(
        profile: widget.profile,
        sendEmail: _sendEmail,
        makePhoneCall: () => _makePhoneCall(context),
        downloadCV: downloadPDF,
      );
    } else if (screenWidth < 1440) {
      return _Desktop_About(
        profile: widget.profile,
        sendEmail: _sendEmail,
        makePhoneCall: () => _makePhoneCall(context),
        downloadCV: downloadPDF,
      );
    } else if (screenWidth >= 1440) {
      return _LargeDesktop_About(
        profile: widget.profile,
        sendEmail: _sendEmail,
        makePhoneCall: () => _makePhoneCall(context),
        downloadCV: downloadPDF,
      );
    } else {
      return _Mobile_About(
        profile: widget.profile,
        sendEmail: _sendEmail,
        makePhoneCall: () => _makePhoneCall(context),
        downloadCV: downloadPDF,
      );
    }
  }
}

ImageProvider _profileImageProvider(PortfolioProfileModel profile) {
  final url = profile.effectiveProfileImageUrl;
  if (url.isNotEmpty) {
    return NetworkImage(url);
  }
  return AssetImage(profile.fallbackProfileAsset);
}

class _Mobile_About extends StatelessWidget {
  final PortfolioProfileModel profile;
  final Future<void> Function()? sendEmail;
  final Future<void> Function()? makePhoneCall;
  final Future<void> Function(String)? downloadCV;

  const _Mobile_About({
    required this.profile,
    required this.sendEmail,
    required this.makePhoneCall,
    required this.downloadCV,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      color: Colors.white,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.08,
              vertical: screenHeight * 0.05,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile Image
                Container(
                  width: screenWidth * 0.4,
                  height: screenWidth * 0.4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [Color(0xFF00B4D8), Color(0xFF007BFF)],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        image: DecorationImage(
                          image: _profileImageProvider(profile),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.04),

                // About Me Text
                Text(
                  "About Me",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: const Color.fromRGBO(21, 27, 37, 1),
                    fontSize: 27,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  profile.aboutBiography,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w400,
                    fontSize: 15.6,
                    color: Color.fromRGBO(93, 105, 122, 1),
                  ),
                ),

                SizedBox(height: screenHeight * 0.04),

                // Personal Focus Quote
                Row(
                  children: [
                    Container(
                      height: 75,
                      width: 5,
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(0, 200, 150, 100),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.04),
                    Expanded(
                      child: Text(
                        profile.focusStatement,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 18,
                          height: 1.3,
                          color: Color.fromRGBO(0, 123, 255, 1),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: screenHeight * 0.28),
              ],
            ),
          ),

          // Top circular icon overlay - positioned relative to profile image
          Positioned(
            top: screenHeight * 5,
            left:
                (screenWidth * 0.9) -
                (screenWidth * 0.9) -
                50, // Center minus half image width minus offset
            child: Container(
              width: 49,
              height: 49,
              decoration: const BoxDecoration(
                color: Color(0xFF007BFF),
                shape: BoxShape.circle,
              ),
              child: Image.asset("assets/images/code_icon.png", scale: 1.3),
            ),
          ),

          // Experience Card - positioned relative to profile image
          Positioned(
            top:
                screenHeight * 0.04 +
                (screenWidth * 0.4) -
                30, // Top padding + image height - offset
            right: screenWidth * 0.08, // Align with right padding
            child: Container(
              width: 120,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF007BFF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    profile.experienceYears,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "Years Experience",
                    style: TextStyle(fontSize: 9, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),

          // Email Section
          Positioned(
            bottom: screenHeight * 0.22,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.08),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => sendEmail?.call(),
                    child: Container(
                      width: 50,
                      height: 55,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(33, 0, 123, 255),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Image.asset(
                        "assets/decoration_items/email.png",
                        scale: 20,
                        color: const Color.fromRGBO(0, 123, 255, 1),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Email",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color.fromRGBO(22, 22, 22, 1),
                          ),
                        ),
                        Text(
                          profile.emailAddress,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color.fromRGBO(78, 77, 77, 1),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Phone Section
          Positioned(
            bottom: screenHeight * 0.13,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.08),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => makePhoneCall?.call(),
                    child: Container(
                      width: 50,
                      height: 55,
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(1, 205, 154, 0.144),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Image.asset(
                        "assets/decoration_items/call.png",
                        scale: 20,
                        color: const Color.fromRGBO(1, 205, 154, 1),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Phone",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color.fromRGBO(22, 22, 22, 1),
                          ),
                        ),
                        Text(
                          "+91 ${profile.phoneNumber}",
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color.fromRGBO(78, 77, 77, 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Download CV Button - centered horizontally
          Positioned(
            bottom: screenHeight * 0.04,
            left: 0,
            right: 0,
            child: Center(
              child: ElevatedButton(
                onPressed: () => downloadCV?.call(profile.effectiveResumeUrl),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007BFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  'Download CV',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tablet_About extends StatelessWidget {
  final PortfolioProfileModel profile;
  final Future<void> Function()? sendEmail;
  final Future<void> Function()? makePhoneCall;
  final Future<void> Function(String)? downloadCV;

  const _Tablet_About({
    required this.profile,
    this.sendEmail,
    this.makePhoneCall,
    this.downloadCV,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // 🔹 Responsive scaling for tablets
    final scale = (screenWidth.clamp(600, 1024) - 600) / 424;
    final imageWidth = screenWidth * 0.32;
    final horizontalPadding = screenWidth * 0.08;
    final verticalPadding = screenHeight * 0.06;

    return Container(
      width: double.infinity,
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 🔹 Image + Icon + Experience box grouped together
            Container(
              width: imageWidth,
              height: 380 + (scale * 30),
              alignment: Alignment.center,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF007BFF),
                        width: 4,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final imgWidth = constraints.maxWidth;
                          final imgHeight = constraints.maxHeight;

                          return Image(
                            image: _profileImageProvider(profile),
                            width: imgWidth,
                            height: imgHeight,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                profile.fallbackProfileAsset,
                                width: imgWidth,
                                height: imgHeight,
                                fit: BoxFit.cover,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  // 🔹 Top-left Code Icon
                  Positioned(
                    top: -(55 + (scale * 6)) / 2,
                    left: -(55 + (scale * 6)) / 2,
                    child: Container(
                      width: 55 + (scale * 6),
                      height: 55 + (scale * 6),
                      decoration: const BoxDecoration(
                        color: Color(0xFF007BFF),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Image.asset(
                          "assets/images/code_icon.png",
                          width: 28,
                          height: 28,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  // 🔹 Bottom-right "Years Experience" Box
                  Positioned(
                    bottom: -15,
                    right: -35, // ✅ Moved a bit left from -15 → 10
                    child: Container(
                      width: 120 + (scale * 10),
                      height: 60 + (scale * 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF007BFF),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            profile.experienceYears,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "Years Experience",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: screenWidth * 0.07),

            // 🔹 About Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    "About Me",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      color: const Color.fromRGBO(21, 27, 37, 1),
                      fontSize: 20 + (scale * 5),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    profile.aboutBiography,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w400,
                      fontSize: 14 + (scale * 2),
                      color: const Color.fromRGBO(93, 105, 122, 1),
                      height: 1.6,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // 🔹 Personal Focus Quote
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 60,
                        width: 4,
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(0, 200, 150, 100),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Expanded(
                        child: Text(
                          profile.focusStatement,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: Color.fromRGBO(0, 123, 255, 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // 🔹 Contact Info — Email
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => sendEmail?.call(),
                        child: Container(
                          width: 48,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(33, 0, 123, 255),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Image.asset(
                            "assets/decoration_items/email.png",
                            scale: 20,
                            color: const Color.fromRGBO(0, 123, 255, 1),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Email",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color.fromRGBO(22, 22, 22, 1),
                            ),
                          ),
                          Text(
                            profile.emailAddress,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color.fromRGBO(78, 77, 77, 1),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.025),

                  // 🔹 Contact Info — Phone
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => makePhoneCall?.call(),
                        child: Container(
                          width: 48,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color.fromRGBO(1, 205, 154, 0.144),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Image.asset(
                            "assets/decoration_items/call.png",
                            scale: 20,
                            color: const Color.fromRGBO(1, 205, 154, 1),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Phone",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color.fromRGBO(22, 22, 22, 1),
                            ),
                          ),
                          Text(
                            "+91 ${profile.phoneNumber}",
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color.fromRGBO(78, 77, 77, 1),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.1),
                  ElevatedButton(
                    onPressed: () =>
                        downloadCV?.call(profile.effectiveResumeUrl),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF007BFF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 5,
                    ),
                    child: Text(
                      'Download CV',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Desktop_About extends StatelessWidget {
  final PortfolioProfileModel profile;
  final Future<void> Function()? sendEmail;
  final Future<void> Function()? makePhoneCall;
  final Future<void> Function(String)? downloadCV;

  const _Desktop_About({
    required this.profile,
    this.sendEmail,
    this.makePhoneCall,
    this.downloadCV,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Scale factor for responsive sizes
    final scale = (screenWidth / 1440).clamp(0.8, 1.0);

    final imageWidth = screenWidth * 0.25;
    final imageHeight = 360 * scale;

    return Container(
      width: double.infinity,
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.1,
          vertical: screenHeight * 0.08,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Column for Image + Button + Experience
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Profile Image
                    Container(
                      width: imageWidth,
                      height: imageHeight,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [Color(0xFF00B4D8), Color(0xFF007BFF)],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            image: DecorationImage(
                              image: _profileImageProvider(profile),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Top-left Code Icon
                    Positioned(
                      top: -(70 * scale) / 2,
                      left: -(70 * scale) / 2,
                      child: Container(
                        width: 70 * scale,
                        height: 70 * scale,
                        decoration: const BoxDecoration(
                          color: Color(0xFF007BFF),
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset("assets/images/code_icon.png"),
                      ),
                    ),

                    // Bottom-right Years Experience Box
                    Positioned(
                      bottom: -40,
                      left: 190,
                      child: Container(
                        width: 145 * scale,
                        height: 80 * scale,
                        decoration: BoxDecoration(
                          color: const Color(0xFF007BFF),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              profile.experienceYears,
                              style: TextStyle(
                                fontSize: 24 * scale,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Years Experience",
                              style: TextStyle(
                                fontSize: 14 * scale,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 50,
                ), // Fixed spacing between image and button
                // Download CV Button
                ElevatedButton(
                  onPressed: () => downloadCV?.call(profile.effectiveResumeUrl),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007BFF),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: 28 * scale,
                      vertical: 22 * scale,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 5,
                  ),
                  child: Text(
                    'Download CV',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16 * scale,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(width: screenWidth * 0.08),

            // About Text Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "About Me",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 36 * scale,
                      color: const Color.fromRGBO(21, 27, 37, 1),
                    ),
                    softWrap: true,
                  ),
                  SizedBox(height: 16 * scale),
                  Text(
                    profile.aboutBiography,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w400,
                      fontSize: 18 * scale,
                      color: const Color.fromRGBO(93, 105, 122, 1),
                      height: 1.6,
                    ),
                    softWrap: true,
                  ),
                  SizedBox(height: 24 * scale),
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 70,
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(0, 200, 150, 100),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      SizedBox(width: 12 * scale),
                      Expanded(
                        child: Text(
                          profile.focusStatement,
                          style: const TextStyle(
                            fontSize: 20,
                            height: 1.6,
                            color: Color.fromRGBO(0, 123, 255, 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24 * scale),
                  // Contact Info - Email & Phone
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => sendEmail?.call(),
                        child: Container(
                          width: 50 * scale,
                          height: 56 * scale,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(33, 0, 123, 255),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Image.asset(
                            "assets/decoration_items/email.png",
                            scale: 20,
                            color: const Color.fromRGBO(0, 123, 255, 1),
                          ),
                        ),
                      ),
                      SizedBox(width: 12 * scale),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Email",
                            style: TextStyle(
                              fontSize: 16 * scale,
                              fontWeight: FontWeight.w800,
                              color: const Color.fromRGBO(22, 22, 22, 1),
                            ),
                          ),
                          Text(
                            profile.emailAddress,
                            style: TextStyle(
                              fontSize: 16 * scale,
                              color: const Color.fromRGBO(78, 77, 77, 1),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16 * scale),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => makePhoneCall?.call(),
                        child: Container(
                          width: 50 * scale,
                          height: 56 * scale,
                          decoration: BoxDecoration(
                            color: const Color.fromRGBO(1, 205, 154, 0.144),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Image.asset(
                            "assets/decoration_items/call.png",
                            scale: 20,
                            color: const Color.fromRGBO(1, 205, 154, 1),
                          ),
                        ),
                      ),
                      SizedBox(width: 12 * scale),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Phone",
                            style: TextStyle(
                              fontSize: 16 * scale,
                              fontWeight: FontWeight.w800,
                              color: const Color.fromRGBO(22, 22, 22, 1),
                            ),
                          ),
                          Text(
                            "+91 ${profile.phoneNumber}",
                            style: TextStyle(
                              fontSize: 16 * scale,
                              color: const Color.fromRGBO(78, 77, 77, 1),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//large desktop about section
class _LargeDesktop_About extends StatelessWidget {
  final PortfolioProfileModel profile;
  final Future<void> Function()? sendEmail;
  final Future<void> Function()? makePhoneCall;
  final Future<void> Function(String)? downloadCV;

  const _LargeDesktop_About({
    required this.profile,
    this.sendEmail,
    this.makePhoneCall,
    this.downloadCV,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      color: Colors.white,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.1,
              vertical: screenHeight * 0.08,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: screenWidth * 0.25,
                      height: 360,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [Color(0xFF00B4D8), Color(0xFF007BFF)],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            image: DecorationImage(
                              image: _profileImageProvider(profile),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -24,
                      left: -24,
                      child: Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          color: const Color(0xFF007BFF),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Image.asset("assets/images/code_icon.png"),
                      ),
                    ),
                    Positioned(
                      bottom: -20,
                      right: -24,
                      child: Container(
                        width: 145,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              profile.experienceYears,
                              style: const TextStyle(
                                fontSize: 24,
                                color: Color.fromRGBO(255, 255, 255, 1),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              "Years Experience",
                              style: TextStyle(
                                fontSize: 14,
                                color: Color.fromRGBO(255, 255, 255, 100),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(width: screenWidth * 0.12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: screenHeight * 0.04),
                      Text(
                        "About Me",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: const Color.fromRGBO(21, 27, 37, 1),
                          fontSize: 36,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        profile.aboutBiography,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w400,
                          fontSize: 18,
                          color: const Color.fromRGBO(93, 105, 122, 1),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.04),
                      Row(
                        children: [
                          Container(
                            height: 60,
                            width: 5,
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(0, 200, 150, 100),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.01),
                          Expanded(
                            child: Text(
                              profile.focusStatement,
                              style: const TextStyle(
                                fontSize: 20,
                                height: 1.6,
                                color: Color.fromRGBO(0, 123, 255, 1),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.03),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => sendEmail?.call(),
                            child: Container(
                              width: 50,
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(33, 0, 123, 255),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Image.asset(
                                "assets/decoration_items/email.png",
                                scale: 20,
                                color: const Color.fromRGBO(0, 123, 255, 1),
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.01),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Email",
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.6,
                                  fontWeight: FontWeight.w800,
                                  color: Color.fromRGBO(22, 22, 22, 1),
                                ),
                              ),
                              Text(
                                profile.emailAddress,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.6,
                                  color: Color.fromRGBO(78, 77, 77, 1),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => makePhoneCall?.call(),
                            child: Container(
                              width: 50,
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color.fromRGBO(1, 205, 154, 0.144),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Image.asset(
                                "assets/decoration_items/call.png",
                                scale: 20,
                                color: const Color.fromRGBO(1, 205, 154, 1),
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.01),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Phone",
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.6,
                                  fontWeight: FontWeight.w800,
                                  color: Color.fromRGBO(22, 22, 22, 1),
                                ),
                              ),
                              Text(
                                "+91 ${profile.phoneNumber}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.6,
                                  color: Color.fromRGBO(78, 77, 77, 1),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: screenHeight * 0.05,
            left: screenWidth * 0.16,
            child: ElevatedButton(
              onPressed: () {
                downloadCV?.call(profile.effectiveResumeUrl);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 0, 102, 255),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 20,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 5,
              ),
              child: Text(
                'Download CV',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

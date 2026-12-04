import 'package:code_way/MVVM/model/mydata.dart';
import 'package:code_way/core/repositories/inquiries_repository.dart';
import 'package:code_way/core/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum LayoutType { mobile, tablet, desktop, largeDesktop }

class ContactSection extends StatefulWidget {
  final String emailAddress;
  final String whatsappUrl;

  const ContactSection({
    super.key,
    this.emailAddress = '',
    this.whatsappUrl = '',
  });

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _projectController = TextEditingController();
  final InquiriesRepository _inquiriesRepo = InquiriesRepository();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _projectController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final project = _projectController.text.trim();

    if (name.isEmpty || email.isEmpty || project.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please fill in all fields.")),
      );
      return;
    }

    if (!AppValidators.isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please enter a valid email address.")),
      );
      return;
    }

    if (name.length > 120 || project.length > 4000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠️ Message exceeds allowed length."),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _inquiriesRepo.submitInquiry(
        name: name,
        email: email,
        project: project,
      );

      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      _projectController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Message sent successfully!")),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("❌ Could not send message right now. Please try email or WhatsApp."),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _launchURL(String url) async {
    await Mydata.launchUrlLink(url);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    LayoutType layout;
    if (width < 600) {
      layout = LayoutType.mobile;
    } else if (width < 1024) {
      layout = LayoutType.tablet;
    } else if (width < 1440) {
      layout = LayoutType.desktop;
    } else {
      layout = LayoutType.largeDesktop;
    }

    return _buildLayout(context, layout: layout);
  }

  Widget _buildLayout(BuildContext context, {required LayoutType layout}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = layout == LayoutType.largeDesktop
        ? 120.0
        : layout == LayoutType.desktop
            ? 80.0
            : layout == LayoutType.tablet
                ? 40.0
                : 24.0;
    const verticalPadding = 40.0;
    final useRowLayout =
        layout == LayoutType.desktop || layout == LayoutType.largeDesktop;

    final effectiveEmail = widget.emailAddress.isNotEmpty
        ? widget.emailAddress
        : Mydata.emailAddress;
    final effectiveWhatsapp = widget.whatsappUrl.isNotEmpty
        ? widget.whatsappUrl
        : Mydata.whatsappLink;

    return Container(
      width: double.infinity,
      color: Colors.white,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding, vertical: verticalPadding),
        child: useRowLayout
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    flex: 1,
                    child: _LeftSection(
                      launchURL: _launchURL,
                      emailAddress: effectiveEmail,
                      whatsappUrl: effectiveWhatsapp,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Flexible(
                    flex: 1,
                    child: _FormSection(
                      nameController: _nameController,
                      emailController: _emailController,
                      projectController: _projectController,
                      isLoading: _isLoading,
                      onSubmit: _sendMessage,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _LeftSection(
                    launchURL: _launchURL,
                    emailAddress: effectiveEmail,
                    whatsappUrl: effectiveWhatsapp,
                  ),
                  const SizedBox(height: 24),
                  _FormSection(
                    nameController: _nameController,
                    emailController: _emailController,
                    projectController: _projectController,
                    isLoading: _isLoading,
                    onSubmit: _sendMessage,
                  ),
                ],
              ),
      ),
    );
  }
}

// ---------------- Left Section ----------------
class _LeftSection extends StatelessWidget {
  final Function(String url)? launchURL;
  final String emailAddress;
  final String whatsappUrl;

  const _LeftSection({
    this.launchURL,
    required this.emailAddress,
    required this.whatsappUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 100),
        Text(
          "Let's Connect",
          style: GoogleFonts.poppins(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "Have an opportunity, project idea, or collaboration in mind?\nFeel free to contact me. I'd be happy to connect and discuss it.",
          style: GoogleFonts.poppins(
              fontSize: 16, color: Colors.black54, height: 1.6),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            if (whatsappUrl.isNotEmpty)
              ElevatedButton(
                onPressed: () => launchURL?.call(whatsappUrl),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset("assets/images/whatsapp.png",
                        height: 28, width: 20),
                    const SizedBox(width: 8),
                    Text("WhatsApp",
                        style: GoogleFonts.poppins(
                            fontSize: 14, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            if (emailAddress.isNotEmpty)
              ElevatedButton(
                onPressed: () => launchURL?.call('mailto:$emailAddress'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0EA5E9),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset("assets/images/Email.png"),
                    const SizedBox(width: 8),
                    Text("Email",
                        style: GoogleFonts.poppins(
                            fontSize: 14, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------- Form Section ----------------
class _FormSection extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController projectController;
  final bool isLoading;
  final VoidCallback onSubmit;

  const _FormSection({
    required this.nameController,
    required this.emailController,
    required this.projectController,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 6))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField(
              label: "Name", hint: "Your name", controller: nameController),
          const SizedBox(height: 20),
          _buildTextField(
              label: "Email", hint: "your@email.com", controller: emailController),
          const SizedBox(height: 20),
          _buildTextField(
            label: "Project Details",
            hint: "Tell me about your project or opportunity...",
            controller: projectController,
            maxLines: 5,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0EA5E9),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      "Send Message",
                      style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                GoogleFonts.poppins(fontSize: 14, color: Colors.black38),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  const BorderSide(color: Color(0xFF0EA5E9), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/admin/widgets/storage_upload_widget.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/models/portfolio_profile_model.dart';
import 'package:code_way/core/models/storage_file_ref.dart';
import 'package:code_way/core/repositories/portfolio_repository.dart';
import 'package:code_way/core/utils/validators.dart';

class AboutAdminView extends StatefulWidget {
  const AboutAdminView({super.key});

  @override
  State<AboutAdminView> createState() => _AboutAdminViewState();
}

class _AboutAdminViewState extends State<AboutAdminView> {
  final _formKey = GlobalKey<FormState>();
  final PortfolioRepository _repo = PortfolioRepository();

  final _biography = TextEditingController();
  final _focusStatement = TextEditingController();
  final _experienceYears = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  PortfolioProfileModel _current = DefaultPortfolioData.profile;
  StorageFileRef _profileImage = const StorageFileRef();
  StorageFileRef _resumeFile = const StorageFileRef();
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _biography.dispose();
    _focusStatement.dispose();
    _experienceYears.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await _repo.fetchAdminProfile();
      if (!mounted) return;
      _current = profile;
      _biography.text = profile.aboutBiography;
      _focusStatement.text = profile.focusStatement;
      _experienceYears.text = profile.experienceYears;
      _email.text = profile.emailAddress;
      _phone.text = profile.phoneNumber;
      _profileImage = profile.profileImage;
      _resumeFile = profile.resumeFile;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load About details: $e';
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final updated = _current.copyWith(
        aboutBiography: _biography.text.trim(),
        focusStatement: _focusStatement.text.trim(),
        experienceYears: _experienceYears.text.trim(),
        emailAddress: _email.text.trim(),
        phoneNumber: _phone.text.trim(),
        profileImage: _profileImage,
        resumeFile: _resumeFile,
      );
      await _repo.saveProfile(updated);
      _current = updated;
      await PortfolioController.instance.loadPublicPortfolio(
        forceRefresh: true,
      );
      if (mounted) {
        showAdminSnackBar(context, 'About & Resume settings saved.');
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Save failed: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AdminSectionHeader(
          title: 'About, Profile Image & Resume',
          subtitle:
              'Update biography, contact info, profile image, and resume PDF',
        ),
        const SizedBox(height: 20),
        if (_loading)
          const AdminLoadingState()
        else if (_error != null)
          AdminErrorState(message: _error!, onRetry: _load)
        else
          AdminCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AdminFormSectionHeader(
                    icon: Icons.perm_media_outlined,
                    title: 'Profile Media & Resume',
                    subtitle:
                        'Images & PDFs are hosted on ImageKit (ik.imagekit.io/ymugeqxzm) and linked in Firestore.',
                  ),
                  StorageImagePickerField(
                    label: 'Profile Image (ImageKit: portfolio/profile/)',
                    storageFolder: 'portfolio/profile',
                    value: _profileImage,
                    fallbackAssetPath: _current.fallbackProfileAsset,
                    onChanged: (ref) => setState(() => _profileImage = ref),
                    onPersist: (ref) async {
                      await _repo.updateProfileImage(ref);
                      _current = _current.copyWith(profileImage: ref);
                    },
                  ),
                  const SizedBox(height: 18),
                  StoragePdfPickerField(
                    label: 'Resume PDF (ImageKit: portfolio/resume/)',
                    storageFolder: 'portfolio/resume',
                    value: _resumeFile,
                    onChanged: (ref) => setState(() => _resumeFile = ref),
                    onPersist: (ref) async {
                      await _repo.updateResumeFile(ref);
                      _current = _current.copyWith(resumeFile: ref);
                    },
                  ),
                  const SizedBox(height: 24),
                  const Divider(height: 1, color: AdminColors.border),
                  const SizedBox(height: 22),
                  const AdminFormSectionHeader(
                    icon: Icons.subject_outlined,
                    title: 'Biography & Contact Details',
                    subtitle:
                        'Appears in the About section, Contact section, and Resume download.',
                  ),
                  AdminTextFormField(
                    controller: _biography,
                    label: 'About Biography',
                    hintText:
                        'Write a concise introduction highlighting your Flutter & mobile app experience...',
                    maxLines: 5,
                    minLines: 4,
                    isRequired: true,
                    validator: (v) =>
                        AppValidators.validateRequired(v, 'Biography'),
                  ),
                  const SizedBox(height: 16),
                  AdminTextFormField(
                    controller: _focusStatement,
                    label: 'Personal Focus Statement (Quote)',
                    hintText:
                        '"Flutter Developer | Mobile Application Developer focused on..."',
                    maxLines: 3,
                    minLines: 2,
                    isRequired: true,
                    validator: (v) =>
                        AppValidators.validateRequired(v, 'Focus Statement'),
                  ),
                  const SizedBox(height: 16),
                  AdminResponsiveRow(
                    first: AdminTextFormField(
                      controller: _experienceYears,
                      label: 'Experience Badge',
                      hintText: 'e.g. 1.6',
                      prefixIcon: Icons.timeline_outlined,
                      isRequired: true,
                      validator: (v) =>
                          AppValidators.validateRequired(v, 'Experience Years'),
                    ),
                    second: AdminTextFormField(
                      controller: _phone,
                      label: 'Phone Number',
                      hintText: 'e.g. 9207564536',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      isRequired: true,
                      validator: (v) =>
                          AppValidators.validateRequired(v, 'Phone Number'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AdminTextFormField(
                    controller: _email,
                    label: 'Public Email Address',
                    hintText: 'you@example.com',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    isRequired: true,
                    validator: (v) {
                      if ((v ?? '').trim().isEmpty) {
                        return 'Email is required';
                      }
                      if (!AppValidators.isValidEmail(v!)) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_saving ? 'Saving...' : 'Save Changes'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

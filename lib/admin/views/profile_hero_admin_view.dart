import 'package:flutter/material.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/models/portfolio_profile_model.dart';
import 'package:code_way/core/repositories/portfolio_repository.dart';
import 'package:code_way/core/utils/validators.dart';

class ProfileHeroAdminView extends StatefulWidget {
  const ProfileHeroAdminView({super.key});

  @override
  State<ProfileHeroAdminView> createState() => _ProfileHeroAdminViewState();
}

class _ProfileHeroAdminViewState extends State<ProfileHeroAdminView> {
  final _formKey = GlobalKey<FormState>();
  final PortfolioRepository _repo = PortfolioRepository();

  final _fullName = TextEditingController();
  final _designation = TextEditingController();
  final _professionalTitle = TextEditingController();
  final _heroHeadline = TextEditingController();
  final _heroSubtitle = TextEditingController();
  final _location = TextEditingController();

  PortfolioProfileModel _current = DefaultPortfolioData.profile;
  bool _isVisible = true;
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
    _fullName.dispose();
    _designation.dispose();
    _professionalTitle.dispose();
    _heroHeadline.dispose();
    _heroSubtitle.dispose();
    _location.dispose();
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
      _fullName.text = profile.fullName;
      _designation.text = profile.designation;
      _professionalTitle.text = profile.professionalTitle;
      _heroHeadline.text = profile.heroHeadline;
      _heroSubtitle.text = profile.heroSubtitle;
      _location.text = profile.location;
      _isVisible = profile.isVisible;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load profile: $e';
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final updated = _current.copyWith(
        fullName: _fullName.text.trim(),
        designation: _designation.text.trim(),
        professionalTitle: _professionalTitle.text.trim(),
        heroHeadline: _heroHeadline.text.trim(),
        heroSubtitle: _heroSubtitle.text.trim(),
        location: _location.text.trim(),
        isVisible: _isVisible,
      );
      await _repo.saveProfile(updated);
      _current = updated;
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (mounted) {
        showAdminSnackBar(context, 'Profile & Hero updated in Firestore.');
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Failed to save: $e', isError: true);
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
          title: 'Profile & Hero',
          subtitle: 'Manage your navbar title, designation, and Hero banner text',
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
                    icon: Icons.badge_outlined,
                    title: 'Identity & Role',
                    subtitle:
                        'Displayed in the navigation bar, Hero greeting, and browser title.',
                  ),
                  AdminResponsiveRow(
                    first: AdminTextFormField(
                      controller: _fullName,
                      label: 'Full Name (Navbar & Hero)',
                      hintText: 'Sadiqali N.M',
                      prefixIcon: Icons.person_outline,
                      isRequired: true,
                      validator: (v) =>
                          AppValidators.validateRequired(v, 'Full Name'),
                    ),
                    second: AdminTextFormField(
                      controller: _designation,
                      label: 'Professional Designation',
                      hintText: 'Flutter Developer',
                      prefixIcon: Icons.work_outline,
                      isRequired: true,
                      validator: (v) =>
                          AppValidators.validateRequired(v, 'Designation'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AdminResponsiveRow(
                    firstFlex: 2,
                    secondFlex: 1,
                    first: AdminTextFormField(
                      controller: _professionalTitle,
                      label: 'Professional Title (Mobile / Desktop)',
                      hintText:
                          'Flutter Developer | Mobile Application Developer',
                      prefixIcon: Icons.title_outlined,
                      isRequired: true,
                      validator: (v) => AppValidators.validateRequired(
                          v, 'Professional Title'),
                    ),
                    second: AdminTextFormField(
                      controller: _location,
                      label: 'Location (Optional)',
                      hintText: 'e.g. India / Remote',
                      prefixIcon: Icons.location_on_outlined,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Divider(height: 1, color: AdminColors.border),
                  const SizedBox(height: 22),
                  const AdminFormSectionHeader(
                    icon: Icons.auto_awesome_outlined,
                    title: 'Hero Banner Copy',
                    subtitle:
                        'Primary headline and value proposition shown at the top of the site.',
                  ),
                  AdminTextFormField(
                    controller: _heroHeadline,
                    label: 'Hero Headline',
                    hintText:
                        'Building Powerful Mobile Experiences with Flutter.',
                    prefixIcon: Icons.text_fields_outlined,
                    maxLines: 2,
                    isRequired: true,
                    validator: (v) =>
                        AppValidators.validateRequired(v, 'Hero Headline'),
                  ),
                  const SizedBox(height: 16),
                  AdminTextFormField(
                    controller: _heroSubtitle,
                    label: 'Hero Subtitle',
                    hintText:
                        'Flutter Developer specializing in Android and iOS application development.',
                    prefixIcon: Icons.short_text_outlined,
                    maxLines: 2,
                    isRequired: true,
                    validator: (v) =>
                        AppValidators.validateRequired(v, 'Hero Subtitle'),
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show About & Profile Visibility'),
                    subtitle: const Text(
                      'Controls visibility of the public About section',
                    ),
                    value: _isVisible,
                    onChanged: (v) => setState(() => _isVisible = v),
                  ),
                  const SizedBox(height: 18),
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
                            horizontal: 24, vertical: 14),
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

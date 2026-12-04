import 'package:flutter/material.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/models/site_settings_model.dart';
import 'package:code_way/core/repositories/settings_repository.dart';
import 'package:code_way/core/utils/validators.dart';

class FooterSettingsAdminView extends StatefulWidget {
  const FooterSettingsAdminView({super.key});

  @override
  State<FooterSettingsAdminView> createState() =>
      _FooterSettingsAdminViewState();
}

class _FooterSettingsAdminViewState extends State<FooterSettingsAdminView> {
  final _formKey = GlobalKey<FormState>();
  final SettingsRepository _repo = SettingsRepository();

  final _taglineCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _copyrightCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _newLinkLabelCtrl = TextEditingController();
  final _newLinkUrlCtrl = TextEditingController();

  List<FooterLinkItem> _additionalLinks = [];
  bool _showSocialLinks = true;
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
    _taglineCtrl.dispose();
    _descriptionCtrl.dispose();
    _copyrightCtrl.dispose();
    _yearCtrl.dispose();
    _newLinkLabelCtrl.dispose();
    _newLinkUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final settings = await _repo.fetchAdminSettings();
      if (!mounted) return;
      _taglineCtrl.text = settings.footerTagline;
      _descriptionCtrl.text = settings.footerDescription;
      _copyrightCtrl.text = settings.copyrightText;
      _yearCtrl.text = settings.copyrightYear;
      _additionalLinks = [...settings.additionalLinks];
      _showSocialLinks = settings.showSocialLinks;
      _isVisible = settings.isVisible;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load footer settings: $e';
        _loading = false;
      });
    }
  }

  void _addFooterLink() {
    final label = _newLinkLabelCtrl.text.trim();
    final url = _newLinkUrlCtrl.text.trim();
    if (label.isEmpty) {
      showAdminSnackBar(context, 'Link label is required.', isError: true);
      return;
    }
    if (!AppValidators.isValidLaunchUrl(url)) {
      showAdminSnackBar(
        context,
        'Enter a valid URL starting with https:// or http://',
        isError: true,
      );
      return;
    }
    setState(() {
      _additionalLinks = [
        ..._additionalLinks,
        FooterLinkItem(label: label, url: url),
      ];
      _newLinkLabelCtrl.clear();
      _newLinkUrlCtrl.clear();
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final model = SiteSettingsModel(
        footerTagline: _taglineCtrl.text.trim(),
        footerDescription: _descriptionCtrl.text.trim(),
        copyrightText: _copyrightCtrl.text.trim(),
        copyrightYear: _yearCtrl.text.trim(),
        additionalLinks: _additionalLinks,
        showSocialLinks: _showSocialLinks,
        isVisible: _isVisible,
      );
      await _repo.saveSettings(model);
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (mounted) {
        showAdminSnackBar(context, 'Footer settings updated successfully.');
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(
          context,
          'Failed to save footer settings: $e',
          isError: true,
        );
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
        AdminSectionHeader(
          title: 'Footer Settings',
          subtitle:
              'Manage footer tagline, copyright line, extra links, and social icon visibility (`settings/general`).',
          action: ElevatedButton.icon(
            onPressed: (_loading || _saving) ? null : _save,
            icon: const Icon(Icons.save),
            label: Text(_saving ? 'Saving...' : 'Save Changes'),
          ),
        ),
        const SizedBox(height: 20),
        if (_loading)
          const AdminLoadingState(message: 'Loading footer settings...')
        else if (_error != null)
          AdminErrorState(message: _error!, onRetry: _load)
        else
          Form(
            key: _formKey,
            child: Column(
              children: [
                AdminCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AdminFormSectionHeader(
                        icon: Icons.web_asset_outlined,
                        title: 'Footer Content & Copyright',
                        subtitle:
                            'Appears at the bottom of every public portfolio section.',
                      ),
                      AdminTextFormField(
                        controller: _taglineCtrl,
                        label: 'Footer Tagline',
                        hintText:
                            'Flutter Developer | Building Cross-Platform Mobile Applications',
                        prefixIcon: Icons.short_text_outlined,
                        isRequired: true,
                        validator: (v) =>
                            AppValidators.validateRequired(v, 'Footer tagline'),
                      ),
                      const SizedBox(height: 16),
                      AdminTextFormField(
                        controller: _descriptionCtrl,
                        label: 'Footer Description (Optional)',
                        hintText: 'Optional secondary text below the brand...',
                        maxLines: 3,
                        minLines: 2,
                      ),
                      const SizedBox(height: 16),
                      AdminResponsiveRow(
                        firstFlex: 3,
                        secondFlex: 1,
                        first: AdminTextFormField(
                          controller: _copyrightCtrl,
                          label: 'Copyright Text',
                          hintText: '© 2026 Sadiqali N.M All Rights Reserved.',
                          prefixIcon: Icons.copyright_outlined,
                          isRequired: true,
                          validator: (v) => AppValidators.validateRequired(
                            v,
                            'Copyright text',
                          ),
                        ),
                        second: AdminTextFormField(
                          controller: _yearCtrl,
                          label: 'Year',
                          hintText: '2026',
                          prefixIcon: Icons.calendar_today_outlined,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Show Social Links in Footer'),
                        value: _showSocialLinks,
                        onChanged: (v) =>
                            setState(() => _showSocialLinks = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Footer Section Visible'),
                        value: _isVisible,
                        onChanged: (v) => setState(() => _isVisible = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AdminCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AdminFormSectionHeader(
                        icon: Icons.add_link_outlined,
                        title: 'Additional Footer Links',
                        subtitle:
                            'Optional external links displayed alongside footer navigation.',
                      ),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final labelField = AdminTextField(
                            controller: _newLinkLabelCtrl,
                            label: 'Label',
                            hintText: 'e.g. Play Store',
                            prefixIcon: Icons.label_outline,
                          );
                          final urlField = AdminTextField(
                            controller: _newLinkUrlCtrl,
                            label: 'URL',
                            hintText: 'https://...',
                            prefixIcon: Icons.link_outlined,
                            keyboardType: TextInputType.url,
                          );
                          final addButton = ElevatedButton.icon(
                            onPressed: _addFooterLink,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AdminColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 15,
                              ),
                            ),
                          );
                          if (constraints.maxWidth >= 640) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(child: labelField),
                                const SizedBox(width: 12),
                                Expanded(flex: 2, child: urlField),
                                const SizedBox(width: 12),
                                addButton,
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              labelField,
                              const SizedBox(height: 12),
                              urlField,
                              const SizedBox(height: 12),
                              addButton,
                            ],
                          );
                        },
                      ),
                      if (_additionalLinks.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        ...List.generate(_additionalLinks.length, (i) {
                          final link = _additionalLinks[i];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.link, size: 18),
                            title: Text(link.label),
                            subtitle: Text(link.url),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AdminColors.danger,
                              ),
                              onPressed: () {
                                setState(() {
                                  _additionalLinks = [..._additionalLinks]
                                    ..removeAt(i);
                                });
                              },
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

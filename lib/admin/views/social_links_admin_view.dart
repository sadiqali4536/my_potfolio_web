import 'package:flutter/material.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/admin/widgets/storage_upload_widget.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/models/social_link_model.dart';
import 'package:code_way/core/models/storage_file_ref.dart';
import 'package:code_way/core/repositories/social_links_repository.dart';
import 'package:code_way/core/services/storage_service.dart';
import 'package:code_way/core/utils/validators.dart';

class SocialLinksAdminView extends StatefulWidget {
  const SocialLinksAdminView({super.key});

  @override
  State<SocialLinksAdminView> createState() => _SocialLinksAdminViewState();
}

class _SocialLinksAdminViewState extends State<SocialLinksAdminView> {
  final SocialLinksRepository _repo = SocialLinksRepository();
  List<SocialLinkModel> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _repo.fetchAllAdmin();
      if (!mounted) return;
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load social links: $e';
        _loading = false;
      });
    }
  }

  Future<void> _move(int index, int delta) async {
    final target = index + delta;
    if (target < 0 || target >= _items.length) return;
    final list = [..._items];
    final moved = list.removeAt(index);
    list.insert(target, moved);
    setState(() => _items = list);
    try {
      await _repo.updateSortOrders(list.map((e) => e.id).toList());
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Reorder failed: $e', isError: true);
      }
      await _load();
    }
  }

  Future<void> _toggleVisibility(SocialLinkModel item) async {
    try {
      await _repo.toggleVisibility(item.id, !item.isVisible);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Update failed: $e', isError: true);
      }
    }
  }

  Future<void> _delete(SocialLinkModel item) async {
    final ok = await showAdminConfirmDialog(
      context,
      title: 'Delete Social Link',
      message: 'Delete "${item.label}" (${item.platform})?',
    );
    if (!ok) return;
    try {
      await _repo.deleteSocialLinkWithMedia(item);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (mounted) showAdminSnackBar(context, 'Social link deleted.');
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Delete failed: $e', isError: true);
      }
    }
  }

  Future<void> _openEditor({SocialLinkModel? existing}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _SocialLinkEditorDialog(
        existing: existing,
        nextSortOrder: _items.length + 1,
        repo: _repo,
      ),
    );
    if (saved == true) {
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
    }
  }

  IconData _platformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'github':
        return Icons.code;
      case 'linkedin':
        return Icons.work_outline;
      case 'instagram':
        return Icons.camera_alt_outlined;
      case 'whatsapp':
        return Icons.chat_bubble_outline;
      case 'email':
        return Icons.email_outlined;
      default:
        return Icons.link;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminSectionHeader(
          title: 'Social Links',
          subtitle:
              'Manage GitHub, LinkedIn, Instagram, WhatsApp, and custom links shown in Contact & Footer.',
          action: ElevatedButton.icon(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('Add Link'),
          ),
        ),
        const SizedBox(height: 20),
        if (_loading)
          const AdminLoadingState(message: 'Loading social links...')
        else if (_error != null)
          AdminErrorState(message: _error!, onRetry: _load)
        else if (_items.isEmpty)
          AdminEmptyState(
            icon: Icons.share_outlined,
            title: 'No social links in Firestore yet',
            subtitle:
                'Add social links here or seed default links from Dashboard.',
            action: ElevatedButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add),
              label: const Text('Add Social Link'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = _items[index];
              return AdminCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AdminColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(21),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: item.iconFile.downloadUrl.isNotEmpty
                          ? Image.network(
                              item.iconFile.downloadUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                _platformIcon(item.platform),
                                color: AdminColors.primary,
                              ),
                            )
                          : (item.assetPath.isNotEmpty
                              ? Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Image.asset(
                                    item.assetPath,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Icon(
                                      _platformIcon(item.platform),
                                      color: AdminColors.primary,
                                    ),
                                  ),
                                )
                              : Icon(
                                  _platformIcon(item.platform),
                                  color: AdminColors.primary,
                                )),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  item.label.isNotEmpty
                                      ? item.label
                                      : item.platform,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AdminColors.background,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AdminColors.border),
                                ),
                                child: Text(
                                  item.platform.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AdminColors.textMuted,
                                  ),
                                ),
                              ),
                              if (!item.isVisible) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AdminColors.warning
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Hidden',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AdminColors.warning,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AdminColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Move up',
                      onPressed: index == 0 ? null : () => _move(index, -1),
                      icon: const Icon(Icons.arrow_upward, size: 18),
                    ),
                    IconButton(
                      tooltip: 'Move down',
                      onPressed: index == _items.length - 1
                          ? null
                          : () => _move(index, 1),
                      icon: const Icon(Icons.arrow_downward, size: 18),
                    ),
                    Switch(
                      value: item.isVisible,
                      onChanged: (_) => _toggleVisibility(item),
                    ),
                    IconButton(
                      tooltip: 'Edit',
                      onPressed: () => _openEditor(existing: item),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      onPressed: () => _delete(item),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AdminColors.danger,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

class _SocialLinkEditorDialog extends StatefulWidget {
  final SocialLinkModel? existing;
  final int nextSortOrder;
  final SocialLinksRepository repo;

  const _SocialLinkEditorDialog({
    required this.existing,
    required this.nextSortOrder,
    required this.repo,
  });

  @override
  State<_SocialLinkEditorDialog> createState() =>
      _SocialLinkEditorDialogState();
}

class _SocialLinkEditorDialogState extends State<_SocialLinkEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _platform;
  late TextEditingController _labelCtrl;
  late TextEditingController _urlCtrl;
  late TextEditingController _assetCtrl;
  late StorageFileRef _iconFile;
  late bool _isVisible;
  final List<StorageFileRef> _unsavedUploads = [];
  bool _saving = false;

  Future<void> _cleanupUnsavedAndClose() async {
    final storage = StorageService();
    for (final ref in _unsavedUploads) {
      if (ref.imageKitFileId.isNotEmpty) {
        try {
          await storage.deleteMedia(ref);
        } catch (_) {}
      }
    }
    if (mounted) Navigator.pop(context, false);
  }

  static const List<String> _platforms = [
    'github',
    'linkedin',
    'instagram',
    'whatsapp',
    'email',
    'other',
  ];

  static const Map<String, String> _defaultAssets = {
    'github': 'assets/icons/github.png',
    'linkedin': 'assets/icons/linkedin.png',
    'instagram': 'assets/icons/instagram.png',
    'whatsapp': 'assets/icons/whatsapp.png',
  };

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final existingPlatform = (e?.platform ?? 'github').toLowerCase();
    _platform =
        _platforms.contains(existingPlatform) ? existingPlatform : 'other';
    _labelCtrl = TextEditingController(text: e?.label ?? 'GitHub');
    _urlCtrl = TextEditingController(text: e?.url ?? '');
    _assetCtrl = TextEditingController(
      text: e?.assetPath ?? (_defaultAssets[_platform] ?? ''),
    );
    _iconFile = e?.iconFile ?? const StorageFileRef();
    _isVisible = e?.isVisible ?? true;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _urlCtrl.dispose();
    _assetCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final existing = widget.existing;
      final model = SocialLinkModel(
        id: existing?.id ?? '',
        platform: _platform,
        label: _labelCtrl.text.trim(),
        url: _urlCtrl.text.trim(),
        iconKey: _platform,
        iconFile: _iconFile,
        assetPath: _assetCtrl.text.trim(),
        sortOrder: existing?.sortOrder ?? widget.nextSortOrder,
        isVisible: _isVisible,
      );
      await widget.repo.saveSocialLink(model, isNew: existing == null);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showAdminSnackBar(context, 'Failed to save link: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Add Social Link' : 'Edit Social Link',
      ),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AdminDropdownFormField<String>(
                  initialValue: _platform,
                  label: 'Platform',
                  prefixIcon: Icons.share_outlined,
                  isRequired: true,
                  items: _platforms
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(p[0].toUpperCase() + p.substring(1)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _platform = v;
                      if (widget.existing == null) {
                        _labelCtrl.text = v[0].toUpperCase() + v.substring(1);
                        _assetCtrl.text = _defaultAssets[v] ?? '';
                      }
                    });
                  },
                ),
                const SizedBox(height: 14),
                AdminTextFormField(
                  controller: _labelCtrl,
                  label: 'Display Label',
                  hintText: 'e.g. GitHub',
                  prefixIcon: Icons.label_outline,
                  isRequired: true,
                  validator: (v) =>
                      AppValidators.validateRequired(v, 'Display label'),
                ),
                const SizedBox(height: 14),
                AdminTextFormField(
                  controller: _urlCtrl,
                  label: 'Profile / Contact URL',
                  hintText: 'https://github.com/username',
                  prefixIcon: Icons.link_outlined,
                  keyboardType: TextInputType.url,
                  isRequired: true,
                  validator: (v) =>
                      AppValidators.validateRequiredUrl(v, allowMailTel: true),
                ),
                const SizedBox(height: 14),
                AdminTextFormField(
                  controller: _assetCtrl,
                  label: 'Asset Icon Path (Optional)',
                  hintText: 'assets/images/GitHub.png',
                  prefixIcon: Icons.image_outlined,
                ),
                const SizedBox(height: 14),
                StorageImagePickerField(
                  label: 'Choose Image from Gallery (ImageKit: social_links/)',
                  storageFolder: 'social_links',
                  value: _iconFile,
                  fallbackAssetPath:
                      _assetCtrl.text.trim().isNotEmpty ? _assetCtrl.text.trim() : null,
                  isPathReferencedElsewhere: (key) =>
                      widget.repo.isMediaReferencedElsewhere(
                    key,
                    excludingId: widget.existing?.id,
                  ),
                  onPersist: widget.existing != null
                      ? (ref) => widget.repo.updateIconFile(
                            widget.existing!.id,
                            ref,
                          )
                      : null,
                  onTempUploaded: (ref) => _unsavedUploads.add(ref),
                  onChanged: (ref) => setState(() => _iconFile = ref),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Visible on public site'),
                  value: _isVisible,
                  onChanged: (v) => setState(() => _isVisible = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : _cleanupUnsavedAndClose,
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}

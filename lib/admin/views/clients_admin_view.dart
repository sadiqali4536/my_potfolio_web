import 'package:flutter/material.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/admin/widgets/storage_upload_widget.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/models/client_model.dart';
import 'package:code_way/core/models/storage_file_ref.dart';
import 'package:code_way/core/repositories/clients_repository.dart';
import 'package:code_way/core/services/storage_service.dart';
import 'package:code_way/core/utils/validators.dart';

class ClientsAdminView extends StatefulWidget {
  const ClientsAdminView({super.key});

  @override
  State<ClientsAdminView> createState() => _ClientsAdminViewState();
}

class _ClientsAdminViewState extends State<ClientsAdminView> {
  final ClientsRepository _repo = ClientsRepository();
  List<ClientModel> _items = [];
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
        _error = 'Failed to load clients: $e';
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
      if (mounted) showAdminSnackBar(context, 'Reorder failed: $e', isError: true);
      await _load();
    }
  }

  Future<void> _toggleVisibility(ClientModel client) async {
    try {
      await _repo.toggleVisibility(client.id, !client.isVisible);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Failed: $e', isError: true);
    }
  }

  Future<void> _delete(ClientModel client) async {
    final ok = await showAdminConfirmDialog(
      context,
      title: 'Delete Client',
      message: 'Delete "${client.name}" and its uploaded Storage logo?',
    );
    if (!ok) return;
    try {
      await _repo.deleteClientWithMedia(client);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (mounted) showAdminSnackBar(context, 'Client deleted.');
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Delete failed: $e', isError: true);
    }
  }

  Future<void> _openEditor({ClientModel? existing}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _ClientEditorDialog(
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminSectionHeader(
          title: 'Clients',
          subtitle: 'Manage client logos and project experience references',
          action: ElevatedButton.icon(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('Add Client'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_loading)
          const AdminLoadingState()
        else if (_error != null)
          AdminErrorState(message: _error!, onRetry: _load)
        else if (_items.isEmpty)
          AdminEmptyState(
            icon: Icons.business_outlined,
            title: 'No clients in Firestore',
            subtitle: 'Initialize defaults from Dashboard or add a client.',
            action: ElevatedButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add),
              label: const Text('Add Client'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final client = _items[index];
              return AdminCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 44,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AdminColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AdminColors.border),
                      ),
                      child: client.logoFile.downloadUrl.isNotEmpty
                          ? Image.network(client.logoFile.downloadUrl,
                              fit: BoxFit.contain)
                          : (client.assetPath.isNotEmpty
                              ? Image.asset(client.assetPath,
                                  fit: BoxFit.contain)
                              : const Icon(Icons.business)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            client.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            '${client.isVisible ? "Visible" : "Hidden"}${client.websiteUrl.isNotEmpty ? " • ${client.websiteUrl}" : ""}',
                            style: const TextStyle(
                                color: AdminColors.textMuted, fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: index > 0 ? () => _move(index, -1) : null,
                      icon: const Icon(Icons.arrow_upward, size: 18),
                    ),
                    IconButton(
                      onPressed: index < _items.length - 1
                          ? () => _move(index, 1)
                          : null,
                      icon: const Icon(Icons.arrow_downward, size: 18),
                    ),
                    IconButton(
                      onPressed: () => _toggleVisibility(client),
                      icon: Icon(
                        client.isVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openEditor(existing: client),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                    ),
                    IconButton(
                      onPressed: () => _delete(client),
                      icon: const Icon(Icons.delete_outline,
                          size: 18, color: AdminColors.danger),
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

class _ClientEditorDialog extends StatefulWidget {
  final ClientModel? existing;
  final int nextSortOrder;
  final ClientsRepository repo;

  const _ClientEditorDialog({
    required this.existing,
    required this.nextSortOrder,
    required this.repo,
  });

  @override
  State<_ClientEditorDialog> createState() => _ClientEditorDialogState();
}

class _ClientEditorDialogState extends State<_ClientEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _website;
  late final TextEditingController _playStore;
  late final TextEditingController _appStore;
  late final TextEditingController _description;
  late StorageFileRef _logoFile;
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

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _website = TextEditingController(text: e?.websiteUrl ?? '');
    _playStore = TextEditingController(text: e?.playStoreUrl ?? '');
    _appStore = TextEditingController(text: e?.appStoreUrl ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _logoFile = e?.logoFile ?? const StorageFileRef();
    _isVisible = e?.isVisible ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _website.dispose();
    _playStore.dispose();
    _appStore.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final isNew = widget.existing == null;
      final model = ClientModel(
        id: widget.existing?.id ?? '',
        name: _name.text.trim(),
        logoFile: _logoFile,
        assetPath: widget.existing?.assetPath ?? '',
        websiteUrl: _website.text.trim(),
        playStoreUrl: _playStore.text.trim(),
        appStoreUrl: _appStore.text.trim(),
        description: _description.text.trim(),
        sortOrder: widget.existing?.sortOrder ?? widget.nextSortOrder,
        isVisible: _isVisible,
      );
      await widget.repo.saveClient(model, isNew: isNew);
      if (mounted) {
        showAdminSnackBar(context, isNew ? 'Client added.' : 'Client updated.');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Save failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Client' : 'Edit Client'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AdminTextFormField(
                  controller: _name,
                  label: 'Client Name',
                  hintText: 'e.g. Career Maker',
                  prefixIcon: Icons.business_outlined,
                  isRequired: true,
                  validator: (v) =>
                      AppValidators.validateRequired(v, 'Client Name'),
                ),
                const SizedBox(height: 14),
                AdminTextFormField(
                  controller: _website,
                  label: 'Website URL (Optional)',
                  hintText: 'https://...',
                  prefixIcon: Icons.language_outlined,
                  keyboardType: TextInputType.url,
                  validator: (v) =>
                      AppValidators.validateOptionalUrl(v, allowMailTel: false),
                ),
                const SizedBox(height: 14),
                AdminResponsiveRow(
                  first: AdminTextFormField(
                    controller: _playStore,
                    label: 'Play Store URL (Optional)',
                    hintText: 'https://play.google.com/store/...',
                    prefixIcon: Icons.shop_outlined,
                    keyboardType: TextInputType.url,
                    validator: (v) => AppValidators.validateOptionalUrl(
                        v,
                        allowMailTel: false),
                  ),
                  second: AdminTextFormField(
                    controller: _appStore,
                    label: 'App Store URL (Optional)',
                    hintText: 'https://apps.apple.com/...',
                    prefixIcon: Icons.phone_iphone_outlined,
                    keyboardType: TextInputType.url,
                    validator: (v) => AppValidators.validateOptionalUrl(
                        v,
                        allowMailTel: false),
                  ),
                ),
                const SizedBox(height: 14),
                AdminTextFormField(
                  controller: _description,
                  label: 'Description (Optional)',
                  hintText: 'Short note about client or engagement...',
                  maxLines: 2,
                ),
                const SizedBox(height: 14),
                StorageImagePickerField(
                  label: 'Client Logo (ImageKit: clients/)',
                  storageFolder: 'clients',
                  value: _logoFile,
                  fallbackAssetPath: widget.existing?.assetPath,
                  isPathReferencedElsewhere: (key) =>
                      widget.repo.isMediaReferencedElsewhere(
                    key,
                    excludingClientId: widget.existing?.id,
                  ),
                  onPersist: widget.existing != null
                      ? (ref) => widget.repo.updateLogoFile(
                            widget.existing!.id,
                            ref.toMap(includeServerTimestamp: true),
                          )
                      : null,
                  onTempUploaded: (ref) => _unsavedUploads.add(ref),
                  onChanged: (ref) => setState(() => _logoFile = ref),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Visible on Public Portfolio'),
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

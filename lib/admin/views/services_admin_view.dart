import 'package:flutter/material.dart';
import 'package:code_way/MVVM/pages/service_details_page.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/admin/widgets/storage_upload_widget.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/models/service_model.dart';
import 'package:code_way/core/models/storage_file_ref.dart';
import 'package:code_way/core/repositories/services_repository.dart';
import 'package:code_way/core/services/storage_service.dart';
import 'package:code_way/core/utils/validators.dart';

class ServicesAdminView extends StatefulWidget {
  const ServicesAdminView({super.key});

  @override
  State<ServicesAdminView> createState() => _ServicesAdminViewState();
}

class _ServicesAdminViewState extends State<ServicesAdminView> {
  final ServicesRepository _repo = ServicesRepository();
  List<ServiceModel> _items = [];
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
        _error = 'Failed to load services: $e';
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

  Future<void> _toggleVisibility(ServiceModel service) async {
    try {
      await _repo.toggleVisibility(service.id, !service.isVisible);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Failed: $e', isError: true);
    }
  }

  Future<void> _delete(ServiceModel service) async {
    final ok = await showAdminConfirmDialog(
      context,
      title: 'Delete Service',
      message: 'Delete "${service.title}"?',
    );
    if (!ok) return;
    try {
      await _repo.deleteServiceWithMedia(service);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (mounted) showAdminSnackBar(context, 'Service deleted.');
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Delete failed: $e', isError: true);
    }
  }

  Future<void> _openEditor({ServiceModel? existing}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _ServiceEditorDialog(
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
          title: 'Services / Capabilities',
          subtitle: 'Manage service cards, colors, icons, and feature details',
          action: ElevatedButton.icon(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('Add Service'),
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
            icon: Icons.design_services_outlined,
            title: 'No services in Firestore',
            subtitle: 'Initialize defaults from Dashboard or add a service.',
            action: ElevatedButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add),
              label: const Text('Add Service'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final service = _items[index];
              return AdminCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: service.bgColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: service.iconFile.downloadUrl.isNotEmpty
                          ? Image.network(service.iconFile.downloadUrl,
                              fit: BoxFit.contain)
                          : Icon(service.iconData, color: service.iconColor),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            '${service.shortDescription} • ${service.features.length} features • ${service.isVisible ? "Visible" : "Hidden"}',
                            style: const TextStyle(
                                color: AdminColors.textMuted, fontSize: 12),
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
                      tooltip: 'Preview details',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ServiceDetailsPage(
                                service: service.toLegacyMap()),
                          ),
                        );
                      },
                      icon: const Icon(Icons.open_in_new, size: 18),
                    ),
                    IconButton(
                      onPressed: () => _toggleVisibility(service),
                      icon: Icon(
                        service.isVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openEditor(existing: service),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                    ),
                    IconButton(
                      onPressed: () => _delete(service),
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

class _ServiceEditorDialog extends StatefulWidget {
  final ServiceModel? existing;
  final int nextSortOrder;
  final ServicesRepository repo;

  const _ServiceEditorDialog({
    required this.existing,
    required this.nextSortOrder,
    required this.repo,
  });

  @override
  State<_ServiceEditorDialog> createState() => _ServiceEditorDialogState();
}

class _ServiceEditorDialogState extends State<_ServiceEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _shortDesc;
  late final TextEditingController _fullDesc;

  late String _iconKey;
  late int _bgColorHex;
  late int _iconColorHex;
  late StorageFileRef _iconFile;
  late List<String> _features;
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

  static const List<MapEntry<String, List<int>>> _colorPresets = [
    MapEntry('Blue', [0xFFE8F3FF, 0xFF007BFF]),
    MapEntry('Green', [0xFFE9F9F0, 0xFF00C853]),
    MapEntry('Purple', [0xFFF3E8FF, 0xFF8E24AA]),
    MapEntry('Orange', [0xFFFFF3E0, 0xFFFF9800]),
    MapEntry('Sky', [0xFFE3F2FD, 0xFF2196F3]),
    MapEntry('Emerald', [0xFFE8F5E9, 0xFF4CAF50]),
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _shortDesc = TextEditingController(text: e?.shortDescription ?? '');
    _fullDesc = TextEditingController(text: e?.fullDescription ?? '');
    _iconKey = e?.iconKey ?? 'phone_android';
    _bgColorHex = e?.bgColorHex ?? 0xFFE8F3FF;
    _iconColorHex = e?.iconColorHex ?? 0xFF007BFF;
    _iconFile = e?.iconFile ?? const StorageFileRef();
    _features = [...(e?.features ?? const [])];
    _isVisible = e?.isVisible ?? true;
  }

  @override
  void dispose() {
    _title.dispose();
    _shortDesc.dispose();
    _fullDesc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final isNew = widget.existing == null;
      final model = ServiceModel(
        id: widget.existing?.id ?? '',
        title: _title.text.trim(),
        shortDescription: _shortDesc.text.trim(),
        fullDescription: _fullDesc.text.trim(),
        iconKey: _iconKey,
        iconFile: _iconFile,
        bgColorHex: _bgColorHex,
        iconColorHex: _iconColorHex,
        features: _features,
        sortOrder: widget.existing?.sortOrder ?? widget.nextSortOrder,
        isVisible: _isVisible,
      );
      await widget.repo.saveService(model, isNew: isNew);
      if (mounted) {
        showAdminSnackBar(context, isNew ? 'Service added.' : 'Service updated.');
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
      title: Text(widget.existing == null ? 'Add Service' : 'Edit Service'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AdminTextFormField(
                  controller: _title,
                  label: 'Service Title',
                  hintText: 'e.g. Mobile App Development',
                  prefixIcon: Icons.design_services_outlined,
                  isRequired: true,
                  validator: (v) => AppValidators.validateRequired(v, 'Title'),
                ),
                const SizedBox(height: 14),
                AdminTextFormField(
                  controller: _shortDesc,
                  label: 'Short Description (Card)',
                  hintText: 'Concise summary displayed on the service card...',
                  maxLines: 2,
                  isRequired: true,
                  validator: (v) =>
                      AppValidators.validateRequired(v, 'Short Description'),
                ),
                const SizedBox(height: 14),
                AdminTextFormField(
                  controller: _fullDesc,
                  label: 'Full Description (Details Page)',
                  hintText:
                      'Detailed description shown on the service details screen...',
                  maxLines: 3,
                  minLines: 2,
                ),
                const SizedBox(height: 14),
                AdminDropdownFormField<String>(
                  initialValue: ServiceModel.availableIconKeys
                          .any((e) => e.key == _iconKey)
                      ? _iconKey
                      : 'phone_android',
                  label: 'Material Icon',
                  isRequired: true,
                  items: ServiceModel.availableIconKeys
                      .map((entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Row(
                              children: [
                                Icon(ServiceModel.iconFromKey(entry.key),
                                    size: 18, color: AdminColors.primary),
                                const SizedBox(width: 10),
                                Text(entry.value),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _iconKey = v);
                  },
                ),
                const SizedBox(height: 12),
                const Text('Color Theme',
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _colorPresets.map((preset) {
                    final selected = _iconColorHex == preset.value[1];
                    return ChoiceChip(
                      label: Text(preset.key),
                      selected: selected,
                      avatar: CircleAvatar(
                        backgroundColor: Color(preset.value[1]),
                      ),
                      onSelected: (_) {
                        setState(() {
                          _bgColorHex = preset.value[0];
                          _iconColorHex = preset.value[1];
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                StorageImagePickerField(
                  label: 'Custom Service Icon (Optional, ImageKit: services/)',
                  storageFolder: 'services',
                  value: _iconFile,
                  isPathReferencedElsewhere: (key) =>
                      widget.repo.isMediaReferencedElsewhere(
                    key,
                    excludingServiceId: widget.existing?.id,
                  ),
                  onPersist: widget.existing != null
                      ? (ref) => widget.repo.updateIconFile(
                            widget.existing!.id,
                            ref.toMap(includeServerTimestamp: true),
                          )
                      : null,
                  onTempUploaded: (ref) => _unsavedUploads.add(ref),
                  onChanged: (ref) => setState(() => _iconFile = ref),
                ),
                const SizedBox(height: 14),
                AdminStringListEditor(
                  label: 'Deliverables / Features',
                  hint: 'Add a service capability...',
                  items: _features,
                  onChanged: (v) => setState(() => _features = v),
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

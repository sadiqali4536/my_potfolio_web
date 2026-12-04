import 'package:flutter/material.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/admin/widgets/storage_upload_widget.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/models/skill_model.dart';
import 'package:code_way/core/models/storage_file_ref.dart';
import 'package:code_way/core/repositories/skills_repository.dart';
import 'package:code_way/core/services/storage_service.dart';
import 'package:code_way/core/utils/validators.dart';

class SkillsAdminView extends StatefulWidget {
  const SkillsAdminView({super.key});

  @override
  State<SkillsAdminView> createState() => _SkillsAdminViewState();
}

class _SkillsAdminViewState extends State<SkillsAdminView> {
  final SkillsRepository _repo = SkillsRepository();
  final TextEditingController _searchController = TextEditingController();

  List<SkillModel> _items = [];
  bool _loading = true;
  String? _error;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        _error = 'Failed to load skills: $e';
        _loading = false;
      });
    }
  }

  List<String> get _categories {
    final set = <String>{'All'};
    for (final s in _items) {
      if (s.category.trim().isNotEmpty) set.add(s.category.trim());
    }
    return set.toList();
  }

  List<SkillModel> get _filtered {
    final q = _searchController.text.trim().toLowerCase();
    return _items.where((s) {
      final matchCat =
          _selectedCategory == 'All' || s.category == _selectedCategory;
      final matchQuery = q.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.category.toLowerCase().contains(q);
      return matchCat && matchQuery;
    }).toList();
  }

  Future<void> _toggleVisibility(SkillModel skill) async {
    try {
      await _repo.toggleVisibility(skill.id, !skill.isVisible);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Failed: $e', isError: true);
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

  Future<void> _delete(SkillModel skill) async {
    final ok = await showAdminConfirmDialog(
      context,
      title: 'Delete Skill',
      message: 'Remove "${skill.name}" from Firestore?',
    );
    if (!ok) return;
    try {
      await _repo.deleteSkillWithMedia(skill);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (mounted) showAdminSnackBar(context, 'Skill deleted.');
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Delete failed: $e', isError: true);
    }
  }

  Future<void> _openEditor({SkillModel? existing}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _SkillEditorDialog(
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
    final filtered = _filtered;
    final canReorder =
        _searchController.text.trim().isEmpty && _selectedCategory == 'All';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminSectionHeader(
          title: 'Technical Skills',
          subtitle: 'Add, edit, reorder, or hide technical skill badges',
          action: ElevatedButton.icon(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('Add Skill'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 16),
        AdminCard(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                height: 44,
                child: AdminTextField(
                  controller: _searchController,
                  hintText: 'Search skills...',
                  prefixIcon: Icons.search,
                  isSearch: true,
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AdminFormTheme.inputBg,
                  borderRadius:
                      BorderRadius.circular(AdminFormTheme.borderRadius),
                  border: Border.all(color: AdminFormTheme.inputBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _categories.contains(_selectedCategory)
                        ? _selectedCategory
                        : 'All',
                    isDense: true,
                    borderRadius:
                        BorderRadius.circular(AdminFormTheme.borderRadius),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AdminColors.textMuted,
                    ),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedCategory = v);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_loading)
          const AdminLoadingState()
        else if (_error != null)
          AdminErrorState(message: _error!, onRetry: _load)
        else if (filtered.isEmpty)
          AdminEmptyState(
            icon: Icons.bolt_outlined,
            title: 'No skills found in Firestore',
            subtitle:
                'Initialize defaults from Dashboard or add a new technical skill.',
            action: ElevatedButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add),
              label: const Text('Add Skill'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final skill = filtered[index];
              return AdminCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    if (skill.iconFile.downloadUrl.isNotEmpty)
                      Image.network(skill.iconFile.downloadUrl,
                          width: 28, height: 28)
                    else if (skill.assetPath.isNotEmpty)
                      Image.asset(skill.assetPath, width: 28, height: 28)
                    else
                      const Icon(Icons.bolt, color: AdminColors.primary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            skill.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '${skill.category} • ${skill.isVisible ? "Visible" : "Hidden"}',
                            style: const TextStyle(
                              color: AdminColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (canReorder) ...[
                      IconButton(
                        onPressed: index > 0 ? () => _move(index, -1) : null,
                        icon: const Icon(Icons.arrow_upward, size: 18),
                      ),
                      IconButton(
                        onPressed: index < filtered.length - 1
                            ? () => _move(index, 1)
                            : null,
                        icon: const Icon(Icons.arrow_downward, size: 18),
                      ),
                    ],
                    IconButton(
                      tooltip: skill.isVisible ? 'Hide' : 'Show',
                      onPressed: () => _toggleVisibility(skill),
                      icon: Icon(
                        skill.isVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openEditor(existing: skill),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                    ),
                    IconButton(
                      onPressed: () => _delete(skill),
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

class _SkillEditorDialog extends StatefulWidget {
  final SkillModel? existing;
  final int nextSortOrder;
  final SkillsRepository repo;

  const _SkillEditorDialog({
    required this.existing,
    required this.nextSortOrder,
    required this.repo,
  });

  @override
  State<_SkillEditorDialog> createState() => _SkillEditorDialogState();
}

class _SkillEditorDialogState extends State<_SkillEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _iconKey;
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

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _category = TextEditingController(text: e?.category ?? 'Mobile');
    _iconKey = TextEditingController(text: e?.iconKey ?? '');
    _iconFile = e?.iconFile ?? const StorageFileRef();
    _isVisible = e?.isVisible ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _iconKey.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final isNew = widget.existing == null;
      final model = SkillModel(
        id: widget.existing?.id ?? '',
        name: _name.text.trim(),
        category: _category.text.trim().isEmpty
            ? 'Mobile'
            : _category.text.trim(),
        iconKey: _iconKey.text.trim(),
        iconFile: _iconFile,
        assetPath: widget.existing?.assetPath ?? '',
        sortOrder: widget.existing?.sortOrder ?? widget.nextSortOrder,
        isVisible: _isVisible,
      );
      await widget.repo.saveSkill(model, isNew: isNew);
      if (mounted) {
        showAdminSnackBar(context, isNew ? 'Skill added.' : 'Skill updated.');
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
      title: Text(widget.existing == null ? 'Add Skill' : 'Edit Skill'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AdminTextFormField(
                  controller: _name,
                  label: 'Skill Name',
                  hintText: 'e.g. Flutter, Firebase, GetX',
                  prefixIcon: Icons.bolt_outlined,
                  isRequired: true,
                  validator: (v) =>
                      AppValidators.validateRequired(v, 'Skill Name'),
                ),
                const SizedBox(height: 14),
                AdminTextFormField(
                  controller: _category,
                  label: 'Category',
                  hintText: 'e.g. Framework, State Management, Integrations',
                  prefixIcon: Icons.category_outlined,
                ),
                const SizedBox(height: 14),
                AdminTextFormField(
                  controller: _iconKey,
                  label: 'Built-in Icon Key (Optional)',
                  hintText: 'e.g. flutter, dart, getx, bloc, razorpay',
                  prefixIcon: Icons.key_outlined,
                ),
                const SizedBox(height: 14),
                StorageImagePickerField(
                  label: 'Custom Skill Icon (ImageKit: skills/)',
                  storageFolder: 'skills',
                  value: _iconFile,
                  fallbackAssetPath: widget.existing?.assetPath,
                  isPathReferencedElsewhere: (key) =>
                      widget.repo.isMediaReferencedElsewhere(
                    key,
                    excludingSkillId: widget.existing?.id,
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

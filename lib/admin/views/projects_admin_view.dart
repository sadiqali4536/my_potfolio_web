import 'package:flutter/material.dart';
import 'package:code_way/MVVM/sections/works_section.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/admin/widgets/storage_upload_widget.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/models/project_model.dart';
import 'package:code_way/core/models/storage_file_ref.dart';
import 'package:code_way/core/repositories/projects_repository.dart';
import 'package:code_way/core/services/storage_service.dart';
import 'package:code_way/core/utils/validators.dart';

class ProjectsAdminView extends StatefulWidget {
  const ProjectsAdminView({super.key});

  @override
  State<ProjectsAdminView> createState() => _ProjectsAdminViewState();
}

class _ProjectsAdminViewState extends State<ProjectsAdminView> {
  final ProjectsRepository _repo = ProjectsRepository();
  final TextEditingController _searchController = TextEditingController();

  List<ProjectModel> _items = [];
  bool _loading = true;
  String? _error;
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Mobile App',
    'Web App',
    'Desktop App',
    'UI/UX',
    'Backend / API',
  ];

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
        _error = 'Failed to load projects: $e';
        _loading = false;
      });
    }
  }

  List<ProjectModel> get _filteredItems {
    final q = _searchController.text.trim().toLowerCase();
    return _items.where((p) {
      final matchesCategory =
          _selectedCategory == 'All' || p.category == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.shortDescription.toLowerCase().contains(q) ||
          p.technologies.any((t) => t.toLowerCase().contains(q));
      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> _toggleVisibility(ProjectModel project) async {
    try {
      await _repo.toggleVisibility(project.id, !project.isVisible);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (mounted) {
        showAdminSnackBar(
          context,
          project.isVisible ? 'Project hidden from public site.' : 'Project published.',
        );
      }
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

  Future<void> _delete(ProjectModel project) async {
    final ok = await showAdminConfirmDialog(
      context,
      title: 'Delete Project',
      message:
          'Delete "${project.title}" and clean up its unreferenced Firebase Storage images?',
    );
    if (!ok) return;

    try {
      await _repo.deleteProjectWithMedia(project);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (mounted) showAdminSnackBar(context, 'Project deleted.');
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Delete failed: $e', isError: true);
    }
  }

  Future<void> _openEditor({ProjectModel? existing}) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _ProjectEditorDialog(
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
    final filtered = _filteredItems;
    final canReorder =
        _searchController.text.trim().isEmpty && _selectedCategory == 'All';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminSectionHeader(
          title: 'Projects / Works',
          subtitle: 'Manage published and hidden projects shown in Works',
          action: ElevatedButton.icon(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('Add Project'),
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
                width: 300,
                height: 44,
                child: AdminTextField(
                  controller: _searchController,
                  hintText: 'Search by title or tech...',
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
                    value: _selectedCategory,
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
            icon: Icons.work_off_outlined,
            title: 'No projects found',
            subtitle: _items.isEmpty
                ? 'Add your first mobile or software project to showcase on your portfolio.'
                : 'Try clearing your search or category filter.',
            action: ElevatedButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add),
              label: const Text('Add Project'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final project = filtered[index];
              return AdminCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 84,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AdminColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AdminColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: project.coverImage.downloadUrl.isNotEmpty
                          ? Image.network(
                              project.coverImage.downloadUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image_not_supported),
                            )
                          : const Icon(Icons.apps, color: AdminColors.textMuted),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                project.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Chip(
                                label: Text(
                                  project.isVisible ? 'Published' : 'Hidden',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: project.isVisible
                                        ? AdminColors.success
                                        : AdminColors.warning,
                                  ),
                                ),
                                backgroundColor: (project.isVisible
                                        ? AdminColors.success
                                        : AdminColors.warning)
                                    .withValues(alpha: 0.1),
                                visualDensity: VisualDensity.compact,
                              ),
                              Chip(
                                label: Text(project.category,
                                    style: const TextStyle(fontSize: 11)),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            project.shortDescription,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AdminColors.textMuted, fontSize: 13),
                          ),
                          if (project.technologies.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: project.technologies
                                  .map((t) => Chip(
                                        label: Text(t,
                                            style:
                                                const TextStyle(fontSize: 11)),
                                        visualDensity: VisualDensity.compact,
                                      ))
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Wrap(
                      spacing: 4,
                      children: [
                        if (canReorder) ...[
                          IconButton(
                            tooltip: 'Move up',
                            onPressed:
                                index > 0 ? () => _move(index, -1) : null,
                            icon: const Icon(Icons.arrow_upward, size: 18),
                          ),
                          IconButton(
                            tooltip: 'Move down',
                            onPressed: index < filtered.length - 1
                                ? () => _move(index, 1)
                                : null,
                            icon: const Icon(Icons.arrow_downward, size: 18),
                          ),
                        ],
                        IconButton(
                          tooltip: 'Preview',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProjectDetailsPage(
                                    project: project.toLegacyMap()),
                              ),
                            );
                          },
                          icon: const Icon(Icons.open_in_new, size: 18),
                        ),
                        IconButton(
                          tooltip: project.isVisible ? 'Hide' : 'Publish',
                          onPressed: () => _toggleVisibility(project),
                          icon: Icon(
                            project.isVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit',
                          onPressed: () => _openEditor(existing: project),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          onPressed: () => _delete(project),
                          icon: const Icon(Icons.delete_outline,
                              size: 18, color: AdminColors.danger),
                        ),
                      ],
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

class _ProjectEditorDialog extends StatefulWidget {
  final ProjectModel? existing;
  final int nextSortOrder;
  final ProjectsRepository repo;

  const _ProjectEditorDialog({
    required this.existing,
    required this.nextSortOrder,
    required this.repo,
  });

  @override
  State<_ProjectEditorDialog> createState() => _ProjectEditorDialogState();
}

class _ProjectEditorDialogState extends State<_ProjectEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final String _projectFolderId;
  late final TextEditingController _title;
  late final TextEditingController _shortDesc;
  late final TextEditingController _fullDesc;
  late final TextEditingController _githubUrl;
  late final TextEditingController _playStoreUrl;
  late final TextEditingController _appStoreUrl;
  late final TextEditingController _websiteUrl;

  late String _category;
  late StorageFileRef _coverImage;
  late List<StorageFileRef> _gallery;
  late List<String> _technologies;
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

  static const List<String> _categories = [
    'Mobile App',
    'Web App',
    'Desktop App',
    'UI/UX',
    'Backend / API',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _projectFolderId = (e != null && e.id.isNotEmpty)
        ? e.id
        : 'proj_${DateTime.now().millisecondsSinceEpoch}';
    _title = TextEditingController(text: e?.title ?? '');
    _shortDesc = TextEditingController(text: e?.shortDescription ?? '');
    _fullDesc = TextEditingController(text: e?.fullDescription ?? '');
    _githubUrl = TextEditingController(text: e?.githubUrl ?? '');
    _playStoreUrl = TextEditingController(text: e?.playStoreUrl ?? '');
    _appStoreUrl = TextEditingController(text: e?.appStoreUrl ?? '');
    _websiteUrl = TextEditingController(text: e?.websiteUrl ?? '');
    _category =
        _categories.contains(e?.category) ? e!.category : 'Mobile App';
    _coverImage = e?.coverImage ?? const StorageFileRef();
    _gallery = [...(e?.gallery ?? const [])];
    _technologies = [...(e?.technologies ?? const [])];
    _features = [...(e?.features ?? const [])];
    _isVisible = e?.isVisible ?? true;
  }

  @override
  void dispose() {
    _title.dispose();
    _shortDesc.dispose();
    _fullDesc.dispose();
    _githubUrl.dispose();
    _playStoreUrl.dispose();
    _appStoreUrl.dispose();
    _websiteUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final isNew = widget.existing == null;
      final model = ProjectModel(
        id: widget.existing?.id ?? '',
        title: _title.text.trim(),
        shortDescription: _shortDesc.text.trim(),
        fullDescription: _fullDesc.text.trim(),
        category: _category,
        coverImage: _coverImage,
        technologies: _technologies,
        features: _features,
        gallery: _gallery,
        githubUrl: _githubUrl.text.trim(),
        playStoreUrl: _playStoreUrl.text.trim(),
        appStoreUrl: _appStoreUrl.text.trim(),
        websiteUrl: _websiteUrl.text.trim(),
        sortOrder: widget.existing?.sortOrder ?? widget.nextSortOrder,
        isVisible: _isVisible,
      );
      await widget.repo.saveProject(model, isNew: isNew);
      if (mounted) {
        showAdminSnackBar(context, isNew ? 'Project created.' : 'Project updated.');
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
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 820),
        child: Column(
          children: [
            AppBar(
              automaticallyImplyLeading: false,
              title: Text(
                widget.existing == null ? 'Add Project' : 'Edit Project',
              ),
              actions: [
                IconButton(
                  onPressed: _saving ? null : _cleanupUnsavedAndClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AdminResponsiveRow(
                        firstFlex: 2,
                        secondFlex: 1,
                        first: AdminTextFormField(
                          controller: _title,
                          label: 'Project Title',
                          hintText: 'e.g. Learning Management App',
                          prefixIcon: Icons.apps_outlined,
                          isRequired: true,
                          validator: (v) =>
                              AppValidators.validateRequired(v, 'Title'),
                        ),
                        second: AdminDropdownFormField<String>(
                          initialValue: _category,
                          label: 'Category',
                          prefixIcon: Icons.category_outlined,
                          isRequired: true,
                          items: _categories
                              .map((c) =>
                                  DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _category = v);
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      AdminTextFormField(
                        controller: _shortDesc,
                        label: 'Short Description (Card Summary)',
                        hintText: 'Brief overview shown on project cards...',
                        maxLines: 2,
                        isRequired: true,
                        validator: (v) => AppValidators.validateRequired(
                            v, 'Short Description'),
                      ),
                      const SizedBox(height: 16),
                      AdminTextFormField(
                        controller: _fullDesc,
                        label: 'Full Description (Project Details Page)',
                        hintText:
                            'Detailed overview of architecture, goals, and outcomes...',
                        maxLines: 4,
                        minLines: 3,
                      ),
                      const SizedBox(height: 18),
                      StorageImagePickerField(
                        label:
                            'Cover Image (ImageKit: projects/$_projectFolderId/cover/)',
                        storageFolder: 'projects/$_projectFolderId/cover',
                        value: _coverImage,
                        isPathReferencedElsewhere: (key) =>
                            widget.repo.isMediaReferencedElsewhere(
                          key,
                          excludingProjectId: widget.existing?.id,
                        ),
                        onPersist: widget.existing != null
                            ? (ref) => widget.repo.updateCoverImage(
                                widget.existing!.id, ref.toMap(includeServerTimestamp: true))
                            : null,
                        onTempUploaded: (ref) => _unsavedUploads.add(ref),
                        onChanged: (ref) => setState(() => _coverImage = ref),
                      ),
                      const SizedBox(height: 16),
                      StorageMultiGalleryManager(
                        storageFolder: 'projects/$_projectFolderId/gallery',
                        gallery: _gallery,
                        isPathReferencedElsewhere: (key) =>
                            widget.repo.isMediaReferencedElsewhere(
                          key,
                          excludingProjectId: widget.existing?.id,
                        ),
                        onPersistGallery: widget.existing != null
                            ? (list) => widget.repo.updateGallery(
                                  widget.existing!.id,
                                  list
                                      .map((g) => g.toMap(includeServerTimestamp: true))
                                      .toList(),
                                )
                            : null,
                        onTempUploaded: (ref) => _unsavedUploads.add(ref),
                        onChanged: (list) => setState(() => _gallery = list),
                      ),
                      const SizedBox(height: 18),
                      AdminStringListEditor(
                        label: 'Technologies',
                        hint: 'e.g. Flutter, Firebase, GetX',
                        items: _technologies,
                        onChanged: (v) => setState(() => _technologies = v),
                      ),
                      const SizedBox(height: 16),
                      AdminStringListEditor(
                        label: 'Key Features',
                        hint: 'Add a project feature...',
                        items: _features,
                        onChanged: (v) => setState(() => _features = v),
                      ),
                      const SizedBox(height: 20),
                      const AdminFormSectionHeader(
                        icon: Icons.link_outlined,
                        title: 'Store & Project Links',
                        subtitle:
                            'Optional external links displayed on the project detail page.',
                      ),
                      AdminResponsiveRow(
                        first: AdminTextFormField(
                          controller: _playStoreUrl,
                          label: 'Google Play Store URL',
                          hintText: 'https://play.google.com/store/...',
                          prefixIcon: Icons.shop_outlined,
                          keyboardType: TextInputType.url,
                          validator: (v) => AppValidators.validateOptionalUrl(
                              v,
                              allowMailTel: false),
                        ),
                        second: AdminTextFormField(
                          controller: _appStoreUrl,
                          label: 'Apple App Store URL',
                          hintText: 'https://apps.apple.com/...',
                          prefixIcon: Icons.phone_iphone_outlined,
                          keyboardType: TextInputType.url,
                          validator: (v) => AppValidators.validateOptionalUrl(
                              v,
                              allowMailTel: false),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AdminResponsiveRow(
                        first: AdminTextFormField(
                          controller: _githubUrl,
                          label: 'GitHub Repository URL',
                          hintText: 'https://github.com/...',
                          prefixIcon: Icons.code_outlined,
                          keyboardType: TextInputType.url,
                          validator: (v) => AppValidators.validateOptionalUrl(
                              v,
                              allowMailTel: false),
                        ),
                        second: AdminTextFormField(
                          controller: _websiteUrl,
                          label: 'Website / Live Demo URL',
                          hintText: 'https://...',
                          prefixIcon: Icons.language_outlined,
                          keyboardType: TextInputType.url,
                          validator: (v) => AppValidators.validateOptionalUrl(
                              v,
                              allowMailTel: false),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Publish on Public Portfolio'),
                        value: _isVisible,
                        onChanged: (v) => setState(() => _isVisible = v),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saving ? null : _cleanupUnsavedAndClose,
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'Saving...' : 'Save Project'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminColors.primary,
                      foregroundColor: Colors.white,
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

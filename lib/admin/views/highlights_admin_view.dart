import 'package:flutter/material.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/models/highlight_model.dart';
import 'package:code_way/core/repositories/highlights_repository.dart';
import 'package:code_way/core/utils/validators.dart';

class HighlightsAdminView extends StatefulWidget {
  const HighlightsAdminView({super.key});

  @override
  State<HighlightsAdminView> createState() => _HighlightsAdminViewState();
}

class _HighlightsAdminViewState extends State<HighlightsAdminView> {
  final HighlightsRepository _repo = HighlightsRepository();
  List<HighlightModel> _items = [];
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
        _error = 'Failed to load highlights: $e';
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

  Future<void> _toggleVisibility(HighlightModel item) async {
    try {
      await _repo.toggleVisibility(item.id, !item.isVisible);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Failed: $e', isError: true);
    }
  }

  Future<void> _delete(HighlightModel item) async {
    final ok = await showAdminConfirmDialog(
      context,
      title: 'Delete Highlight',
      message: 'Delete "${item.title}"?',
    );
    if (!ok) return;
    try {
      await _repo.delete(item.id);
      await _load();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (mounted) showAdminSnackBar(context, 'Highlight deleted.');
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Delete failed: $e', isError: true);
    }
  }

  Future<void> _openEditor({HighlightModel? existing}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _HighlightEditorDialog(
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
          title: 'Experience Highlights',
          subtitle:
              'Manage verified professional milestones (e.g., 65+ projects, 1.6 yrs, Android & iOS)',
          action: ElevatedButton.icon(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('Add Highlight'),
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
            icon: Icons.stars_outlined,
            title: 'No highlights in Firestore',
            subtitle: 'Initialize defaults from Dashboard or add a highlight.',
            action: ElevatedButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add),
              label: const Text('Add Highlight'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final h = _items[index];
              return AdminCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: h.color.withValues(alpha: 0.15),
                      child: Icon(Icons.star, color: h.color, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${h.value} — ${h.title}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            '${h.description.isNotEmpty ? "${h.description} • " : ""}${h.isVisible ? "Visible" : "Hidden"}',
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
                      onPressed: () => _toggleVisibility(h),
                      icon: Icon(
                        h.isVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openEditor(existing: h),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                    ),
                    IconButton(
                      onPressed: () => _delete(h),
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

class _HighlightEditorDialog extends StatefulWidget {
  final HighlightModel? existing;
  final int nextSortOrder;
  final HighlightsRepository repo;

  const _HighlightEditorDialog({
    required this.existing,
    required this.nextSortOrder,
    required this.repo,
  });

  @override
  State<_HighlightEditorDialog> createState() => _HighlightEditorDialogState();
}

class _HighlightEditorDialogState extends State<_HighlightEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _value;
  late final TextEditingController _title;
  late final TextEditingController _description;
  late int _colorHex;
  late bool _isVisible;
  bool _saving = false;

  static const List<MapEntry<String, int>> _colors = [
    MapEntry('Amber', 0xFFFFC107),
    MapEntry('Blue', 0xFF2196F3),
    MapEntry('Green', 0xFF4CAF50),
    MapEntry('Purple', 0xFF7C3AED),
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _value = TextEditingController(text: e?.value ?? '');
    _title = TextEditingController(text: e?.title ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _colorHex = e?.colorHex ?? 0xFF2196F3;
    _isVisible = e?.isVisible ?? true;
  }

  @override
  void dispose() {
    _value.dispose();
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final isNew = widget.existing == null;
      final model = HighlightModel(
        id: widget.existing?.id ?? '',
        value: _value.text.trim(),
        title: _title.text.trim(),
        description: _description.text.trim(),
        colorHex: _colorHex,
        sortOrder: widget.existing?.sortOrder ?? widget.nextSortOrder,
        isVisible: _isVisible,
      );
      await widget.repo.saveHighlight(model, isNew: isNew);
      if (mounted) {
        showAdminSnackBar(
            context, isNew ? 'Highlight added.' : 'Highlight updated.');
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
      title: Text(widget.existing == null ? 'Add Highlight' : 'Edit Highlight'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminTextFormField(
                controller: _value,
                label: 'Highlight Metric / Value',
                hintText: 'e.g. 65+, 1.6 yrs, Android & iOS',
                prefixIcon: Icons.workspace_premium_outlined,
                isRequired: true,
                validator: (v) => AppValidators.validateRequired(v, 'Value'),
              ),
              const SizedBox(height: 14),
              AdminTextFormField(
                controller: _title,
                label: 'Highlight Title',
                hintText: 'e.g. Mobile App Contributions',
                prefixIcon: Icons.title_outlined,
                isRequired: true,
                validator: (v) => AppValidators.validateRequired(v, 'Title'),
              ),
              const SizedBox(height: 14),
              AdminTextFormField(
                controller: _description,
                label: 'Description (Optional)',
                hintText: 'Brief supporting note...',
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: _colors
                    .map((c) => ChoiceChip(
                          label: Text(c.key),
                          selected: _colorHex == c.value,
                          avatar: CircleAvatar(backgroundColor: Color(c.value)),
                          onSelected: (_) => setState(() => _colorHex = c.value),
                        ))
                    .toList(),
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
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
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

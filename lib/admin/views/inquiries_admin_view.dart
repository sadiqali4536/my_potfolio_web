import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/core/models/inquiry_model.dart';
import 'package:code_way/core/repositories/inquiries_repository.dart';
import 'package:code_way/core/utils/validators.dart';

class InquiriesAdminView extends StatefulWidget {
  final VoidCallback? onInquiriesChanged;

  const InquiriesAdminView({super.key, this.onInquiriesChanged});

  @override
  State<InquiriesAdminView> createState() => _InquiriesAdminViewState();
}

enum _InquiryFilter { all, unread, replied }

class _InquiriesAdminViewState extends State<InquiriesAdminView> {
  final InquiriesRepository _repo = InquiriesRepository();
  final _searchCtrl = TextEditingController();

  List<InquiryModel> _items = [];
  DocumentSnapshot<Map<String, dynamic>>? _lastDoc;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  bool _descending = true;
  _InquiryFilter _filter = _InquiryFilter.all;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFirstPage();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _loading = true;
      _error = null;
      _lastDoc = null;
      _hasMore = false;
    });
    try {
      final page = await _repo.fetchInquiriesPage(
        descending: _descending,
        pageSize: 25,
      );
      if (!mounted) return;
      setState(() {
        _items = page.items;
        _lastDoc = page.lastDocument;
        _hasMore = page.hasMore;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load inquiries: $e';
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _lastDoc == null) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _repo.fetchInquiriesPage(
        descending: _descending,
        pageSize: 25,
        startAfter: _lastDoc,
      );
      if (!mounted) return;
      setState(() {
        _items = [..._items, ...page.items];
        _lastDoc = page.lastDocument;
        _hasMore = page.hasMore;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
      showAdminSnackBar(context, 'Load more failed: $e', isError: true);
    }
  }

  Future<void> _toggleRead(InquiryModel item) async {
    try {
      await _repo.markRead(item.id, !item.isRead);
      await _loadFirstPage();
      widget.onInquiriesChanged?.call();
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Failed to update status: $e', isError: true);
      }
    }
  }

  Future<void> _toggleReplied(InquiryModel item) async {
    try {
      await _repo.markReplied(item.id, !item.isReplied);
      await _loadFirstPage();
      widget.onInquiriesChanged?.call();
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Failed to update reply status: $e', isError: true);
      }
    }
  }

  Future<void> _replyViaGmail(InquiryModel item) async {
    final visitorEmail = item.email.trim();
    if (!AppValidators.isValidEmail(visitorEmail)) {
      if (mounted) {
        showAdminSnackBar(
          context,
          'Cannot open Gmail: visitor email is missing or invalid.',
          isError: true,
        );
      }
      return;
    }

    final visitorName =
        item.name.trim().isNotEmpty ? item.name.trim() : 'there';
    final subject = 'Portfolio Inquiry';

    final gmailUrl = Uri.https(
      'mail.google.com',
      '/mail/',
      {
        'view': 'cm',
        'fs': '1',
        'to': visitorEmail,
        'su': 'Re: $subject',
        'body': 'Hello $visitorName,\n\n',
      },
    );

    try {
      final launched = await launchUrl(
        gmailUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        showAdminSnackBar(
          context,
          'Unable to open Gmail in browser.',
          isError: true,
        );
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(
          context,
          'Unable to open Gmail: $e',
          isError: true,
        );
      }
    }
  }

  Future<void> _deleteInquiry(InquiryModel item) async {
    final ok = await showAdminConfirmDialog(
      context,
      title: 'Delete Inquiry',
      message: 'Delete inquiry from "${item.name}" (${item.email})?',
    );
    if (!ok) return;
    try {
      await _repo.deleteInquiry(item.id);
      await _loadFirstPage();
      widget.onInquiriesChanged?.call();
      if (mounted) showAdminSnackBar(context, 'Inquiry deleted.');
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Delete failed: $e', isError: true);
      }
    }
  }

  Future<void> _openDetail(InquiryModel item) async {
    if (!item.isRead) {
      try {
        await _repo.markRead(item.id, true);
        widget.onInquiriesChanged?.call();
      } catch (_) {}
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Inquiry from ${item.name}'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _DetailRow(label: 'Email', value: item.email),
                _DetailRow(
                  label: 'Submitted',
                  value: _formatDate(item.createdAt),
                ),
                _DetailRow(
                  label: 'Status',
                  value: item.isReplied
                      ? 'Replied'
                      : (item.isRead ? 'Read' : 'Unread'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Project / Message Details',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AdminColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AdminColors.border),
                  ),
                  child: SelectableText(
                    item.project,
                    style: const TextStyle(height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          OutlinedButton.icon(
            onPressed: () => _replyViaGmail(item),
            icon: const Icon(Icons.mail_outline),
            label: const Text('Reply via Gmail'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              await _toggleReplied(item);
            },
            icon: Icon(
              item.isReplied ? Icons.undo : Icons.mark_email_read_outlined,
            ),
            label: Text(
              item.isReplied ? 'Unmark Replied' : 'Mark as Replied',
            ),
          ),
        ],
      ),
    );
    await _loadFirstPage();
  }

  List<InquiryModel> get _filteredItems {
    final query = _searchCtrl.text.trim().toLowerCase();
    return _items.where((item) {
      if (_filter == _InquiryFilter.unread && item.isRead) return false;
      if (_filter == _InquiryFilter.replied && !item.isReplied) return false;
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          item.email.toLowerCase().contains(query) ||
          item.project.toLowerCase().contains(query);
    }).toList();
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Pending timestamp';
    final local = dt.toLocal();
    final mm = local.month.toString().padLeft(2, '0');
    final dd = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$mm-$dd $hh:$min';
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;
    final unreadCount = _items.where((i) => !i.isRead).length;
    final repliedCount = _items.where((i) => i.isReplied).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminSectionHeader(
          title: 'Contact Inquiries',
          subtitle:
              'Messages submitted from the public contact form are stored securely in Firestore.',
          action: OutlinedButton.icon(
            onPressed: _loadFirstPage,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
        ),
        const SizedBox(height: 16),
        AdminCard(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 300,
                child: AdminTextField(
                  controller: _searchCtrl,
                  hintText: 'Search by name, email, or message...',
                  prefixIcon: Icons.search,
                  isSearch: true,
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              ChoiceChip(
                label: Text('All (${_items.length})'),
                selected: _filter == _InquiryFilter.all,
                onSelected: (_) => setState(() => _filter = _InquiryFilter.all),
              ),
              ChoiceChip(
                label: Text('Unread ($unreadCount)'),
                selected: _filter == _InquiryFilter.unread,
                onSelected: (_) =>
                    setState(() => _filter = _InquiryFilter.unread),
              ),
              ChoiceChip(
                label: Text('Replied ($repliedCount)'),
                selected: _filter == _InquiryFilter.replied,
                onSelected: (_) =>
                    setState(() => _filter = _InquiryFilter.replied),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() => _descending = !_descending);
                  _loadFirstPage();
                },
                icon: Icon(
                  _descending ? Icons.arrow_downward : Icons.arrow_upward,
                  size: 16,
                ),
                label: Text(_descending ? 'Newest First' : 'Oldest First'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_loading)
          const AdminLoadingState(message: 'Loading inquiries...')
        else if (_error != null)
          AdminErrorState(message: _error!, onRetry: _loadFirstPage)
        else if (filtered.isEmpty)
          const AdminEmptyState(
            icon: Icons.inbox_outlined,
            title: 'No matching inquiries',
            subtitle:
                'Visitor submissions from the Contact section will appear here.',
          )
        else ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = filtered[index];
              return AdminCard(
                padding: const EdgeInsets.all(16),
                child: InkWell(
                  onTap: () => _openDetail(item),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            item.isRead
                                ? Icons.drafts_outlined
                                : Icons.mark_email_unread_outlined,
                            color: item.isRead
                                ? AdminColors.textMuted
                                : AdminColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: item.isRead
                                        ? FontWeight.w500
                                        : FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${item.email}  •  ${_formatDate(item.createdAt)}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AdminColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!item.isRead)
                            _StatusChip(
                              label: 'UNREAD',
                              color: AdminColors.primary,
                            ),
                          if (item.isReplied) ...[
                            const SizedBox(width: 6),
                            _StatusChip(
                              label: 'REPLIED',
                              color: AdminColors.success,
                            ),
                          ],
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Delete Inquiry',
                            onPressed: () => _deleteInquiry(item),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AdminColors.danger,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.project,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AdminColors.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _InquiryActionButton(
                            icon: item.isRead
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            label: item.isRead
                                ? 'Mark as Unread'
                                : 'Mark as Read',
                            color: item.isRead
                                ? AdminColors.textMuted
                                : AdminColors.primary,
                            onPressed: () => _toggleRead(item),
                          ),
                          _InquiryActionButton(
                            icon: item.isReplied
                                ? Icons.mark_chat_read_outlined
                                : Icons.reply_rounded,
                            label: item.isReplied
                                ? 'Unmark Replied'
                                : 'Mark as Replied',
                            color: item.isReplied
                                ? AdminColors.success
                                : AdminColors.textPrimary,
                            onPressed: () => _toggleReplied(item),
                          ),
                          _InquiryActionButton(
                            icon: Icons.mail_outline_rounded,
                            label: 'Reply via Gmail',
                            color: AdminColors.primary,
                            onPressed: () => _replyViaGmail(item),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (_hasMore) ...[
            const SizedBox(height: 16),
            Center(
              child: OutlinedButton(
                onPressed: _loadingMore ? null : _loadMore,
                child: Text(_loadingMore ? 'Loading...' : 'Load More'),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _InquiryActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _InquiryActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17, color: color),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: AdminFormTheme.inputBg,
        side: const BorderSide(color: AdminFormTheme.inputBorder),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AdminColors.textMuted,
              ),
            ),
          ),
          Expanded(child: SelectableText(value)),
        ],
      ),
    );
  }
}

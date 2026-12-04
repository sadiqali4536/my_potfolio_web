import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:code_way/MVVM/model/mydata.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/models/storage_file_ref.dart';
import 'package:code_way/core/services/storage_service.dart';

class StorageImagePickerField extends StatefulWidget {
  final String label;
  final String storageFolder;
  final StorageFileRef value;
  final String? fallbackAssetPath;
  final ValueChanged<StorageFileRef> onChanged;
  final Future<void> Function(StorageFileRef updated)? onPersist;
  final ValueChanged<StorageFileRef>? onTempUploaded;
  final Future<bool> Function(String referenceKey)? isPathReferencedElsewhere;

  const StorageImagePickerField({
    super.key,
    required this.label,
    required this.storageFolder,
    required this.value,
    this.fallbackAssetPath,
    required this.onChanged,
    this.onPersist,
    this.onTempUploaded,
    this.isPathReferencedElsewhere,
  });

  @override
  State<StorageImagePickerField> createState() =>
      _StorageImagePickerFieldState();
}

class _StorageImagePickerFieldState extends State<StorageImagePickerField> {
  final StorageService _storage = StorageService();
  bool _busy = false;
  bool _deleting = false;
  double _progress = 0;

  Future<void> _pickAndUpload() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'gif'],
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) {
      if (mounted) {
        showAdminSnackBar(
          context,
          'Unable to read selected file bytes.',
          isError: true,
        );
      }
      return;
    }

    final oldRef = widget.value;
    setState(() {
      _busy = true;
      _deleting = false;
      _progress = 0.05;
    });

    try {
      final result = await _storage.replaceMediaFlow(
        oldRef: oldRef,
        folder: widget.storageFolder,
        fileName: picked.name,
        bytes: bytes,
        allowPdf: false,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        persistToFirestore: widget.onPersist != null
            ? (newRef) async {
                await widget.onPersist!(newRef);
                await PortfolioController.instance
                    .loadPublicPortfolio(forceRefresh: true);
              }
            : null,
        isReferencedElsewhere: widget.isPathReferencedElsewhere,
      );

      widget.onChanged(result.newRef);
      if (widget.onPersist == null) {
        widget.onTempUploaded?.call(result.newRef);
      }

      if (mounted) {
        if (result.oldCleanupWarning != null) {
          showAdminSnackBar(context, result.oldCleanupWarning!, isError: true);
        } else {
          showAdminSnackBar(
            context,
            oldRef.isNotEmpty
                ? 'Image replaced in ImageKit and saved to Firestore.'
                : 'Image uploaded to ImageKit.',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Upload failed: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = 0;
        });
      }
    }
  }

  Future<void> _removeImage() async {
    final oldRef = widget.value;
    if (oldRef.isEmpty) return;

    setState(() {
      _busy = true;
      _deleting = true;
    });

    try {
      await _storage.deleteMediaFlow(
        oldRef: oldRef,
        isReferencedElsewhere: widget.isPathReferencedElsewhere,
        persistRemovalToFirestore: widget.onPersist != null
            ? () async {
                await widget.onPersist!(const StorageFileRef());
                await PortfolioController.instance
                    .loadPublicPortfolio(forceRefresh: true);
              }
            : null,
      );

      widget.onChanged(const StorageFileRef());
      if (mounted) {
        showAdminSnackBar(context, 'Image deleted from ImageKit.');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Delete failed: $e'),
            backgroundColor: AdminColors.danger,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _removeImage,
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _deleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasRemote = widget.value.downloadUrl.isNotEmpty;
    final hasFallback =
        !hasRemote && (widget.fallbackAssetPath ?? '').isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminFormTheme.inputBg,
        borderRadius: BorderRadius.circular(AdminFormTheme.borderRadius),
        border: Border.all(color: AdminFormTheme.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: AdminFormTheme.labelColor,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AdminFormTheme.inputBorder),
                ),
                clipBehavior: Clip.antiAlias,
                child: hasRemote
                    ? Image.network(
                        widget.value.downloadUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.asset(
                          'assets/images/default_placeholder.jpg',
                          fit: BoxFit.cover,
                        ),
                      )
                    : hasFallback
                        ? Image.asset(
                            widget.fallbackAssetPath!,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            'assets/images/default_placeholder.jpg',
                            fit: BoxFit.cover,
                          ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasRemote)
                      Text(
                        widget.value.fileName.isNotEmpty
                            ? widget.value.fileName
                            : 'Hosted on ImageKit',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      )
                    else
                      Text(
                        hasFallback
                            ? 'Using local default asset'
                            : 'No image uploaded yet',
                        style: const TextStyle(
                            color: AdminColors.textMuted, fontSize: 13),
                      ),
                    if (widget.value.imageKitFileId.isNotEmpty)
                      Text(
                        'ID: ${widget.value.imageKitFileId}',
                        style: const TextStyle(
                            fontSize: 11, color: AdminColors.textMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (widget.value.storagePath.isNotEmpty)
                      Text(
                        widget.value.storagePath,
                        style: const TextStyle(
                            fontSize: 11, color: AdminColors.textMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _busy ? null : _pickAndUpload,
                          icon: Icon(
                            hasRemote ? Icons.swap_horiz : Icons.upload_file,
                            size: 16,
                          ),
                          label: Text(hasRemote ? 'Replace' : 'Upload Image'),
                        ),
                        if (hasRemote && !_busy)
                          TextButton.icon(
                            onPressed: _removeImage,
                            icon: const Icon(Icons.delete_outline,
                                size: 16, color: AdminColors.danger),
                            label: const Text('Remove',
                                style: TextStyle(color: AdminColors.danger)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_busy) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
                value: (!_deleting && _progress > 0) ? _progress : null),
            const SizedBox(height: 4),
            Text(
              _deleting
                  ? 'Deleting image from ImageKit...'
                  : 'Uploading to ImageKit... ${(_progress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 12, color: AdminColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class StoragePdfPickerField extends StatefulWidget {
  final String label;
  final String storageFolder;
  final StorageFileRef value;
  final ValueChanged<StorageFileRef> onChanged;
  final Future<void> Function(StorageFileRef updated)? onPersist;

  const StoragePdfPickerField({
    super.key,
    required this.label,
    required this.storageFolder,
    required this.value,
    required this.onChanged,
    this.onPersist,
  });

  @override
  State<StoragePdfPickerField> createState() => _StoragePdfPickerFieldState();
}

class _StoragePdfPickerFieldState extends State<StoragePdfPickerField> {
  final StorageService _storage = StorageService();
  bool _busy = false;
  bool _deleting = false;
  double _progress = 0;

  Future<void> _pickAndUpload() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) return;

    final oldRef = widget.value;
    setState(() {
      _busy = true;
      _deleting = false;
      _progress = 0.05;
    });

    try {
      final result = await _storage.replaceMediaFlow(
        oldRef: oldRef,
        folder: widget.storageFolder,
        fileName: picked.name,
        bytes: bytes,
        allowPdf: true,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        persistToFirestore: widget.onPersist != null
            ? (newRef) async {
                await widget.onPersist!(newRef);
                await PortfolioController.instance
                    .loadPublicPortfolio(forceRefresh: true);
              }
            : null,
      );

      widget.onChanged(result.newRef);
      if (mounted) {
        if (result.oldCleanupWarning != null) {
          showAdminSnackBar(context, result.oldCleanupWarning!, isError: true);
        } else {
          showAdminSnackBar(context, 'Resume PDF uploaded to ImageKit.');
        }
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'PDF upload failed: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = 0;
        });
      }
    }
  }

  Future<void> _removePdf() async {
    final oldRef = widget.value;
    if (oldRef.isEmpty) return;
    setState(() {
      _busy = true;
      _deleting = true;
    });

    try {
      await _storage.deleteMediaFlow(
        oldRef: oldRef,
        persistRemovalToFirestore: widget.onPersist != null
            ? () async {
                await widget.onPersist!(const StorageFileRef());
                await PortfolioController.instance
                    .loadPublicPortfolio(forceRefresh: true);
              }
            : null,
      );
      widget.onChanged(const StorageFileRef());
      if (mounted) {
        showAdminSnackBar(context, 'Resume PDF removed from ImageKit.');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Delete failed: $e'),
            backgroundColor: AdminColors.danger,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _removePdf,
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _deleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = widget.value.downloadUrl.isNotEmpty;
    final sizeKb = (widget.value.fileSize / 1024).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminFormTheme.inputBg,
        borderRadius: BorderRadius.circular(AdminFormTheme.borderRadius),
        border: Border.all(color: AdminFormTheme.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: AdminFormTheme.labelColor,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.picture_as_pdf,
                  size: 36, color: AdminColors.danger),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasFile
                          ? (widget.value.fileName.isNotEmpty
                              ? widget.value.fileName
                              : 'Resume.pdf')
                          : 'No PDF uploaded to ImageKit',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hasFile && widget.value.fileSize > 0)
                      Text(
                        '$sizeKb KB • ${widget.value.imageKitFileId.isNotEmpty ? 'ID: ${widget.value.imageKitFileId}' : widget.value.storagePath}',
                        style: const TextStyle(
                            fontSize: 11, color: AdminColors.textMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: _busy ? null : _pickAndUpload,
                icon: Icon(hasFile ? Icons.swap_horiz : Icons.upload_file,
                    size: 16),
                label: Text(hasFile ? 'Replace PDF' : 'Upload PDF'),
              ),
              if (hasFile)
                OutlinedButton.icon(
                  onPressed: () => Mydata.launchUrlLink(widget.value.downloadUrl),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('Preview / Download'),
                ),
              if (hasFile && !_busy)
                TextButton.icon(
                  onPressed: _removePdf,
                  icon: const Icon(Icons.delete_outline,
                      size: 16, color: AdminColors.danger),
                  label: const Text('Remove',
                      style: TextStyle(color: AdminColors.danger)),
                ),
            ],
          ),
          if (_busy) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
                value: (!_deleting && _progress > 0) ? _progress : null),
          ],
        ],
      ),
    );
  }
}

class StorageMultiGalleryManager extends StatefulWidget {
  final String storageFolder;
  final List<StorageFileRef> gallery;
  final ValueChanged<List<StorageFileRef>> onChanged;
  final Future<void> Function(List<StorageFileRef> updated)? onPersistGallery;
  final ValueChanged<StorageFileRef>? onTempUploaded;
  final Future<bool> Function(String referenceKey)? isPathReferencedElsewhere;

  const StorageMultiGalleryManager({
    super.key,
    required this.storageFolder,
    required this.gallery,
    required this.onChanged,
    this.onPersistGallery,
    this.onTempUploaded,
    this.isPathReferencedElsewhere,
  });

  @override
  State<StorageMultiGalleryManager> createState() =>
      _StorageMultiGalleryManagerState();
}

class _StorageMultiGalleryManagerState
    extends State<StorageMultiGalleryManager> {
  final StorageService _storage = StorageService();
  bool _busy = false;
  double _progress = 0;

  Future<bool> _isReferencedInGalleryOrElsewhere(
    String referenceKey, {
    int? excludingIndex,
  }) async {
    if (referenceKey.isEmpty) return false;
    for (int i = 0; i < widget.gallery.length; i++) {
      if (i == excludingIndex) continue;
      if (widget.gallery[i].referenceKey == referenceKey) return true;
    }
    if (widget.isPathReferencedElsewhere != null) {
      return await widget.isPathReferencedElsewhere!(referenceKey);
    }
    return false;
  }

  Future<void> _uploadMultiple() async {
    final pickedFiles = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'gif'],
    );
    if (pickedFiles.isEmpty) return;

    setState(() {
      _busy = true;
      _progress = 0.05;
    });

    final uploaded = <StorageFileRef>[];
    try {
      for (int i = 0; i < pickedFiles.length; i++) {
        final f = pickedFiles[i];
        final bytes = await f.readAsBytes();
        if (bytes.isEmpty) continue;
        final ref = await _storage.uploadImage(
          folder: widget.storageFolder,
          fileName: f.name,
          bytes: bytes,
          onProgress: (p) {
            if (mounted) {
              setState(() {
                _progress = (i + p) / pickedFiles.length;
              });
            }
          },
        );
        uploaded.add(ref);
      }

      if (uploaded.isEmpty) return;

      final updatedList = [...widget.gallery, ...uploaded];
      if (widget.onPersistGallery != null) {
        try {
          await widget.onPersistGallery!(updatedList);
          await PortfolioController.instance
              .loadPublicPortfolio(forceRefresh: true);
        } catch (e) {
          for (final u in uploaded) {
            try {
              await _storage.deleteMedia(u);
            } catch (cleanupErr) {
              await _storage.recordCleanupFailure(u, cleanupErr.toString());
            }
          }
          rethrow;
        }
      } else {
        for (final u in uploaded) {
          widget.onTempUploaded?.call(u);
        }
      }

      widget.onChanged(updatedList);
      if (mounted) {
        showAdminSnackBar(
            context, 'Uploaded ${uploaded.length} screenshot(s) to ImageKit.');
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Gallery upload failed: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _replaceAt(int index) async {
    final f = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'gif'],
    );
    if (f == null) return;
    final bytes = await f.readAsBytes();
    if (bytes.isEmpty) return;

    final oldRef = widget.gallery[index];
    setState(() {
      _busy = true;
      _progress = 0.05;
    });
    try {
      final result = await _storage.replaceMediaFlow(
        oldRef: oldRef,
        folder: widget.storageFolder,
        fileName: f.name,
        bytes: bytes,
        allowPdf: false,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        persistToFirestore: widget.onPersistGallery != null
            ? (newRef) async {
                final updated = [...widget.gallery];
                updated[index] = newRef;
                await widget.onPersistGallery!(updated);
                await PortfolioController.instance
                    .loadPublicPortfolio(forceRefresh: true);
              }
            : null,
        isReferencedElsewhere: (key) =>
            _isReferencedInGalleryOrElsewhere(key, excludingIndex: index),
      );

      final updated = [...widget.gallery];
      updated[index] = result.newRef;
      widget.onChanged(updated);
      if (widget.onPersistGallery == null) {
        widget.onTempUploaded?.call(result.newRef);
      }

      if (mounted) {
        if (result.oldCleanupWarning != null) {
          showAdminSnackBar(context, result.oldCleanupWarning!, isError: true);
        } else {
          showAdminSnackBar(context, 'Screenshot replaced in ImageKit.');
        }
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Replace failed: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeAt(int index) async {
    final removed = widget.gallery[index];
    final updated = [...widget.gallery]..removeAt(index);

    setState(() => _busy = true);
    try {
      await _storage.deleteMediaFlow(
        oldRef: removed,
        isReferencedElsewhere: (key) =>
            _isReferencedInGalleryOrElsewhere(key, excludingIndex: index),
        persistRemovalToFirestore: widget.onPersistGallery != null
            ? () async {
                await widget.onPersistGallery!(updated);
                await PortfolioController.instance
                    .loadPublicPortfolio(forceRefresh: true);
              }
            : null,
      );

      widget.onChanged(updated);
      if (mounted) {
        showAdminSnackBar(context, 'Screenshot deleted from ImageKit.');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Delete failed: $e'),
            backgroundColor: AdminColors.danger,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _removeAt(index),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _move(int index, int delta) async {
    final target = index + delta;
    if (target < 0 || target >= widget.gallery.length) return;
    final updated = [...widget.gallery];
    final item = updated.removeAt(index);
    updated.insert(target, item);
    widget.onChanged(updated);
    if (widget.onPersistGallery != null) {
      try {
        await widget.onPersistGallery!(updated);
      } catch (e) {
        if (mounted) {
          showAdminSnackBar(context, 'Failed to save gallery order: $e',
              isError: true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminFormTheme.inputBg,
        borderRadius: BorderRadius.circular(AdminFormTheme.borderRadius),
        border: Border.all(color: AdminFormTheme.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Screenshot Gallery (ImageKit)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                    color: AdminFormTheme.labelColor,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _busy ? null : _uploadMultiple,
                icon: const Icon(Icons.add_photo_alternate, size: 16),
                label: const Text('Upload Screenshots'),
              ),
            ],
          ),
          if (_busy) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(value: _progress > 0 ? _progress : null),
          ],
          const SizedBox(height: 12),
          if (widget.gallery.isEmpty)
            const Text(
              'No gallery screenshots uploaded.',
              style: TextStyle(color: AdminColors.textMuted, fontSize: 13),
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (int i = 0; i < widget.gallery.length; i++)
                  Container(
                    width: 146,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AdminFormTheme.inputBorder),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 84,
                          width: double.infinity,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(
                              widget.gallery[i].downloadUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Image.asset(
                                'assets/images/default_placeholder.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              tooltip: 'Move left',
                              visualDensity: VisualDensity.compact,
                              onPressed: _busy || i == 0
                                  ? null
                                  : () => _move(i, -1),
                              icon: const Icon(Icons.arrow_back, size: 16),
                            ),
                            IconButton(
                              tooltip: 'Replace',
                              visualDensity: VisualDensity.compact,
                              onPressed: _busy ? null : () => _replaceAt(i),
                              icon: const Icon(Icons.swap_horiz, size: 16),
                            ),
                            IconButton(
                              tooltip: 'Move right',
                              visualDensity: VisualDensity.compact,
                              onPressed:
                                  _busy || i >= widget.gallery.length - 1
                                      ? null
                                      : () => _move(i, 1),
                              icon: const Icon(Icons.arrow_forward, size: 16),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              visualDensity: VisualDensity.compact,
                              onPressed: _busy ? null : () => _removeAt(i),
                              icon: const Icon(Icons.delete_outline,
                                  size: 16, color: AdminColors.danger),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

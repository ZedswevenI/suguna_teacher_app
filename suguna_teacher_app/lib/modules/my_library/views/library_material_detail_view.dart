import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:intl/intl.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';
import '../../../core/models/library_material_model.dart';
import '../../../core/services/library_service.dart';

class LibraryMaterialDetailView extends StatefulWidget {
  final LibraryMaterialModel material;

  const LibraryMaterialDetailView({super.key, required this.material});

  @override
  State<LibraryMaterialDetailView> createState() =>
      _LibraryMaterialDetailViewState();
}

class _LibraryMaterialDetailViewState extends State<LibraryMaterialDetailView> {
  final LibraryService _libraryService = LibraryService();

  bool _isDownloading = false;
  String? _downloadingUrl;

  Future<void> _openPdf(String url) async {
    if (_isDownloading) return;
    setState(() {
      _isDownloading = true;
      _downloadingUrl = url;
    });
    try {
      final bytes = await _libraryService.downloadFileBytes(fileUrl: url);
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _downloadingUrl = null;
      });
      _showPdfViewer(bytes);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _downloadingUrl = null;
      });
      AppSnackbar.show('Download failed: $e', type: SnackType.error);
    }
  }

  void _showPdfViewer(Uint8List bytes) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _PdfViewerScreen(
          title: widget.material.title,
          pdfBytes: bytes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final material = widget.material;
    final fromDate = material.availableFrom > 0
        ? DateFormat('dd MMM yyyy').format(
            DateTime.fromMillisecondsSinceEpoch(material.availableFrom))
        : '—';
    final untilDate = material.availableUntil > 0
        ? DateFormat('dd MMM yyyy').format(
            DateTime.fromMillisecondsSinceEpoch(material.availableUntil))
        : '—';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Material Detail',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textWhite,
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Title + status ──────────────────────────────────────────────
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppText(
                          material.title,
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _statusBadge(material.status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AppText(
                    material.description,
                    style: AppTextStyle.bodyMedium,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Info ────────────────────────────────────────────────────────
            _card(
              child: Column(
                children: [
                  if (material.subjectName.isNotEmpty)
                    _infoRow(Icons.book_outlined, 'Subject',
                        material.subjectName),
                  if (material.classNo > 0)
                    _infoRow(Icons.class_outlined, 'Class',
                        'Class ${material.classNo}'),
                  if (material.batchIds.isNotEmpty)
                    _infoRow(Icons.group_outlined, 'Batches',
                        material.batchIds.join(', ')),
                  _infoRow(
                      Icons.calendar_today_outlined, 'Available', '$fromDate → $untilDate'),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Attachments ─────────────────────────────────────────────────
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    'Attachments',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                  const SizedBox(height: 12),
                  if (material.attachments.isEmpty)
                    AppText(
                      'No attachments',
                      style: AppTextStyle.bodySmall,
                      color: AppColors.textSecondary,
                    )
                  else
                    ...material.attachments.asMap().entries.map(
                          (entry) => _attachmentTile(
                              entry.key + 1, entry.value.url),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _attachmentTile(int index, String url) {
    final isThisDownloading = _isDownloading && _downloadingUrl == url;
    final fileName = url.split('/').last.split('?').first;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.picture_as_pdf, color: Colors.red, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: AppText(
              fileName.isNotEmpty ? fileName : 'File $index',
              style: AppTextStyle.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          isThisDownloading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : GestureDetector(
                  onTap: () => _openPdf(url),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const AppText(
                      'View',
                      style: AppTextStyle.bodySmall,
                      color: AppColors.textWhite,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          AppText(
            '$label: ',
            style: AppTextStyle.bodySmall,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
          Expanded(
            child: AppText(
              value,
              style: AppTextStyle.bodySmall,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    final isActive = status.toLowerCase() == 'active';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (isActive ? AppColors.success : AppColors.textSecondary)
            .withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AppText(
        status,
        style: AppTextStyle.bodySmall,
        color: isActive ? AppColors.success : AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// ── Inline PDF Viewer Screen ────────────────────────────────────────────────
class _PdfViewerScreen extends StatefulWidget {
  final String title;
  final Uint8List pdfBytes;

  const _PdfViewerScreen({required this.title, required this.pdfBytes});

  @override
  State<_PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<_PdfViewerScreen> {
  int _totalPages = 0;
  int _currentPage = 0;
  bool _isReady = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textWhite,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
        actions: [
          if (_isReady)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Text(
                  '${_currentPage + 1} / $_totalPages',
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          PDFView(
            pdfData: widget.pdfBytes,
            enableSwipe: true,
            swipeHorizontal: false,
            autoSpacing: true,
            pageFling: true,
            onRender: (pages) {
              setState(() {
                _totalPages = pages ?? 0;
                _isReady = true;
              });
            },
            onPageChanged: (page, total) {
              setState(() {
                _currentPage = page ?? 0;
              });
            },
          ),
          if (!_isReady)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

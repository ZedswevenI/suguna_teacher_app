import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/core/widgets/download_dialog.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';
import '../../../core/models/task_model.dart';
import '../tasks_controller.dart';

class TaskDetailView extends StatefulWidget {
  final Task task;

  const TaskDetailView({super.key, required this.task});

  @override
  State<TaskDetailView> createState() => _TaskDetailViewState();
}

class _TaskDetailViewState extends State<TaskDetailView> {
  Future<void> _openPdf(String url) async {
    final fileName = url.split('/').last.split('?').first;
    try {
      final bytes = await showDownloadDialog(
        context: context,
        fileUrl: url,
        fileName: fileName,
      );
      if (bytes == null || !mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _PdfViewerScreen(
            title: widget.task.title,
            pdfBytes: bytes,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.show('Download failed: $e', type: SnackType.error);
    }
  }

  Task get _currentTask {
    final controller = Get.find<TasksController>();
    final index = controller.tasks.indexWhere((t) => t.taskId == widget.task.taskId);
    return index != -1 ? controller.tasks[index] : widget.task;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Task Detail',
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
      body: Obx(() {
        final task = _currentTask;
        final assignedDate = DateFormat('dd MMM yyyy').format(task.createdAt);
        final dueDate = DateFormat('dd MMM yyyy').format(task.dueDate);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Title + Status ──────────────────────────────────────────
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppText(
                            task.title,
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _statusBadge(task.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AppText(
                      task.description,
                      style: AppTextStyle.bodyMedium,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Info ────────────────────────────────────────────────────
              _card(
                child: Column(
                  children: [
                    if (task.staffName != null && task.staffName!.isNotEmpty)
                      _infoRow(Icons.person_outlined, 'Assigned To',
                          task.staffName!),
                    _infoRow(
                        Icons.calendar_today_outlined, 'Assigned Date', assignedDate),
                    _infoRow(
                        Icons.event_outlined, 'Due Date', dueDate),
                    if (task.remarks != null && task.remarks!.isNotEmpty)
                      _infoRow(Icons.notes_outlined, 'Remarks', task.remarks!),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Attachments ─────────────────────────────────────────────
              if (task.attachments.isNotEmpty)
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
                      ...task.attachments.asMap().entries.map(
                            (entry) => _attachmentTile(
                            entry.key + 1, entry.value.url),
                      ),
                    ],
                  ),
                ),
              if (task.attachments.isNotEmpty) const SizedBox(height: 12),

              // ── Action Buttons ──────────────────────────────────────────
              _buildActionButtons(task),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildActionButtons(Task task) {
    final controller = Get.find<TasksController>();

    return Obx(() {
      final isTaskLoading = controller.loadingTaskIds.contains(task.taskId);

      if (task.status == TaskStatus.pending) {
        return _actionButton(
          label: 'Mark in Progress',
          color: Colors.blue,
          isLoading: isTaskLoading,
          onTap: () => controller.markInProgress(task.taskId),
        );
      }

      if (task.status == TaskStatus.inProgress) {
        return _actionButton(
          label: 'Mark as Complete',
          color: Colors.green,
          isLoading: isTaskLoading,
          onTap: () => _showUpdateStatusSheet(
            task,
            controller,
            targetStatus: 'COMPLETED',
            title: 'Mark as Complete',
            buttonLabel: 'Submit',
            buttonColor: Colors.green,
          ),
        );
      }

      if (task.status == TaskStatus.delayed) {
        return _actionButton(
          label: 'Submit Delay Reason',
          color: Colors.red,
          isLoading: isTaskLoading,
          outlined: true,
          onTap: () => _showUpdateStatusSheet(
            task,
            controller,
            targetStatus: 'DELAYED',
            title: 'Submit Delay Reason',
            buttonLabel: 'Submit Reason',
            buttonColor: Colors.red,
          ),
        );
      }

      return const SizedBox.shrink();
    });
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required bool isLoading,
    required VoidCallback onTap,
    bool outlined = false,
  }) {
    final child = isLoading
        ? SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(
        color: outlined ? color : Colors.white,
        strokeWidth: 2,
      ),
    )
        : Text(
      label,
      style: TextStyle(
        color: outlined ? color : Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 15,
      ),
    );

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: outlined
          ? OutlinedButton(
        onPressed: isLoading ? null : onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        child: child,
      )
          : ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        child: child,
      ),
    );
  }

  void _showUpdateStatusSheet(
      Task task,
      TasksController controller, {
        required String targetStatus,
        required String title,
        required String buttonLabel,
        required Color buttonColor,
      }) {
    final TextEditingController remarksController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(task.title,
                    style: TextStyle(
                        fontSize: 14, color: Colors.grey.shade700)),
                const SizedBox(height: 16),
                TextField(
                  controller: remarksController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: targetStatus == 'COMPLETED'
                        ? 'Add completion remarks (optional)...'
                        : 'Explain the reason for delay...',
                    filled: true,
                    fillColor: const Color(0xFFF6F7FB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Obx(() {
                  final isLoading =
                  controller.loadingTaskIds.contains(task.taskId);
                  return SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () {
                        Navigator.pop(context);
                        if (targetStatus == 'COMPLETED' &&
                            remarksController.text.trim().isEmpty) {
                          AppSnackbar.show("Remarks is required",
                              type: SnackType.error);
                          return;
                        }
                        controller.updateStatus(
                          taskId: task.taskId,
                          status: targetStatus,
                          remarks: remarksController.text.trim(),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : Text(
                        buttonLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel',
                        style: TextStyle(fontSize: 14)),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _attachmentTile(int index, String url) {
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
          GestureDetector(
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

  Widget _statusBadge(TaskStatus status) {
    Color color;
    String label;
    switch (status) {
      case TaskStatus.completed:
        color = AppColors.success;
        label = 'COMPLETED';
        break;
      case TaskStatus.inProgress:
        color = Colors.orange;
        label = 'IN PROGRESS';
        break;
      case TaskStatus.delayed:
        color = Colors.red;
        label = 'DELAYED';
        break;
      case TaskStatus.pending:
        color = Colors.orange;
        label = 'PENDING';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AppText(
        label,
        style: AppTextStyle.bodySmall,
        color: color,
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

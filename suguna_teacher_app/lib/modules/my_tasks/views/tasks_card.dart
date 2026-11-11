// views/tasks_card.dart

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/download_dialog.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';
import '../../../core/models/task_model.dart';
import '../../../core/routes/app_routes.dart';
import 'status_chip.dart';
import 'package:get/get.dart';
import '../tasks_controller.dart';
class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TasksController>();

    return GestureDetector(
      onTap: () => context.push(AppRoutes.taskDetail, extra: task),
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + Status
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              StatusChip(status: task.status),
            ],
          ),

          // Description
          if (task.description.isNotEmpty) ...[
            // const SizedBox(height: 8),
            // Text(
            //   task.description,
            //   style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            //   maxLines: 2,
            //   overflow: TextOverflow.ellipsis,
            // ),
          ],

          const SizedBox(height: 12),

          // Dates
          Row(
            children: [
              _dateInfo("Assigned", task.createdAt),
              const SizedBox(width: 16),
              _dateInfo("Due", task.dueDate),
            ],
          ),

          // Attachments
          if (task.attachments.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              "Attachments",
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: task.attachments
                  .map((a) => _AttachmentChip(attachment: a))
                  .toList(),
            ),
          ],

          const SizedBox(height: 16),

          // ── Action Buttons ──────────────────────────────────────────────
          Obx(() {
            final isTaskLoading =
            controller.loadingTaskIds.contains(task.taskId);

            // PENDING → show "Start Task" button
            if (task.status == TaskStatus.pending) {
              return _ActionButton(
                label: 'Mark in Progress',
                color: Colors.blue,
                isLoading: isTaskLoading,
                onTap: () => controller.markInProgress(task.taskId),
              );
            }

            // IN_PROGRESS → show "Mark Complete" button
            if (task.status == TaskStatus.inProgress) {
              return _ActionButton(
                label: 'Mark as Complete',
                color: Colors.green,
                isLoading: isTaskLoading,
                onTap: () => _showUpdateStatusSheet(
                  context,
                  task,
                  controller,
                  targetStatus: 'COMPLETED',
                  title: 'Mark as Complete',
                  buttonLabel: 'Submit',
                  buttonColor: Colors.green,
                ),
              );
            }

            // DELAYED → show "Submit Delay Reason" button
            if (task.status == TaskStatus.delayed) {
              return _ActionButton(
                label: 'Submit Delay Reason',
                color: Colors.red,
                isLoading: isTaskLoading,
                outlined: true,
                onTap: () => _showUpdateStatusSheet(
                  context,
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
          }),
        ],
      ),
    ),
    );
  }

  void _showUpdateStatusSheet(
      BuildContext context,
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
              borderRadius:
              BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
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
                        // Delay reason is required
                        Navigator.pop(context);
                        if (targetStatus == 'COMPLETED' &&
                            remarksController.text.trim().isEmpty) {
                          AppSnackbar.show("Remarks is required",type: SnackType.error);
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

  Widget _dateInfo(String label, DateTime date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 4),
        Text(
          DateFormat("dd MMM yyyy").format(date),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

// ── Reusable action button ────────────────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool isLoading;
  final bool outlined;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.isLoading,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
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
      ),
    );

    return SizedBox(
      width: double.infinity,
      height: 44,
      child: outlined
          ? OutlinedButton(
        onPressed: isLoading ? null : onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
        child: child,
      )
          : ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
        child: child,
      ),
    );
  }
}

// ── Attachment chip with download dialog ──────────────────────────────────────
class _AttachmentChip extends StatelessWidget {
  final TaskAttachment attachment;
  const _AttachmentChip({required this.attachment});

  bool get isPdf => attachment.url.toLowerCase().endsWith('.pdf');

  String get fileName {
    final segments = Uri.tryParse(attachment.url)?.pathSegments ?? [];
    return segments.isNotEmpty ? segments.last : 'File';
  }

  Future<void> _openFile(BuildContext context) async {
    try {
      final bytes = await showDownloadDialog(
        context: context,
        fileUrl: attachment.url,
        fileName: fileName,
      );
      if (bytes == null || !context.mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _TaskPdfViewerScreen(
            title: fileName,
            pdfBytes: bytes,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      AppSnackbar.show('Download failed: $e', type: SnackType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openFile(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4FF),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.blue.shade100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPdf ? Icons.picture_as_pdf : Icons.attach_file,
              size: 16,
              color: isPdf ? Colors.red : Colors.blue,
            ),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                fileName,
                style: const TextStyle(fontSize: 12, color: Colors.blue),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── PDF Viewer for task list attachments ─────────────────────────────────────
class _TaskPdfViewerScreen extends StatefulWidget {
  final String title;
  final Uint8List pdfBytes;

  const _TaskPdfViewerScreen({required this.title, required this.pdfBytes});

  @override
  State<_TaskPdfViewerScreen> createState() => _TaskPdfViewerScreenState();
}

class _TaskPdfViewerScreenState extends State<_TaskPdfViewerScreen> {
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
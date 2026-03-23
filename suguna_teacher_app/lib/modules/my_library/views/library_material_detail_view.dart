import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/core/widgets/download_dialog.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';
import '../../../core/models/attandace_model.dart';
import '../../../core/models/library_material_model.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/batch_service.dart';
import '../../../core/services/library_service.dart';
import '../controllers/my_library_controller.dart';

class LibraryMaterialDetailView extends StatefulWidget {
  final LibraryMaterialModel material;

  const LibraryMaterialDetailView({super.key, required this.material});

  @override
  State<LibraryMaterialDetailView> createState() =>
      _LibraryMaterialDetailViewState();
}

class _LibraryMaterialDetailViewState extends State<LibraryMaterialDetailView> {
  final LibraryService _libraryService = LibraryService();
  final BatchService _batchService = BatchService();
  final AuthService _authService = AuthService();

  List<_BatchInfo> _allBatches = [];
  bool _isLoadingBatches = false;

  late List<String> _assignedBatchIds;
  late LibraryMaterialModel _material;

  @override
  void initState() {
    super.initState();
    _material = widget.material;
    _assignedBatchIds = List<String>.from(widget.material.batchIds);
    _loadAvailableBatches();
    _refreshMaterial();
  }

  /// Fetch latest material data so studentIds are always up-to-date
  Future<void> _refreshMaterial() async {
    try {
      final fresh = await _libraryService.viewLibraryMaterial(
        tenantId: _tenantId,
        materialId: _material.materialId,
      );
      if (mounted) {
        setState(() {
          _material = fresh;
          _assignedBatchIds = List<String>.from(fresh.batchIds);
        });
      }
    } catch (e) {
      debugPrint('Failed to refresh material: $e');
    }
  }

  String get _tenantId => _authService.getUserData()?['tenantId'] ?? '';

  Future<void> _loadAvailableBatches() async {
    setState(() => _isLoadingBatches = true);
    try {
      final userData = _authService.getUserData();
      final tenantId = userData?['tenantId'] ?? '';
      final staffId = userData?['staffId'] ?? '';

      final response = await _batchService.getStaffMaps(
        tenantId: tenantId,
        staffId: staffId,
      );

      if (response['status'] == true && response['data'] != null) {
        final batches = response['data']['batches'] as List<dynamic>? ?? [];
        _allBatches = batches.map((b) {
          return _BatchInfo(
            batchCode: b['batchCode'] ?? '',
            batchName: b['batchName'] ?? b['batchCode'] ?? '',
            classNo: b['classNo'] ?? 0,
          );
        }).toList();
      }
    } catch (e) {
      debugPrint('Failed to load batches: $e');
    }
    if (mounted) setState(() => _isLoadingBatches = false);
  }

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
            title: _material.title,
            pdfBytes: bytes,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.show('Download failed: $e', type: SnackType.error);
    }
  }

  // ── Assign to batch bottom sheet ──────────────────────────────────────────
  void _showAssignBatchSheet() {
    final unassignedBatches = _allBatches
        .where((b) => !_assignedBatchIds.contains(b.batchCode))
        .toList();

    if (unassignedBatches.isEmpty) {
      AppSnackbar.show('All available batches are already assigned');
      return;
    }

    // Sheet state
    String? selectedBatchCode;
    List<StudentModel> students = [];
    Set<String> selectedStudentIds = {};
    bool isLoadingStudents = false;
    DateTime? availableFrom;
    DateTime? availableUntil;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            Future<void> loadStudents(String batchCode) async {
              setSheetState(() => isLoadingStudents = true);
              try {
                final result = await _libraryService.fetchStudents(
                  batchCode: batchCode,
                  tenantId: _tenantId,
                );
                setSheetState(() {
                  students = result;
                  selectedStudentIds =
                      result.map((s) => s.studentId).toSet();
                  isLoadingStudents = false;
                });
              } catch (e) {
                setSheetState(() => isLoadingStudents = false);
                AppSnackbar.show('Failed to load students: $e',
                    type: SnackType.error);
              }
            }

            Future<void> pickDate(bool isFrom) async {
              final picked = await showDatePicker(
                context: ctx,
                initialDate: isFrom
                    ? (availableFrom ?? DateTime.now())
                    : (availableUntil ??
                        (availableFrom ?? DateTime.now())
                            .add(const Duration(days: 7))),
                firstDate: isFrom
                    ? DateTime(2020)
                    : (availableFrom ?? DateTime(2020)),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                setSheetState(() {
                  if (isFrom) {
                    availableFrom = picked;
                    if (availableUntil != null &&
                        availableUntil!.isBefore(picked)) {
                      availableUntil = null;
                    }
                  } else {
                    availableUntil = picked;
                  }
                });
              }
            }

            Future<void> submit() async {
              if (selectedBatchCode == null) {
                AppSnackbar.show('Please select a batch',
                    type: SnackType.error);
                return;
              }
              if (selectedStudentIds.isEmpty) {
                AppSnackbar.show('Please select at least one student',
                    type: SnackType.error);
                return;
              }

              setSheetState(() => isSubmitting = true);
              try {
                final material = _material;
                final updatedBatchIds = [
                  ..._assignedBatchIds,
                  selectedBatchCode!
                ];
                final updatedStudentIds = [
                  ...material.studentIds,
                  ...selectedStudentIds,
                ];

                final response = await _libraryService.editLibraryEntry(
                  tenantId: _tenantId,
                  materialId: material.materialId,
                  title: material.title,
                  description: material.description,
                  classNo: material.classNo,
                  subjectId: material.subjectId,
                  topicId: material.topicId,
                  batchIds: updatedBatchIds,
                  studentIds: updatedStudentIds,
                  availableFrom: availableFrom?.millisecondsSinceEpoch ??
                      material.availableFrom,
                  availableUntil: availableUntil?.millisecondsSinceEpoch ??
                      material.availableUntil,
                  attachmentUrl: material.attachments
                      .map((a) => {'url': a.url})
                      .toList(),
                  status: material.status,
                );

                if (response['status'] == true) {
                  setState(() {
                    _assignedBatchIds = List<String>.from(updatedBatchIds);
                  });
                  if (Get.isRegistered<MyLibraryController>()) {
                    MyLibraryController.to.fetchLibraryList(refresh: true);
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                  _refreshMaterial();
                  AppSnackbar.show('Batch assigned successfully',
                      type: SnackType.success);
                } else {
                  AppSnackbar.show(
                      response['message'] ?? 'Failed to assign batch',
                      type: SnackType.error);
                }
              } catch (e) {
                AppSnackbar.show('Failed: $e', type: SnackType.error);
              }
              setSheetState(() => isSubmitting = false);
            }

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.85,
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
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
                  const AppText(
                    'Assign to Batch',
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                  const SizedBox(height: 16),

                  // ── Batch dropdown ──────────────────────────────────────
                  DropdownButtonFormField<String>(
                    initialValue: selectedBatchCode,
                    decoration: InputDecoration(
                      labelText: 'Select Batch',
                      filled: true,
                      fillColor: const Color(0xFFF6F7FB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                    ),
                    items: unassignedBatches.map((b) {
                      return DropdownMenuItem(
                        value: b.batchCode,
                        child: Text(
                          '${b.batchName} (Class ${b.classNo})',
                          style: const TextStyle(fontSize: 14),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setSheetState(() {
                        selectedBatchCode = val;
                        students = [];
                        selectedStudentIds = {};
                      });
                      if (val != null) loadStudents(val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // ── Date pickers ────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _datePickerField(
                          label: 'Available From',
                          date: availableFrom,
                          onTap: () => pickDate(true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _datePickerField(
                          label: 'Available Until',
                          date: availableUntil,
                          onTap: () => pickDate(false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ── Students section ────────────────────────────────────
                  if (selectedBatchCode != null) ...[
                    Row(
                      children: [
                        AppText(
                          'Students',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        const Spacer(),
                        if (students.isNotEmpty) ...[
                          GestureDetector(
                            onTap: () {
                              setSheetState(() {
                                if (selectedStudentIds.length ==
                                    students.length) {
                                  selectedStudentIds.clear();
                                } else {
                                  selectedStudentIds = students
                                      .map((s) => s.studentId)
                                      .toSet();
                                }
                              });
                            },
                            child: AppText(
                              selectedStudentIds.length == students.length
                                  ? 'Deselect All'
                                  : 'Select All',
                              style: AppTextStyle.bodySmall,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (isLoadingStudents)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else if (students.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: AppText(
                          'No students found',
                          style: AppTextStyle.bodySmall,
                          color: AppColors.textSecondary,
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: students.length,
                          itemBuilder: (_, i) {
                            final student = students[i];
                            final isSelected = selectedStudentIds
                                .contains(student.studentId);
                            return CheckboxListTile(
                              value: isSelected,
                              onChanged: (val) {
                                setSheetState(() {
                                  if (val == true) {
                                    selectedStudentIds
                                        .add(student.studentId);
                                  } else {
                                    selectedStudentIds
                                        .remove(student.studentId);
                                  }
                                });
                              },
                              title: Text(
                                student.name,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500),
                              ),
                              subtitle: Text(
                                student.admissionNo,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600),
                              ),
                              activeColor: AppColors.primary,
                              contentPadding: EdgeInsets.zero,
                              controlAffinity:
                                  ListTileControlAffinity.leading,
                              dense: true,
                            );
                          },
                        ),
                      ),
                  ],
                  const SizedBox(height: 16),

                  // ── Submit button ───────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: (isSubmitting ||
                              selectedBatchCode == null ||
                              selectedStudentIds.isEmpty)
                          ? null
                          : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Assign',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _datePickerField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F7FB),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                date != null
                    ? DateFormat('dd MMM yyyy').format(date)
                    : label,
                style: TextStyle(
                  fontSize: 13,
                  color: date != null
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ),
            Icon(Icons.calendar_today,
                size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final material = _material;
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
            // ── Title + status ──────────────────────────────────────────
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

            // ── Info ────────────────────────────────────────────────────
            _card(
              child: Column(
                children: [
                  if (material.subjectName.isNotEmpty)
                    _infoRow(Icons.book_outlined, 'Subject',
                        material.subjectName),
                  if (material.classNo > 0)
                    _infoRow(Icons.class_outlined, 'Class',
                        'Class ${material.classNo}'),
                  _infoRow(Icons.calendar_today_outlined, 'Available',
                      '$fromDate → $untilDate'),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Assigned Batches ─────────────────────────────────────
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppText(
                        'Assigned Batches',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      const Spacer(),
                      if (!_isLoadingBatches && _allBatches.isNotEmpty)
                        GestureDetector(
                          onTap: _showAssignBatchSheet,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add,
                                    size: 14, color: Colors.white),
                                SizedBox(width: 4),
                                AppText(
                                  'Assign',
                                  style: AppTextStyle.bodySmall,
                                  color: AppColors.textWhite,
                                  fontWeight: FontWeight.w600,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_assignedBatchIds.isEmpty)
                    AppText(
                      'No batches assigned',
                      style: AppTextStyle.bodySmall,
                      color: AppColors.textSecondary,
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _assignedBatchIds
                          .map((code) => _batchChip(code))
                          .toList(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Attachments ─────────────────────────────────────────────
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText(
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

  Widget _batchChip(String code) {
    return GestureDetector(
      onTap: () => _showBatchStudentsSheet(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.group_outlined, size: 14, color: AppColors.primary),
            const SizedBox(width: 4),
            AppText(
              code,
              style: AppTextStyle.bodySmall,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  // ── View/edit students for an assigned batch ──────────────────────────────
  void _showBatchStudentsSheet(String batchCode) {
    List<StudentModel> students = [];
    Set<String> selectedStudentIds = {};
    bool isLoading = true;
    bool isSaving = false;
    bool loadTriggered = false;

    // The material's existing studentIds
    final materialStudentIds = Set<String>.from(_material.studentIds);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            // Load students only once
            if (!loadTriggered) {
              loadTriggered = true;
              _libraryService
                  .fetchStudents(batchCode: batchCode, tenantId: _tenantId)
                  .then((result) {
                if (!ctx.mounted) return;
                setSheetState(() {
                  students = result;
                  // Pre-select students that are already in the material
                  for (final s in result) {
                    if (materialStudentIds.contains(s.studentId)) {
                      selectedStudentIds.add(s.studentId);
                    }
                  }
                  isLoading = false;
                });
              }).catchError((e) {
                if (!ctx.mounted) return;
                setSheetState(() => isLoading = false);
                AppSnackbar.show('Failed to load students: $e',
                    type: SnackType.error);
              });
            }

            Future<void> save() async {
              setSheetState(() => isSaving = true);
              try {
                final material = _material;

                // Build updated studentIds:
                // Keep students from other batches + selected from this batch
                final otherBatchStudentIds = material.studentIds
                    .where((id) =>
                        !students.any((s) => s.studentId == id))
                    .toList();
                final updatedStudentIds = [
                  ...otherBatchStudentIds,
                  ...selectedStudentIds,
                ];

                final response = await _libraryService.editLibraryEntry(
                  tenantId: _tenantId,
                  materialId: material.materialId,
                  title: material.title,
                  description: material.description,
                  classNo: material.classNo,
                  subjectId: material.subjectId,
                  topicId: material.topicId,
                  batchIds: _assignedBatchIds,
                  studentIds: updatedStudentIds,
                  availableFrom: material.availableFrom,
                  availableUntil: material.availableUntil,
                  attachmentUrl: material.attachments
                      .map((a) => {'url': a.url})
                      .toList(),
                  status: material.status,
                );

                if (response['status'] == true) {
                  if (Get.isRegistered<MyLibraryController>()) {
                    MyLibraryController.to.fetchLibraryList(refresh: true);
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                  _refreshMaterial();
                  AppSnackbar.show('Students updated successfully',
                      type: SnackType.success);
                } else {
                  AppSnackbar.show(
                      response['message'] ?? 'Failed to update',
                      type: SnackType.error);
                }
              } catch (e) {
                AppSnackbar.show('Failed: $e', type: SnackType.error);
              }
              setSheetState(() => isSaving = false);
            }

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.75,
              ),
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
                  Row(
                    children: [
                      Expanded(
                        child: AppText(
                          'Students - $batchCode',
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                      if (!isLoading && students.isNotEmpty)
                        AppText(
                          '${selectedStudentIds.length}/${students.length}',
                          style: AppTextStyle.bodySmall,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    'Manage student selection for this batch',
                    style: AppTextStyle.bodySmall,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 12),

                  // Select/Deselect all
                  if (!isLoading && students.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setSheetState(() {
                              if (selectedStudentIds.length ==
                                  students.length) {
                                selectedStudentIds.clear();
                              } else {
                                selectedStudentIds = students
                                    .map((s) => s.studentId)
                                    .toSet();
                              }
                            });
                          },
                          child: AppText(
                            selectedStudentIds.length == students.length
                                ? 'Deselect All'
                                : 'Select All',
                            style: AppTextStyle.bodySmall,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),

                  // Student list
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (students.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: AppText(
                          'No students found',
                          style: AppTextStyle.bodyMedium,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: students.length,
                        itemBuilder: (_, i) {
                          final student = students[i];
                          final isSelected = selectedStudentIds
                              .contains(student.studentId);
                          return CheckboxListTile(
                            value: isSelected,
                            onChanged: (val) {
                              setSheetState(() {
                                if (val == true) {
                                  selectedStudentIds
                                      .add(student.studentId);
                                } else {
                                  selectedStudentIds
                                      .remove(student.studentId);
                                }
                              });
                            },
                            title: Text(
                              student.name,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500),
                            ),
                            subtitle: Text(
                              student.admissionNo,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600),
                            ),
                            activeColor: AppColors.primary,
                            contentPadding: EdgeInsets.zero,
                            controlAffinity:
                                ListTileControlAffinity.leading,
                            dense: true,
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Save button
                  if (!isLoading && students.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Save',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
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
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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

// ── Helper class ──────────────────────────────────────────────────────────────
class _BatchInfo {
  final String batchCode;
  final String batchName;
  final int classNo;

  _BatchInfo({
    required this.batchCode,
    required this.batchName,
    required this.classNo,
  });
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

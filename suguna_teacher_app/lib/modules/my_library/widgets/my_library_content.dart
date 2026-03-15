import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/utils/responsive_helper.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/batch_control/controllers/batch_control_controller.dart';
import 'package:suguna_teachers_app/modules/my_library/controllers/my_library_controller.dart';
import '../../../core/models/attandace_model.dart';
import '../../../core/services/library_service.dart';

class MyLibraryContent extends GetView<MyLibraryController> {
  const MyLibraryContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SingleChildScrollView(
        padding: ResponsiveHelper.getHorizontalPadding(context)
            .copyWith(top: 20, bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildContextCard(),
            const SizedBox(height: 16),
            _buildMaterialDetailsCard(context),
            const SizedBox(height: 16),
            _buildScheduleCard(context),
            const SizedBox(height: 16),
            // _buildBatchCard(),
            // const SizedBox(height: 16),
            _buildStudentsCard(),
            const SizedBox(height: 28),
            _buildUploadButton(),
          ],
        ),
      ),
    );
  }

  // ─── Context Card (read-only info) ────────────────────────────────────────
  Widget _buildContextCard() {
    final batch =
    controller.batchCode.isNotEmpty ? controller.batchCode : '—';
    final subject = controller.subjectId.isNotEmpty
        ? BatchControlController.to.selectedSubject.value?.subjectName
        : '—'; // replace with subject name if available
    final classNo =
    controller.classNo > 0 ? 'Class ${controller.classNo}' : '—';

    return _sectionCard(
      title: 'Context',
      child: Row(
        children: [
          _infoChip(Icons.class_, classNo),
          // const SizedBox(width: 8),
          // _infoChip(Icons.group, batch),
          const SizedBox(width: 8),
          _infoChip(Icons.book, subject ?? ''),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, {bool flex = false}) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: flex ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          AppText(label, style: AppTextStyle.bodySmall, color: AppColors.primary),
        ],
      ),
    );
    return flex ? Expanded(child: chip) : chip;
  }

  // ─── Material Details Card ────────────────────────────────────────────────
  Widget _buildMaterialDetailsCard(BuildContext context) {
    return _sectionCard(
      title: 'Material Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Title *'),
          _textField(
            ctrl: controller.titleController,
            hint: 'Enter title (max 160 characters)',
            maxLength: 160,
            onChanged: controller.updateTitle,
          ),
          const SizedBox(height: 20),
          _label('Description *'),
          _textField(
            ctrl: controller.descriptionController,
            hint: 'Enter description (max 500 characters)',
            maxLength: 500,
            maxLines: 4,
            onChanged: controller.updateDescription,
          ),
          const SizedBox(height: 20),
          // _label('Topic ID *'),
          // _textField(
          //   ctrl: controller.topicController,
          //   hint: 'Enter topic ID',
          //   maxLength: 200,
          //   onChanged: controller.updateTopicId,
          // ),
          // const SizedBox(height: 20),
          _label('PDF File *'),
          _filePickerRow(context),
        ],
      ),
    );
  }

  Widget _filePickerRow(BuildContext context) {
    return Obx(() {
      final file = controller.selectedFile.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: file != null
                          ? AppColors.primary
                          : Colors.transparent,
                    ),
                  ),
                  child: AppText(
                    file != null
                        ? file.path.split('/').last
                        : 'No file selected',
                    color: file != null
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    style: AppTextStyle.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _iconButton(
                icon: file != null ? Icons.check_circle : Icons.attach_file,
                color: file != null ? Colors.green : AppColors.primary,
                onTap: controller.pickFile,
              ),
            ],
          ),
          if (controller.isUploadingFile.value) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                AppText(
                  'Uploading file…',
                  style: AppTextStyle.bodySmall,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ],
          if (controller.uploadedFileUrl.value.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.link, size: 14, color: Colors.green),
                const SizedBox(width: 6),
                Expanded(
                  child: AppText(
                    'Uploaded successfully',
                    style: AppTextStyle.bodySmall,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ],
      );
    });
  }

  // ─── Schedule Card ────────────────────────────────────────────────────────
  Widget _buildScheduleCard(BuildContext context) {
    return _sectionCard(
      title: 'Availability Schedule',
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Available From *'),
                Obx(() => _dateTile(
                  value: controller.availableFrom.value,
                  hint: 'Select date',
                  onTap: () => controller.pickAvailableFrom(context),
                )),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Available Until *'),
                Obx(() => _dateTile(
                  value: controller.availableUntil.value,
                  hint: 'Select date',
                  onTap: () => controller.pickAvailableUntil(context),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateTile({
    required DateTime? value,
    required String hint,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.backgroundLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
            value != null ? AppColors.primary : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 16,
              color: value != null
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppText(
                value != null
                    ? DateFormat('dd MMM yyyy').format(value)
                    : hint,
                style: AppTextStyle.bodyMedium,
                color: value != null
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Batch Multi-Select Card ──────────────────────────────────────────────
  Widget _buildBatchCard() {
    return _sectionCard(
      title: 'Batches *',
      child: Obx(() {
        if (controller.availableBatches.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: controller.availableBatches.map((batch) {
            final code = batch.batchCode;
            final name = batch.batchName;
            final selected = controller.isBatchSelected(code);
            return GestureDetector(
              onTap: () => controller.toggleBatch(code),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary
                      : AppColors.backgroundLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: AppText(
                  name,
                  style: AppTextStyle.bodySmall,
                  color: selected
                      ? AppColors.textWhite
                      : AppColors.textPrimary,
                  fontWeight: selected
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
        );
      }),
    );
  }

  // ─── Students Multi-Select Card ───────────────────────────────────────────
  Widget _buildStudentsCard() {
    return _sectionCard(
      title: 'Students (Optional)',
      child: Obx(() {
        if (controller.selectedBatchIds.isEmpty) {
          return _emptyHint('Select batches above to load students.');
        }
        if (controller.isLoadingStudents.value) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        if (controller.students.isEmpty) {
          return _emptyHint('No students found for selected batches.');
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Select all / clear row
            Row(
              children: [
                AppText(
                  '${controller.selectedStudentIds.length} / '
                      '${controller.students.length} selected',
                  style: AppTextStyle.bodySmall,
                  color: AppColors.textSecondary,
                ),
                const Spacer(),
                TextButton(
                  onPressed: controller.selectAllStudents,
                  child: const AppText('All',
                      style: AppTextStyle.bodySmall,
                      color: AppColors.primary),
                ),
                TextButton(
                  onPressed: controller.clearAllStudents,
                  child: AppText(
                    'Clear',
                    style: AppTextStyle.bodySmall,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Student list
            ...controller.students.map(
                  (s) => _studentTile(s),
            ),
          ],
        );
      }),
    );
  }

  Widget _studentTile(StudentModel student) {
    return Obx(() {
      // Trigger rebuild on students.refresh()
      controller.students.length;
      return InkWell(
        onTap: () => controller.toggleStudent(student),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: student.isSelected
                ? AppColors.primary.withOpacity(0.08)
                : AppColors.backgroundLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: student.isSelected
                  ? AppColors.primary.withOpacity(0.4)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: student.isSelected
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: student.isSelected
                        ? AppColors.primary
                        : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: student.isSelected
                    ? const Icon(Icons.check,
                    size: 12, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      student.name,
                      style: AppTextStyle.bodyMedium,
                      fontWeight: FontWeight.w500,
                    ),
                    AppText(
                      student.admissionNo,
                      style: AppTextStyle.bodySmall,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ─── Upload Button ────────────────────────────────────────────────────────
  Widget _buildUploadButton() {
    return Obx(
          () => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: controller.isLoading.value
              ? null
              : controller.uploadReadingMaterial,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor:
            AppColors.primary.withOpacity(0.5),
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: controller.isLoading.value
              ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              AppText(
                controller.isUploadingFile.value
                    ? 'Uploading file…'
                    : 'Creating entry…',
                color: AppColors.textWhite,
                fontWeight: FontWeight.w600,
              ),
            ],
          )
              : const AppText(
            'Upload Material',
            fontWeight: FontWeight.w600,
            color: AppColors.textWhite,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────
  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, fontWeight: FontWeight.w600, fontSize: 15),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: AppText(
        text,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        fontSize: 13,
      ),
    );
  }

  Widget _textField({
    required TextEditingController ctrl,
    required String hint,
    required int maxLength,
    required void Function(String) onChanged,
    int maxLines = 1,
  }) {
    return TextField(
      controller: ctrl,
      onChanged: onChanged,
      maxLength: maxLength,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.backgroundLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        counterText: '',
      ),
    );
  }

  Widget _iconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: color),
      ),
    );
  }

  Widget _emptyHint(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: AppText(
          msg,
          style: AppTextStyle.bodySmall,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
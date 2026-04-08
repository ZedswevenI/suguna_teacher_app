import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/utils/responsive_helper.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/batch_control/controllers/batch_control_controller.dart';

import '../../../core/models/assignment_models.dart';
import '../../assignment_control/controllers/assignment_control_controller.dart';

class BatchControlContent extends GetView<BatchControlController> {
  const BatchControlContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => controller.isLoading.value
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: ResponsiveHelper.getHorizontalPadding(
                context,
              ).copyWith(top: 24, bottom: 24),
              child: ResponsiveHelper.isTablet(context)
                  ? Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: _buildForm(context),
                      ),
                    )
                  : _buildForm(context),
            ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Obx(() {
      if (!controller.isLoading.value && controller.batches.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 80),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 64,
                  color: AppColors.textSecondary.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                const AppText(
                  'No batches are assigned to you',
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
                const SizedBox(height: 8),
                const AppText(
                  'Please contact Admin/AO',
                  style: AppTextStyle.bodyMedium,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        );
      }

      return _buildFormContent(context);
    });
  }

  Widget _buildFormContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
              () => Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: controller.isLoadingSubjects.value
                ? const Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                :DropdownButtonHideUnderline(
              child: Obx(() => DropdownButton<String>(
                value: controller.selectedClass.value,
                isExpanded: true,
                hint: const AppText('Select Class'),
                items: controller.classes.map((classNo) {
                  return DropdownMenuItem<String>(
                    value: classNo,
                    child: AppText(
                      classNo,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  );
                }).toList(),
                onChanged: (String? value) {
                  controller.onClassSelected(value);
                },
              )),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Subject Dropdown
        Obx(
              () => Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: controller.isLoadingSubjects.value
                ? const Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                : DropdownButtonHideUnderline(
              child: DropdownButton<SubjectModel>(
                value: controller.selectedSubject.value,
                isExpanded: true,
                hint: const AppText('Select Subject'),
                items: controller.subjects.map((SubjectModel subject) {
                  return DropdownMenuItem<SubjectModel>(
                    value: subject,
                    child: AppText(
                      subject.subjectName,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  );
                }).toList(),
                onChanged: (SubjectModel? value) {
                  controller.onSubjectSelected(value);
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Batch Dropdown
        Obx(
              () => Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: controller.isLoadingBatches.value
                ? const Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                : DropdownButtonHideUnderline(
              child: DropdownButton<BatchModel>(
                value: controller.selectedBatch.value,
                isExpanded: true,
                hint: const AppText('Select Batch'),
                items: controller.filteredBatch.map((BatchModel batch) {
                  return DropdownMenuItem<BatchModel>(
                    value: batch,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppText(
                          batch.batchName.isNotEmpty ? '${batch.batchName} (${batch.batchCode})' : batch.batchCode,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        AppText(
                          'Class ${batch.classNo} • ${batch.centerName}',
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (BatchModel? value) {
                  controller.onBatchSelected(value);
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const SizedBox(height: 40),
        // Submit Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              final validationError = controller.validateForm();
              if (validationError != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(validationError),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              controller.submit();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textWhite,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Submit',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textWhite,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return AppText(
      text,
      style: AppTextStyle.bodyLarge,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    required String hint,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: value != null ? AppColors.primary : AppColors.border,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          hint: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              hint,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Colors.grey[600],
              ),
            ),
          ),
          icon: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.textSecondary,
            ),
          ),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.textPrimary,
          ),
          dropdownColor: AppColors.backgroundLight,
          borderRadius: BorderRadius.circular(8),
          isExpanded: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/utils/responsive_helper.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/attendance/controllers/attendance_controller.dart';

import '../../../core/models/attandace_model.dart';
import 'absenties_dialogue.dart';

class AttendanceContent extends GetView<AttendanceController> {
  const AttendanceContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => controller.isLoading.value
          ? const Center(child: CircularProgressIndicator())
          : Scaffold(
        backgroundColor: AppColors.backgroundLight,
        body: Column(
          children: [
            _buildHeaderCard(context),
            _buildSearchBar(context),
            const SizedBox(height: 20),
            if (!controller.isEditMode.value) ...[
              _buildCheckAllCard(context),
              const SizedBox(height: 8),
            ],
            Expanded(child: _buildStudentsList(context)),
          ],
        ),
        bottomNavigationBar: controller.isEditMode.value
            ? null
            : _buildSubmitBar(context),
      ),
    );
  }

  // ---------------- HEADER CARD ----------------
  Widget _buildHeaderCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ResponsiveHelper.isTablet(context)
          ? ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: _headerContent(),
      )
          : _headerContent(),
    );
  }

  Widget _headerContent() {
    return Row(
      children: [
        _headerItem('Batch', controller.batchCode.value),
        _divider(),
        _headerItem('Period', 'Period ${controller.periodNo.value}'),
        _divider(),
        _headerItem('Date', _formatDate(controller.date.value)),
      ],
    );
  }

  Widget _headerItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            label,
            style: AppTextStyle.bodySmall,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 6),
          AppText(
            value,
            style: AppTextStyle.bodyMedium,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: AppColors.border,
    );
  }

  // ---------------- SEARCH BAR ----------------
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: ResponsiveHelper.getHorizontalPadding(context),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
            )
          ],
        ),
        child: TextField(
          onChanged: controller.updateSearchQuery,
          decoration: InputDecoration(
            hintText: 'Search student...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: Obx(
                  () => controller.searchQuery.value.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => controller.updateSearchQuery(''),
              ),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ),
    );
  }

  // ---------------- CHECK ALL ----------------
  Widget _buildCheckAllCard(BuildContext context) {
    return Padding(
      padding: ResponsiveHelper.getHorizontalPadding(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Checkbox(
              value: controller.isAllChecked.value,
              activeColor: AppColors.primary,
              onChanged: (_) => controller.toggleAllAttendance(),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: AppText(
                'Mark all present',
                style: AppTextStyle.bodyLarge,
                fontWeight: FontWeight.w600,
              ),
            ),
            Obx(() {
              final present = controller.filteredStudentItems
                  .where((e) => e.isPresent)
                  .length;
              final total = controller.filteredStudentItems.length;
              return AppText(
                '$present / $total',
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              );
            }),
          ],
        ),
      ),
    );
  }

  // ---------------- STUDENT LIST ----------------
  Widget _buildStudentsList(BuildContext context) {
    return Obx(() {
      final students = controller.filteredStudentItems;
      if (students.isEmpty) {
        return const Center(
          child: AppText(
            'No students found',
            color: AppColors.textSecondary,
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        itemCount: students.length,
        itemBuilder: (_, index) {
          final item = students[index];
          final originalIndex =
          controller.studentAttendanceItems.indexOf(item);
          return _studentCard(item, originalIndex);
        },
      );
    });
  }

  Widget _studentCard(StudentModel item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
          )
        ],
      ),
      child: Row(
        children: [
          if (!controller.isEditMode.value)
            Checkbox(
              value: item.isPresent,
              activeColor: AppColors.primary,
              onChanged: (_) => controller.toggleStudentAttendance(index),
            ),
          if (controller.isEditMode.value)
            const SizedBox(width: 8),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  item.name.toUpperCase(),
                  fontWeight: FontWeight.w600,
                ),
                const SizedBox(height: 4),
                AppText(
                  item.admissionNo,
                  style: AppTextStyle.bodySmall,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
          Icon(
            item.isPresent ? Icons.check_circle : Icons.cancel_outlined,
            color: item.isPresent ? Colors.green : Colors.grey,
          ),
        ],
      ),
    );
  }

  // ---------------- SUBMIT BAR ----------------
  Widget _buildSubmitBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.isLoading.value
                ? null
                : () => showSubmitConfirmation(context,controller),
            // onPressed:
            // controller.isLoading.value ? null : controller.submitAttendance,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Obx(
                  () => controller.isLoading.value
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor:
                  AlwaysStoppedAnimation(AppColors.textWhite),
                ),
              )
                  : const AppText(
                'Submit Attendance',
                color: AppColors.textWhite,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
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
        backgroundColor: const Color(0xFFF6F7FB),
        body: Column(
          children: [
            _header(),
            _countsBar(),
            _searchBar(),
            Expanded(child: _studentList()),
          ],
        ),
        bottomNavigationBar: _bottomBar(context),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────
  Widget _header() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _headerItem('Batch', controller.batchCode.value),
          _vDivider(),
          _headerItem('Period', 'Period ${controller.periodNo.value}'),
          _vDivider(),
          _headerItem('Date', _formatDate(controller.date.value)),
        ],
      ),
    );
  }

  Widget _headerItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(label,
              style: AppTextStyle.bodySmall, color: AppColors.textSecondary),
          const SizedBox(height: 4),
          AppText(value,
              style: AppTextStyle.bodyMedium, fontWeight: FontWeight.w600),
        ],
      ),
    );
  }

  Widget _vDivider() => Container(
    width: 1,
    height: 36,
    margin: const EdgeInsets.symmetric(horizontal: 10),
    color: AppColors.border,
  );

  // ── Counts + select-all ───────────────────────────────────────────────────
  Widget _countsBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Obx(() {
        final present =
            controller.studentAttendanceItems.where((s) => s.isPresent).length;
        final absent = controller.studentAttendanceItems.length - present;
        return Row(
          children: [
            _statusPill(Icons.check_circle, '$present Present',
                const Color(0xFF166534)),
            const SizedBox(width: 8),
            _statusPill(Icons.cancel, '$absent Absent',
                const Color(0xFFB91C1C)),
            const Spacer(),
            if (!controller.isEditMode.value) ...[
              Checkbox(
                value: controller.isAllChecked.value,
                activeColor: AppColors.primary,
                onChanged: (_) {
                  controller.toggleAllAttendance();
                  controller.studentAttendanceItems.refresh();
                },
              ),
              const AppText('All',
                  style: AppTextStyle.bodySmall,
                  fontWeight: FontWeight.w600),
            ],
          ],
        );
      }),
    );
  }

  Widget _statusPill(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          AppText(label,
              color: color,
              fontWeight: FontWeight.w600,
              style: AppTextStyle.bodySmall),
        ],
      ),
    );
  }

  // ── Search bar ────────────────────────────────────────────────────────────
  Widget _searchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        onChanged: controller.updateSearchQuery,
        decoration: InputDecoration(
          hintText: 'Search student...',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: Obx(() => controller.searchQuery.value.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: () => controller.updateSearchQuery(''),
          )),
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        ),
      ),
    );
  }

  // ── Student list ──────────────────────────────────────────────────────────
  Widget _studentList() {
    return Obx(() {
      final students = controller.filteredStudentItems;
      if (students.isEmpty) {
        return const Center(
          child: AppText('No students found', color: AppColors.textSecondary),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: students.length,
        itemBuilder: (_, i) {
          final item = students[i];
          final originalIndex =
          controller.studentAttendanceItems.indexOf(item);
          return _studentRow(item, originalIndex);
        },
      );
    });
  }

  Widget _studentRow(StudentModel item, int index) {
    final color = item.isPresent
        ? const Color(0xFF166534)
        : const Color(0xFFB91C1C);
    final bgColor = item.isPresent
        ? const Color(0xFF166534)
        : const Color(0xFFB91C1C);

    return GestureDetector(
      onTap: controller.isEditMode.value
          ? null
          : () => controller.toggleStudentAttendance(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: bgColor.withOpacity(0.35)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: bgColor.withOpacity(0.15),
              child: AppText(
                item.name.isNotEmpty ? item.name[0].toUpperCase() : '?',
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(item.name,
                      fontWeight: FontWeight.w600,
                      maxLines: 1,
                      style: AppTextStyle.bodyMedium),
                  AppText(item.admissionNo,
                      style: AppTextStyle.bodySmall,
                      color: AppColors.textSecondary),
                ],
              ),
            ),
            _statusBadge(item.isPresent),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(bool isPresent) {
    final color =
    isPresent ? const Color(0xFF166634) : const Color(0xFFB91C1C);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPresent ? Icons.check_circle : Icons.cancel,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          AppText(
            isPresent ? 'Present' : 'Absent',
            color: color,
            fontWeight: FontWeight.w600,
            style: AppTextStyle.bodySmall,
          ),
        ],
      ),
    );
  }

  // ── Bottom bar ────────────────────────────────────────────────────────────
  Widget _bottomBar(BuildContext context) {
    if (controller.isEditMode.value) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          child: Obx(
                () => ElevatedButton(
              onPressed: controller.isLoading.value
                  ? null
                  : () => showSubmitConfirmation(context, controller),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: controller.isLoading.value
                  ? const SizedBox(
                height: 20,
                width: 20,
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

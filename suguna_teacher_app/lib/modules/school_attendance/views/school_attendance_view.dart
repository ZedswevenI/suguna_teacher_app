import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:suguna_teachers_app/core/models/school_attendance_models.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_app_bar.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/school_attendance/controllers/school_attendance_list_controller.dart';

class SchoolAttendanceView extends GetView<SchoolAttendanceListController> {
  const SchoolAttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: const AppAppBar(title: 'School Attendance'),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.loadBatches,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _selectedDateBadge(),
                const SizedBox(height: 12),
                _weekNav(),
                const SizedBox(height: 8),
                _weekStrip(),
                const SizedBox(height: 16),
                _bodyContent(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _selectedDateBadge() {
    return Obx(() {
      final label = controller.selectedDateLabel.value;
      if (label.isEmpty) return const SizedBox.shrink();
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: AppText(
            label,
            style: AppTextStyle.bodySmall,
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    });
  }

  Widget _weekNav() {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: controller.prevWeek,
          icon: const Icon(Icons.chevron_left, size: 18),
          label: const Text('Prev week'),
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: controller.nextWeek,
          icon: const Icon(Icons.chevron_right, size: 18),
          label: const Text('Next week'),
        ),
      ],
    );
  }

  Widget _weekStrip() {
    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: controller.dates.map(_dateChip).toList(),
        ),
      ),
    );
  }

  Widget _dateChip(WeekDate d) {
    return Obx(() {
      final isActive = controller.selectedDate.value == d.value;
      final isHoliday = controller.isDateHoliday(d.value);
      final holidayName = controller.dateHolidayName(d.value);

      Color borderColor = AppColors.border;
      Color background = Colors.white;
      Color textColor = AppColors.textPrimary;

      if (isActive) {
        borderColor = AppColors.primary;
        background = AppColors.primary;
        textColor = AppColors.textWhite;
      } else if (d.isFuture) {
        background = const Color(0xFFF1F3F5);
        textColor = AppColors.textSecondary;
      } else if (d.isToday) {
        borderColor = AppColors.primary;
      }

      return GestureDetector(
        onTap: () => controller.selectDate(d),
        child: Container(
          width: 84,
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: background,
            border: Border.all(color: borderColor, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                d.label,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: textColor,
                maxLines: 1,
              ),
              if (d.isToday)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.textWhite : AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              if (isHoliday) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: AppText(
                    'H · $holidayName',
                    fontSize: 9,
                    color: const Color(0xFF92400E),
                    fontWeight: FontWeight.w700,
                    maxLines: 1,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  Widget _bodyContent(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      if (controller.isFutureDate) {
        return _emptyCard(
          icon: Icons.calendar_today_outlined,
          title: 'Future date selected',
          subtitle: 'Attendance can only be marked for today or past dates',
        );
      }

      if (controller.batches.isEmpty) {
        return _emptyCard(
          icon: Icons.school_outlined,
          title: 'No batches found',
          subtitle: controller.isTeacher
              ? 'You are not assigned as class teacher for any batch'
              : '',
        );
      }

      return Column(
        children: controller.batches
            .map((b) => _batchCard(context, b))
            .toList(),
      );
    });
  }

  Widget _emptyCard({
    required IconData icon,
    required String title,
    String subtitle = '',
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: AppColors.textSecondary),
          const SizedBox(height: 8),
          AppText(title, fontWeight: FontWeight.w600),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            AppText(
              subtitle,
              style: AppTextStyle.bodySmall,
              color: AppColors.textSecondary,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _batchCard(BuildContext context, SchoolBatch b) {
    final isHoliday = controller.isHoliday(b.batchCode);
    final isMarked = controller.isMarked(b.batchCode);
    final canMark = controller.canMarkBatch(b);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHoliday ? const Color(0xFFFDE68A) : AppColors.border,
          width: isHoliday ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      b.batchName,
                      fontWeight: FontWeight.w600,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      b.batchCode,
                      style: AppTextStyle.bodySmall,
                      color: AppColors.textSecondary,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (b.section.isNotEmpty)
                    _chip(
                      b.section,
                      bg: const Color(0xFFE0F4FF),
                      fg: const Color(0xFF0B5F86),
                    ),
                  if (isHoliday) ...[
                    const SizedBox(height: 4),
                    _chip(
                      'Holiday',
                      bg: const Color(0xFFFEF3C7),
                      fg: const Color(0xFF92400E),
                      icon: Icons.beach_access,
                    ),
                  ] else if (isMarked) ...[
                    const SizedBox(height: 4),
                    _chip(
                      'Marked',
                      bg: const Color(0xFFE9F7EF),
                      fg: const Color(0xFF166534),
                      icon: Icons.check_circle,
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (b.classNo.isNotEmpty)
                _chip(
                  'Class ${b.classNo}',
                  bg: const Color(0xFFF1F3F5),
                  fg: AppColors.textSecondary,
                ),
              if (b.academicYear.isNotEmpty)
                _chip(
                  b.academicYear,
                  bg: const Color(0xFFF1F3F5),
                  fg: AppColors.textSecondary,
                ),
              if (b.centerName.isNotEmpty)
                _chip(
                  b.centerName,
                  bg: const Color(0xFFF1F3F5),
                  fg: AppColors.textSecondary,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.people_alt_outlined,
                  size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              AppText(
                '${b.studentCount} students',
                style: AppTextStyle.bodySmall,
                color: AppColors.textSecondary,
              ),
              const Spacer(),
              if (b.classTeacherName.isNotEmpty) ...[
                Icon(Icons.person_outline,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Flexible(
                  child: AppText(
                    b.classTeacherName,
                    style: AppTextStyle.bodySmall,
                    color: AppColors.textSecondary,
                    maxLines: 1,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (isHoliday)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.beach_access,
                      size: 16, color: Color(0xFF92400E)),
                  SizedBox(width: 6),
                  AppText(
                    'Holiday — No Attendance',
                    color: Color(0xFF92400E),
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _goToMark(context, b),
                icon: Icon(
                  canMark
                      ? (isMarked ? Icons.edit_note : Icons.check_circle)
                      : Icons.visibility_outlined,
                  size: 18,
                ),
                label: Text(
                  canMark ? (isMarked ? 'Edit' : 'Mark') : 'View',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: canMark
                      ? (isMarked
                          ? Colors.white
                          : const Color(0xFF16A34A))
                      : Colors.white,
                  foregroundColor: canMark
                      ? (isMarked ? AppColors.primary : Colors.white)
                      : AppColors.textSecondary,
                  side: BorderSide(
                    color: canMark
                        ? (isMarked
                            ? AppColors.primary
                            : const Color(0xFF16A34A))
                        : AppColors.border,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chip(
    String label, {
    required Color bg,
    required Color fg,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: fg),
            const SizedBox(width: 3),
          ],
          AppText(
            label,
            fontSize: 11,
            color: fg,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }

  void _goToMark(BuildContext context, SchoolBatch b) {
    context.push(
      AppRoutes.schoolAttendanceMark,
      extra: {
        'batchCode': b.batchCode,
        'batchName': b.batchName,
        'batchId': b.batchId,
        'section': b.section,
        'classNo': b.classNo,
        'date': controller.selectedDate.value,
        'dateLabel': controller.selectedDateLabel.value,
      },
    );
  }
}

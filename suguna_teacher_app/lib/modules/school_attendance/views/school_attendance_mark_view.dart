import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:suguna_teachers_app/core/models/school_attendance_models.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_app_bar.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';
import 'package:suguna_teachers_app/modules/school_attendance/controllers/school_attendance_mark_controller.dart';
import 'package:suguna_teachers_app/modules/school_attendance/widgets/school_attendance_summary_dialog.dart';

class SchoolAttendanceMarkView extends StatelessWidget {
  const SchoolAttendanceMarkView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SchoolAttendanceMarkController>();
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppAppBar(
        title: 'Mark Attendance',
        onBackPressed: () => context.pop(),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            _header(controller),
            _statusLegend(),
            _searchBar(controller),
            _countsBar(controller),
            Expanded(child: _studentList(controller)),
            if (!controller.isReadOnly && controller.students.isNotEmpty)
              _classRemarksField(controller),
            _bottomBar(context, controller),
          ],
        );
      }),
    );
  }

  Widget _header(SchoolAttendanceMarkController c) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            c.batchName,
            fontWeight: FontWeight.w700,
            fontSize: 16,
            maxLines: 1,
          ),
          const SizedBox(height: 4),
          AppText(
            c.batchCode,
            style: AppTextStyle.bodySmall,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (c.classNo.isNotEmpty)
                _chip('Class ${c.classNo}',
                    bg: const Color(0xFFF1F3F5), fg: AppColors.textSecondary),
              if (c.section.isNotEmpty)
                _chip('Section ${c.section}',
                    bg: const Color(0xFFE0F4FF),
                    fg: const Color(0xFF0B5F86)),
              if (c.dateLabel.isNotEmpty)
                _chip(c.dateLabel,
                    bg: const Color(0xFFF1F3F5), fg: AppColors.textSecondary),
              if (c.isEditMode.value)
                _chip(
                  'Edit Mode',
                  bg: const Color(0xFFFFF8E1),
                  fg: const Color(0xFFB45309),
                  icon: Icons.edit,
                ),
              if (c.isReadOnly)
                _chip(
                  'View Only',
                  bg: const Color(0xFFFDECEA),
                  fg: const Color(0xFFB91C1C),
                  icon: Icons.lock,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppText(
        'Tap a student to cycle: Not marked → Present → Absent',
        style: AppTextStyle.bodySmall,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _searchBar(SchoolAttendanceMarkController c) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        onChanged: c.updateSearch,
        decoration: const InputDecoration(
          hintText: 'Search student...',
          prefixIcon: Icon(Icons.search, size: 20),
          border: InputBorder.none,
          contentPadding:
              EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        ),
      ),
    );
  }

  Widget _countsBar(SchoolAttendanceMarkController c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _statusPill(
                    icon: Icons.check_circle,
                    label: '${c.presentCount} Present',
                    color: const Color(0xFF166534),
                  ),
                  const SizedBox(width: 8),
                  _statusPill(
                    icon: Icons.cancel,
                    label: '${c.absentCount} Absent',
                    color: const Color(0xFFB91C1C),
                  ),
                  if (c.lateCount > 0) ...[
                    const SizedBox(width: 8),
                    _statusPill(
                      icon: Icons.schedule,
                      label: '${c.lateCount} Late',
                      color: const Color(0xFFB45309),
                    ),
                  ],
                  if (c.notMarkedCount > 0) ...[
                    const SizedBox(width: 8),
                    _statusPill(
                      icon: Icons.help_outline,
                      label: '${c.notMarkedCount} Not Marked',
                      color: AppColors.textSecondary,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (!c.isReadOnly)
            Row(
              children: [
                Checkbox(
                  value: c.selectAll.value,
                  activeColor: AppColors.primary,
                  onChanged: (_) => c.toggleSelectAll(),
                ),
                const AppText(
                  'All',
                  fontWeight: FontWeight.w600,
                  style: AppTextStyle.bodySmall,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _studentList(SchoolAttendanceMarkController c) {
    final list = c.filteredStudents;
    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline,
                  size: 48, color: AppColors.textSecondary),
              const SizedBox(height: 8),
              AppText(
                c.students.isEmpty
                    ? 'No active students in this batch'
                    : 'No matching students',
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      itemCount: list.length,
      itemBuilder: (_, i) => _studentRow(c, list[i]),
    );
  }

  Widget _studentRow(SchoolAttendanceMarkController c, SchoolStudent s) {
    final color = _statusColor(s.status);
    return GestureDetector(
      onTap: () => c.cycleStatus(s),
      onLongPress: c.isReadOnly ? null : () => _showStatusSheet(c, s),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withOpacity(0.18),
              child: AppText(
                s.name.isNotEmpty ? s.name[0].toUpperCase() : '?',
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(s.name, fontWeight: FontWeight.w600, maxLines: 1),
                  const SizedBox(height: 2),
                  AppText(
                    s.admissionNo,
                    style: AppTextStyle.bodySmall,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
            _statusBadge(s.status),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(SchoolAttendanceStatus status) {
    final color = _statusColor(status);
    final label = _statusLabel(status);
    final icon = _statusIcon(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          AppText(
            label,
            color: color,
            fontWeight: FontWeight.w600,
            style: AppTextStyle.bodySmall,
          ),
        ],
      ),
    );
  }

  Color _statusColor(SchoolAttendanceStatus s) {
    switch (s) {
      case SchoolAttendanceStatus.present:
        return const Color(0xFF166534);
      case SchoolAttendanceStatus.absent:
        return const Color(0xFFB91C1C);
      case SchoolAttendanceStatus.late:
        return const Color(0xFFB45309);
      case SchoolAttendanceStatus.notMarked:
        return AppColors.textSecondary;
    }
  }

  String _statusLabel(SchoolAttendanceStatus s) {
    switch (s) {
      case SchoolAttendanceStatus.present:
        return 'Present';
      case SchoolAttendanceStatus.absent:
        return 'Absent';
      case SchoolAttendanceStatus.late:
        return 'Late';
      case SchoolAttendanceStatus.notMarked:
        return 'Not Marked';
    }
  }

  IconData _statusIcon(SchoolAttendanceStatus s) {
    switch (s) {
      case SchoolAttendanceStatus.present:
        return Icons.check_circle;
      case SchoolAttendanceStatus.absent:
        return Icons.cancel;
      case SchoolAttendanceStatus.late:
        return Icons.schedule;
      case SchoolAttendanceStatus.notMarked:
        return Icons.help_outline;
    }
  }

  void _showStatusSheet(
    SchoolAttendanceMarkController c,
    SchoolStudent s,
  ) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(s.name, fontWeight: FontWeight.w700, fontSize: 16),
              const SizedBox(height: 12),
              ...SchoolAttendanceStatus.values.map(
                (status) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(_statusIcon(status), color: _statusColor(status)),
                  title: AppText(_statusLabel(status)),
                  trailing: s.status == status
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    c.setStatus(s, status);
                    Get.back();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _classRemarksField(SchoolAttendanceMarkController c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: TextFormField(
        initialValue: c.classRemarks.value,
        onChanged: c.updateClassRemarks,
        decoration: InputDecoration(
          labelText: 'Class Remarks (optional)',
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(BuildContext context, SchoolAttendanceMarkController c) {
    if (c.students.isEmpty) {
      return const SizedBox.shrink();
    }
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
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: AppText(c.isReadOnly ? 'Back' : 'Cancel'),
              ),
            ),
            if (!c.isReadOnly) ...[
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: c.isSubmitting.value
                      ? null
                      : () {
                          if (c.students.isEmpty) return;
                          if (c.notMarkedCount > 0) {
                            AppSnackbar.show(
                              '${c.notMarkedCount} student(s) not marked yet.',
                              type: SnackType.error,
                            );
                            return;
                          }
                          showSchoolAttendanceSummary(context, c);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: c.isSubmitting.value
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(
                                AppColors.textWhite),
                          ),
                        )
                      : AppText(
                          c.isEditMode.value
                              ? 'Update Attendance'
                              : 'Submit Attendance',
                          color: AppColors.textWhite,
                          fontWeight: FontWeight.w600,
                        ),
                ),
              ),
            ],
          ],
        ),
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

  Widget _statusPill({
    required IconData icon,
    required String label,
    required Color color,
  }) {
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
          AppText(
            label,
            color: color,
            fontWeight: FontWeight.w600,
            style: AppTextStyle.bodySmall,
          ),
        ],
      ),
    );
  }
}

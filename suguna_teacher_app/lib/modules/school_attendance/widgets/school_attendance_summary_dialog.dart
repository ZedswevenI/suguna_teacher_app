import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/models/school_attendance_models.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/school_attendance/controllers/school_attendance_mark_controller.dart';

void showSchoolAttendanceSummary(
  BuildContext context,
  SchoolAttendanceMarkController controller,
) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Obx(() {
              final absentees = controller.students
                  .where((s) => s.status == SchoolAttendanceStatus.absent)
                  .toList();
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: AppText(
                          'Attendance Summary',
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                      ),
                    ],
                  ),
                  AppText(
                    '${controller.batchName} (${controller.batchCode})${controller.section.isNotEmpty ? ' • Section ${controller.section}' : ''} • ${controller.dateLabel}',
                    style: AppTextStyle.bodySmall,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _summaryTile(
                        controller.presentCount,
                        'Present',
                        const Color(0xFF166534),
                        const Color(0xFFE9F7EF),
                      ),
                      const SizedBox(width: 8),
                      _summaryTile(
                        controller.absentCount,
                        'Absent',
                        const Color(0xFFB91C1C),
                        const Color(0xFFFDECEA),
                      ),
                      const SizedBox(width: 8),
                      _summaryTile(
                        controller.lateCount > 0
                            ? controller.lateCount
                            : controller.students.length,
                        controller.lateCount > 0 ? 'Late' : 'Total',
                        controller.lateCount > 0
                            ? const Color(0xFFB45309)
                            : AppColors.textSecondary,
                        controller.lateCount > 0
                            ? const Color(0xFFFFF8E1)
                            : const Color(0xFFF1F3F5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (absentees.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9F7EF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFA3E4B5)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle,
                              color: Color(0xFF166534), size: 16),
                          SizedBox(width: 6),
                          AppText(
                            'Full attendance today!',
                            color: Color(0xFF166534),
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                      ),
                    )
                  else ...[
                    const AppText(
                      'Absent Students',
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFB91C1C),
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: absentees
                              .map((s) => _absentRow(s, controller))
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const AppText('Back to Edit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: controller.isSubmitting.value
                              ? null
                              : () async {
                                  Navigator.of(dialogContext).pop();
                                  await controller.submit();
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: controller.isSubmitting.value
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(
                                        AppColors.textWhite),
                                  ),
                                )
                              : const AppText(
                                  'Confirm',
                                  color: AppColors.textWhite,
                                  fontWeight: FontWeight.w600,
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      );
    },
  );
}

Widget _summaryTile(int count, String label, Color fg, Color bg) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          AppText(
            '$count',
            color: fg,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
          AppText(
            label,
            color: fg,
            fontWeight: FontWeight.w600,
            style: AppTextStyle.bodySmall,
          ),
        ],
      ),
    ),
  );
}

Widget _absentRow(
  SchoolStudent s,
  SchoolAttendanceMarkController controller,
) {
  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: const Color(0xFFFDECEA),
              child: AppText(
                s.name.isNotEmpty ? s.name[0].toUpperCase() : '?',
                color: const Color(0xFFB91C1C),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    s.name,
                    fontWeight: FontWeight.w600,
                    maxLines: 1,
                  ),
                  AppText(
                    s.admissionNo,
                    style: AppTextStyle.bodySmall,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: s.remarks,
          onChanged: (v) => controller.updateRemarks(s, v),
          decoration: InputDecoration(
            hintText: 'Remark (optional)',
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
      ],
    ),
  );
}

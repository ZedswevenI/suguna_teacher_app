import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text.dart';
import '../controllers/attendance_controller.dart';
void showSubmitConfirmation(
    BuildContext context,
    AttendanceController controller,
    ) {
  final absentees = controller.studentAttendanceItems
      .where((e) => !e.isPresent)
      .toList();

  final remarksController = TextEditingController();
  final toughtController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        insetPadding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 24,
          bottom: MediaQuery.of(dialogContext).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// Title
                const AppText(
                  'Confirm Attendance',
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
                const SizedBox(height: 8),

                const AppText(
                  'Please review absent students before submitting.',
                  color: AppColors.textSecondary,
                ),

                const SizedBox(height: 16),

                /// Summary
                Row(
                  children: [
                    _countChip(
                      'Present',
                      controller.studentAttendanceItems
                          .where((e) => e.isPresent)
                          .length,
                      Colors.green,
                    ),
                    const SizedBox(width: 8),
                    _countChip(
                      'Absent',
                      absentees.length,
                      Colors.red,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                /// Absent List
                if (absentees.isNotEmpty) ...[
                  const AppText(
                    'Absent Students',
                    fontWeight: FontWeight.w600,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 120,
                    child: ListView.separated(
                      itemCount: absentees.length,
                      separatorBuilder: (_, __) =>
                      const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final student = absentees[index];
                        return Padding(
                          padding:
                          const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.cancel,
                                color: Colors.red,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: AppText(
                                  student.name,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              AppText(
                                student.admissionNo,
                                style: AppTextStyle.bodySmall,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ] else
                  const AppText(
                    '🎉 All students are marked present!',
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),

                const SizedBox(height: 16),

                /// 🔥 Mandatory Remarks Field
                const AppText(
                  'Topic taught *',
                  fontWeight: FontWeight.w600,
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: toughtController,
                  maxLines: 1,
                  onChanged: (value) {
                    controller.existingTopicTaught.value =value;
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter topic taught',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Topic taught is mandatory';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 12,),
                const AppText(
                  'Remarks *',
                  fontWeight: FontWeight.w600,
                ),
                TextFormField(
                  controller: remarksController,
                  maxLines: 3,
                  onChanged: (value) {
                    controller.existingFeedback.value = value;
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter attendance remarks',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Remarks are mandatory';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                /// Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.pop(context),
                        child: const AppText('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState!
                              .validate()) {
                            Navigator.pop(context);

                            controller.submitAttendance();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const AppText(
                          'Submit',
                          color: AppColors.textWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}


Widget _countChip(String label, int count, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: AppText(
      '$label: $count',
      color: color,
      fontWeight: FontWeight.w600,
    ),
  );
}


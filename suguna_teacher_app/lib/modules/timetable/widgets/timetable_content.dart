import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/timetable/controllers/timetable_controller.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/routes/route_config.dart';

class TimetableContent extends GetView<TimetableController> {
  const TimetableContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (!controller.hasBatches.value) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Center(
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
          ),
        );
      }

      return Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            const SizedBox(height: 12),
            _buildDateSelector(),
            const SizedBox(height: 16),
            Expanded(child: _buildBatchList()),
          ],
        ),
      );
    });
  }

  /// ---------------- DATE SELECTOR ----------------
  Widget _buildDateSelector() {

    final today = DateTime.now();

    final dates = controller.weekDates;

    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: dates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {

          final date = dates[index];

          final isSelected =
              controller.selectedDate.value.day == date.day;

          return GestureDetector(
            onTap: () => controller.selectedDate.value = date,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 72,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                  )
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ['SUN','MON','TUE','WED','THU','FRI','SAT']
                    [date.weekday % 7],
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date.day.toString(),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// ---------------- BATCH LIST ----------------
  Widget _buildBatchList() {
    return Obx(
          () {
        if (controller.schedules.isEmpty && !controller.isLoading.value) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                'No schedule found for selected date',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadSchedule,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: controller.schedules.length,
            // physics: ClampingScrollPhysics(),
            itemBuilder: (_, index) {
              final schedule = controller.schedules[index];
              return _buildInfoCard(schedule);
            },
          ),
        );
      },
    );
  }


  // 🔷 Info Card (Glass Style)
  Widget _buildInfoCard(ScheduleModel schedule) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow(Icons.groups, 'Batch Code', schedule.batchCode),
          _infoRow(Icons.schedule, 'Timing', schedule.timing),
          if (schedule.venue != null && schedule.venue!.isNotEmpty)
            _infoRow(Icons.location_on, 'Venue', schedule.venue!),
          _infoRow(Icons.class_, 'Period', 'Period ${schedule.periodNo}'),
          if (schedule.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoRow(Icons.book, 'Subject', schedule.description),
          ],
          const SizedBox(height: 20),
          // ── Attendance summary when already marked ──
          if (schedule.attendance.isMarked) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 18),
                  const SizedBox(width: 8),
                  const Text(
                    'Attendance Marked',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  if (schedule.attendance.presentCount != null)
                    Text(
                      'P: ${schedule.attendance.presentCount}  A: ${schedule.attendance.absentCount ?? 0}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const Divider(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: Icon(
                schedule.attendance.isMarked ? Icons.visibility : Icons.fact_check,
                color: Colors.white,
              ),
              label: Text(
                schedule.attendance.isMarked ? 'View Attendance' : 'Mark Attendance',
                style: const TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: schedule.attendance.isMarked
                    ? Colors.green
                    : AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                /// Pass schedule data to attendance page
                final selectedDate = controller.selectedDate.value;
                final dateTimestamp = selectedDate.millisecondsSinceEpoch;

                // Store data using Get.put with tag for attendance page
                final attendanceData = <String, dynamic>{
                  'tenantId': controller.tenantId ?? '',
                  'batchCode': schedule.batchCode,
                  'date': dateTimestamp,
                  'periodNo': schedule.periodNo,
                  'timetableId': schedule.timetableId,
                  'subjectId': schedule.subjectId,
                  'facultyId': schedule.facultyId,
                };

                Get.put<Map<String, dynamic>>(attendanceData, tag: 'attendanceData');

                RouteConfig.router.push(
                  AppRoutes.attendance,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(value.isEmpty ? '-' : value,
                style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}

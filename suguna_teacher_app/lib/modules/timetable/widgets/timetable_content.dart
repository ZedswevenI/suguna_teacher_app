import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/modules/timetable/controllers/timetable_controller.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/routes/route_config.dart';

class TimetableContent extends GetView<TimetableController> {
  const TimetableContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => controller.isLoading.value
          ? const Center(child: CircularProgressIndicator())
          : Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            const SizedBox(height: 12),
            _buildDateSelector(),
            const SizedBox(height: 16),
            Expanded(child: _buildBatchList()),
          ],
        ),
      ),
    );
  }

  /// ---------------- DATE SELECTOR ----------------
  Widget _buildDateSelector() {
    final dates = List.generate(
      14,
          (i) => DateTime.now().add(Duration(days: i)),
    );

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
          () => ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: controller.batches.length,
        itemBuilder: (_, index) {
          final batch = controller.batches[index];
          return _buildInfoCard();
        },
      ),
    );
  }


  // 🔷 Info Card (Glass Style)
  Widget _buildInfoCard() {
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
          _infoRow(Icons.groups, 'Batch Code', '-'),
          _infoRow(Icons.schedule, 'Timing', '00:00 - 00:00'),
          _infoRow(Icons.location_on, 'Venue', '-'),
          _infoRow(Icons.lock, 'OTP', 'NA'),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.fact_check,color: Colors.white,),
              label: const Text('Mark Attendance',style: TextStyle(color: Colors.white),),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                /// Navigate with batch data if needed
                RouteConfig.router.go(
                  AppRoutes.attendance,
                );
              },
            ),
          ),
          // const Text(
          //   'Description',
          //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          // ),
          // const SizedBox(height: 12),
          // Container(
          //   padding: const EdgeInsets.all(16),
          //   decoration: BoxDecoration(
          //     color: AppColors.background,
          //     borderRadius: BorderRadius.circular(12),
          //   ),
          //   child: const Text(
          //     'Timetable is not uploaded yet. Please visit fiitjeelogin.com or contact your center AO.',
          //     style: TextStyle(fontSize: 14),
          //   ),
          // ),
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


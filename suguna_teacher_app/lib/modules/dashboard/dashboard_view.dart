import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../core/routes/app_routes.dart';
import '../components/app_snackbar.dart';
import '../home/controllers/home_controller.dart';
import 'dashboard_controller.dart';
import 'widgets/invigilation_bottom_sheet.dart';

void _onInvigilationTap(BuildContext context, DashboardController controller) {
  if (controller.hasInvigilation.value && controller.invigilationGroups.isNotEmpty) {
    showInvigilationBottomSheet(context, controller.invigilationGroups);
  } else {
    AppSnackbar.show('No invigilation scheduled');
  }
}

class TeacherDashboardView extends GetView<DashboardController> {
  const TeacherDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: controller.refreshDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle("Today's Overview"),
                const SizedBox(height: 12),

                // Next Class
                Obx(() {
                  if (controller.allDone.value) {
                    return _infoCard(
                      icon: Icons.check_circle,
                      iconColor: Colors.green,
                      background: const Color(0xFFE8FFE8),
                      title: "All Done!",
                      subtitle: "No more classes for today",
                    );
                  }
                  if (controller.hasNextClass.value) {
                    final time = '${controller.nextClassStartTime.value ?? ''} – ${controller.nextClassEndTime.value ?? ''}';
                    final details = [
                      controller.nextClassBatchCode.value,
                      controller.nextClassSubject.value,
                    ].where((e) => e != null && e.isNotEmpty).join(' – ');
                    final modeVenue = [
                      controller.nextClassMode.value,
                      controller.nextClassVenue.value,
                    ].where((e) => e != null && e.isNotEmpty).join(' • ');

                    return _infoCard(
                      icon: Icons.schedule,
                      iconColor: Colors.blue,
                      background: const Color(0xFFE8F0FF),
                      title: "Next Class",
                      subtitle: '$time\n$details${modeVenue.isNotEmpty ? '\n$modeVenue' : ''}',
                    );
                  }
                  return _infoCard(
                    icon: Icons.schedule,
                    iconColor: Colors.blue,
                    background: const Color(0xFFE8F0FF),
                    title: "Next Class",
                    subtitle: "No upcoming classes",
                  );
                }),

                // Invigilation
                Obx(() {
                  final todayCount = controller.todayInvigilationCount;
                  if (todayCount == 0) return const SizedBox.shrink();
                  return InkWell(
                    onTap: () => _onInvigilationTap(context, controller),
                    child: _infoCard(
                      icon: Icons.visibility_outlined,
                      iconColor: Colors.purple,
                      background: const Color(0xFFF1E8FF),
                      title: "Invigilation",
                      subtitle: "$todayCount invigilation${todayCount != 1 ? 's' : ''} scheduled today",
                    ),
                  );
                }),

                // Pending Tasks
                InkWell(
                  onTap: () => context.push(AppRoutes.tasksList),
                  child: Obx(() => _infoCard(
                    icon: Icons.assignment_outlined,
                    iconColor: Colors.red,
                    background: const Color(0xFFFFECE8),
                    title: "Pending Tasks",
                    subtitle: "${controller.pendingTasks.value} task${controller.pendingTasks.value != 1 ? 's' : ''} pending",
                  )),
                ),

                // Attendance
                InkWell(
                  onTap: () => HomeController.to.showTimetable(),
                  child: Obx(() => _infoCard(
                    icon: Icons.how_to_reg_outlined,
                    iconColor: Colors.orange,
                    background: const Color(0xFFFFF2E8),
                    title: "Attendance",
                    subtitle: controller.attendanceNotTaken.value == 0 ? "All attendance has been marked for today" : "${controller.attendanceNotTaken.value} of ${controller.totalPeriodsToday.value} attendance not taken",
                  )),
                ),

                const SizedBox(height: 24),

                _sectionTitle("Quick Access"),
                const SizedBox(height: 16),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.7,
                  children: [
                    InkWell(
                      onTap: () => HomeController.to.showTimetable(),
                      child: const _QuickActionCard(
                        title: "Take Attendance",
                        icon: Icons.check_circle_outline,
                        color: Color(0xFF4BAE91),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push(AppRoutes.tasksList),
                      child: const _QuickActionCard(
                        title: "My Tasks",
                        icon: Icons.assignment_add,
                        color: Color(0xFFE2574C),
                      ),
                    ),
                    InkWell(
                      onTap: () => context.push(AppRoutes.schoolAttendance),
                      child: const _QuickActionCard(
                        title: "School Attendance",
                        icon: Icons.school_outlined,
                        color: Color(0xFF4F8DF6),
                      ),
                    ),
                    InkWell(
                      onTap: () => _onInvigilationTap(context, controller),
                      child: const _QuickActionCard(
                        title: "Invigilation",
                        icon: Icons.visibility_outlined,
                        color: Color(0xFF9B59B6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required Color iconColor,
    required Color background,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

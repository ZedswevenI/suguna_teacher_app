import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../core/routes/app_routes.dart';
import '../home/controllers/home_controller.dart';
import '../my_tasks/tasks_list_screen.dart';
import 'dashboard_controller.dart';

class TeacherDashboardView extends GetView<DashboardController> {
  const TeacherDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // _sectionTitle("Today’s Overview"),
            // const SizedBox(height: 12),

            // _infoCard(
            //   icon: Icons.schedule,
            //   iconColor: Colors.blue,
            //   background: const Color(0xFFE8F0FF),
            //   title: "Next Class",
            //   subtitle: "10:00 AM – Class 8 – English",
            // ),
            // InkWell(
            //   onTap: () {
            //     context.push(AppRoutes.tasksList);
            //   },
            //   child: _infoCard(
            //     icon: Icons.assignment_outlined,
            //     iconColor: Colors.red,
            //     background: const Color(0xFFFFECE8),
            //     title: "Pending Tasks",
            //     subtitle: "5 Homework Submissions to Review",
            //   ),
            // ),
            //
            // InkWell(
            //   onTap: () {
            //     HomeController.to.showTimetable();
            //   },
            //   child: _infoCard(
            //     icon: Icons.how_to_reg_outlined,
            //     iconColor: Colors.orange,
            //     background: const Color(0xFFFFF2E8),
            //     title: "Attendance",
            //     subtitle: "2 Attendance Not Taken",
            //   ),
            // ),
            //
            // InkWell(
            //   onTap: () {
            //     context.push(AppRoutes.chats);
            //   },
            //   child: _infoCard(
            //     icon: Icons.chat,
            //     iconColor: Colors.green,
            //     background: const Color(0xFFE8F5E9),
            //     title: "Chat",
            //     subtitle: "2 new chats",
            //   ),
            // ),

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
              children:  [
                InkWell(
                  onTap: () {
                    HomeController.to.showTimetable();
                  },
                  child: _QuickActionCard(
                    title: "Take Attendance",
                    icon: Icons.check_circle_outline,
                    color: Color(0xFF4BAE91),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    context.push(AppRoutes.tasksList);
                  },
                  child: _QuickActionCard(
                    title: "My Tasks",
                    icon: Icons.assignment_add,
                    color: Color(0xFFE2574C),
                  ),
                ),
                // InkWell(
                //   onTap: () {
                //     context.push(AppRoutes.chats);
                //   },
                //   child: _QuickActionCard(
                //     title: "Chats",
                //     icon: Icons.campaign_outlined,
                //     color: Color(0xFFB0413E),
                //   ),
                // ),
                // _QuickActionCard(
                //   title: "My Profile",
                //   icon: Icons.calendar_today_outlined,
                //   color: Color(0xFF2D5BE3),
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION TITLE
  // ---------------------------------------------------------------------------
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // OVERVIEW INFO CARD
  // ---------------------------------------------------------------------------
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
            decoration: BoxDecoration(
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

// -----------------------------------------------------------------------------
// QUICK ACTION CARD
// -----------------------------------------------------------------------------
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

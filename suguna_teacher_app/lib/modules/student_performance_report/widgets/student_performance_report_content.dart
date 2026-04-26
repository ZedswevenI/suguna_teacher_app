import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/utils/responsive_helper.dart';
import 'package:suguna_teachers_app/modules/student_performance_report/controllers/student_performance_report_controller.dart';
import 'package:suguna_teachers_app/core/models/performance_summary_model.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';
import 'student_summary_detail_sheet.dart';

class StudentPerformanceReportContent
    extends GetView<StudentPerformanceReportController> {
  const StudentPerformanceReportContent({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadStudentReports();
    });
    return Obx(
          () => controller.isLoading.value
          ? const Center(child: CircularProgressIndicator())
          : Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Column(
          children: [
            _buildHeader(context),
            _buildLegend(),
            Expanded(child: _buildStudentList(context)),
          ],
        ),
      ),
    );
  }

  // ---------------- HEADER ----------------
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          _headerItem('Batch', controller.batchCode.value, Icons.group_work_rounded),
          Container(width: 1, height: 30, color: Colors.grey.shade200, margin: const EdgeInsets.symmetric(horizontal: 16)),
          _headerItem('Subject', controller.subject.value, Icons.book_rounded),
        ],
      ),
    );
  }

  Widget _headerItem(String label, String value, IconData icon) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFFEA580B)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.bold)),
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- LEGEND ----------------
  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        children: const [
          Expanded(flex: 3, child: Text("STUDENT LIST", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
          _LegendDot(label: 'ASGN %', color: Colors.blue),
          _LegendDot(label: 'MOCK %', color: Colors.indigo),
          _LegendDot(label: 'OVERALL', color: Color(0xFFEA580B)),
          SizedBox(width: 48), // Space for action button
        ],
      ),
    );
  }

  // ---------------- STUDENT LIST ----------------
  Widget _buildStudentList(BuildContext context) {
    return Obx(() {
      final items = controller.studentPerformanceItems;

      if (items.isEmpty) {
        return const Center(
          child: Text(
            'No performance data available',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (_, index) {
          return _studentCard(items[index], context);
        },
      );
    });
  }

  // ---------------- STUDENT CARD ----------------
  Widget _studentCard(StudentPerformanceItem item, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // Student Info
          Expanded(
            flex: 3,
            child: InkWell(
              onTap: () async {
                await controller.loadProfileData(item.enrolmentNumber);
                context.push(AppRoutes.studentProfile);
              },
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFFEA580B).withOpacity(0.1),
                    child: const Icon(Icons.person, size: 18, color: Color(0xFFEA580B)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.studentName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          item.enrolmentNumber,
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Scores
          _scoreBox(item.asgnScore, Colors.blue.shade700),
          _scoreBox(item.testScore, Colors.indigo.shade700),
          _scoreBox(item.netScore, const Color(0xFFEA580B), isBold: true),
          // Action
          IconButton(
            onPressed: () {
              if (item.summary == null) {
                AppSnackbar.show("No performance data found for this student.", type: SnackType.error);
                return;
              }
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => StudentSummaryDetailSheet(
                  studentData: StudentPerformanceData(
                    studentId: item.enrolmentNumber,
                    admissionNo: item.enrolmentNumber,
                    studentName: item.studentName,
                    summary: item.summary,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.visibility_outlined, size: 20, color: Color(0xFF64748B)),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _scoreBox(double value, Color color, {bool isBold = false}) {
    return SizedBox(
      width: 56,
      child: Column(
        children: [
          Text(
            "${value.toInt()}%",
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      child: Column(
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

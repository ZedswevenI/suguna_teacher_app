import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/utils/responsive_helper.dart';
import 'package:suguna_teachers_app/modules/student_performance_report/controllers/student_performance_report_controller.dart';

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
        backgroundColor: AppColors.backgroundLight,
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

  // ---------------- HEADER (TONAL) ----------------
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        border: const Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: ResponsiveHelper.isTablet(context)
          ? ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: _headerContent(),
      )
          : _headerContent(),
    );
  }

  Widget _headerContent() {
    return Row(
      children: [
        _headerItem('Batch', controller.batchCode.value),
        _divider(),
        _headerItem('Subject', controller.subject.value),
      ],
    );
  }

  Widget _headerItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 0.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: AppColors.border,
    );
  }

  // ---------------- LEGEND ----------------
  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: const [
          Expanded(flex: 3,child: SizedBox.shrink()),
          _LegendDot(label: 'Asgn', color: Colors.blue),
          _LegendDot(label: 'Test', color: Colors.green),
          _LegendDot(label: 'Net', color: Colors.pink),
          // SizedBox(width: 12),
          // _LegendDot(label: 'Net (High)', color: Colors.orange),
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

      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: items.length,
        separatorBuilder: (_, __) =>
        const Divider(height: 1, color: AppColors.border),
        itemBuilder: (_, index) {
          return _studentRow(items[index],context);
        },
      );
    });
  }

  // ---------------- STUDENT ROW (FLAT) ----------------
  Widget _studentRow(StudentPerformanceItem item,BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withOpacity(0.12),
            child: const Icon(
              Icons.person,
              size: 18,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),

          // Student Info
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () async {
                    await controller.loadProfileData(item.enrolmentNumber);
                    context.push(AppRoutes.studentProfile);
                  },
                  child: Text(
                    item.studentName.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.enrolmentNumber,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),

          // Scores
          _score(item.asgnScore, Colors.blue),
          _score(item.testScore, Colors.green),
          _netScore(item.netScore, item.isHighNetScore),
        ],
      ),
    );
  }

  // ---------------- SCORE DOTS ----------------
  Widget _score(double value, Color color) {
    return SizedBox(
      width: 56,
      child: Column(
        children: [
          Text(
            value.toStringAsFixed(2),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _netScore(double value, bool high) {
    final color = high ? Colors.orange : Colors.pink;

    return SizedBox(
      width: 56,
      child: Column(
        children: [
          Text(
            value.toStringAsFixed(2),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- LEGEND WIDGET ----------------
class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

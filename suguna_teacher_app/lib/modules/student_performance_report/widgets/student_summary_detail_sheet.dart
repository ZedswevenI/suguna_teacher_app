import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/models/performance_summary_model.dart';

class StudentSummaryDetailSheet extends StatelessWidget {
  final StudentPerformanceData studentData;

  const StudentSummaryDetailSheet({super.key, required this.studentData});

  @override
  Widget build(BuildContext context) {
    final summary = studentData.summary;
    if (summary == null) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(40.0),
        child: Text("No summary data available for this student."),
      ));
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 24),
            _buildMainScoreCard(summary),
            const SizedBox(height: 20),
            _buildSectionGrid(summary),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              studentData.studentName ?? "Student Detail",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Admission No: ${studentData.admissionNo ?? 'N/A'}",
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
        ),
      ],
    );
  }

  Widget _buildMainScoreCard(PerformanceSummary summary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEA580B), Color(0xFFF97316)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Combined Score",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  "${summary.combinedScore?.toString() ?? '0'}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(height: 50, width: 1, color: Colors.white24),
          Expanded(
            child: Column(
              children: [
                const Text(
                  "Batch Rank",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  summary.batchRank != null ? "# ${summary.batchRank}" : "--",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionGrid(PerformanceSummary summary) {
    return Column(
      children: [
        _buildDetailCard(
          title: "Mock Exams",
          icon: Icons.assignment_turned_in_rounded,
          color: const Color(0xFF6366F1),
          metrics: [
            {"label": "Best Pct", "value": "${summary.mockBestPct ?? 0}%"},
            {"label": "Avg Pct", "value": "${summary.mockAvgPct ?? 0}%"},
            {"label": "Rank", "value": "# ${summary.mockBestRank ?? '-'}"},
          ],
        ),
        const SizedBox(height: 16),
        _buildDetailCard(
          title: "Assignments",
          icon: Icons.edit_note_rounded,
          color: const Color(0xFF10B981),
          metrics: [
            {"label": "Avg Pct", "value": "${summary.assignmentAvgPct ?? 0}%"},
            {"label": "Avg CGPA", "value": "${summary.assignmentAvgCgpa ?? 0}"},
            {"label": "Count", "value": "${summary.assignmentSubjectCount ?? 0}"},
          ],
        ),
        const SizedBox(height: 16),
        _buildDetailCard(
          title: "School Exams",
          icon: Icons.school_rounded,
          color: const Color(0xFFF59E0B),
          metrics: [
            {"label": "Best Pct", "value": "${summary.schoolBestPct ?? 0}%"},
            {"label": "Avg Pct", "value": "${summary.schoolAvgPct ?? 0}%"},
            {"label": "Count", "value": "${summary.schoolExamCount ?? 0}"},
          ],
        ),
      ],
    );
  }

  Widget _buildDetailCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Map<String, String>> metrics,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: metrics.map((m) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m['label']!, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                  const SizedBox(height: 2),
                  Text(m['value']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

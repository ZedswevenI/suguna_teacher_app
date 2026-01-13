
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:suguna_teachers_app/modules/my_tasks/views/status_chip.dart';

import '../tasks_list_screen.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onSubmitReason;

  const TaskCard({super.key,
    required this.task,
    required this.onSubmitReason,
  });

  @override
  Widget build(BuildContext context) {
    final isDelayed =
        task.status == TaskStatus.delayed;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + Status
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              StatusChip(status: task.status),
            ],
          ),

          const SizedBox(height: 12),

          // Dates
          Row(
            children: [
              _dateInfo("Assigned", task.assignedDate),
              const SizedBox(width: 16),
              _dateInfo("Due", task.dueDate),
            ],
          ),

          if (isDelayed) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onSubmitReason,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Submit Delay Reason"),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _dateInfo(String label, DateTime date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          DateFormat("dd MMM yyyy").format(date),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

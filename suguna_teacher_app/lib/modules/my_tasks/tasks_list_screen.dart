
import 'package:flutter/material.dart';
import 'package:suguna_teachers_app/modules/my_tasks/views/tasks_card.dart';

import '../../core/widgets/app_app_bar.dart';

class TasksListScreen extends StatelessWidget {
  const TasksListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final tasks = _sampleTasks;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: const AppAppBar(title: 'Tasks'),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: tasks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final task = tasks[index];
          return TaskCard(
            task: task,
            onSubmitReason: () =>
                showDelayReasonBottomSheet(context, task.title),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DELAY REASON POPUP
  // ---------------------------------------------------------------------------
  void showDelayReasonBottomSheet(
      BuildContext context,
      String taskTitle,
      ) {
    final TextEditingController reasonController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Title
                const Text(
                  "Submit Delay Reason",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // Task Title
                Text(
                  taskTitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),

                const SizedBox(height: 16),

                // Text Field
                TextField(
                  controller: reasonController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: "Explain the reason for delay...",
                    filled: true,
                    fillColor: const Color(0xFFF6F7FB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      final reason = reasonController.text.trim();
                      if (reason.isEmpty) return;

                      // API call here
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      "Submit Reason",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Cancel
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}
enum TaskStatus { pending, completed, delayed }

class Task {
  final String title;
  final DateTime assignedDate;
  final DateTime dueDate;
  final TaskStatus status;

  Task({
    required this.title,
    required this.assignedDate,
    required this.dueDate,
    required this.status,
  });
}

final _sampleTasks = [
  Task(
    title: "Correct Class 8 English Papers",
    assignedDate: DateTime.now().subtract(const Duration(days: 3)),
    dueDate: DateTime.now().subtract(const Duration(days: 1)),
    status: TaskStatus.delayed,
  ),
  Task(
    title: "Prepare Physics Lesson Plan",
    assignedDate: DateTime.now().subtract(const Duration(days: 2)),
    dueDate: DateTime.now().add(const Duration(days: 2)),
    status: TaskStatus.pending,
  ),
  Task(
    title: "Submit Monthly Attendance",
    assignedDate: DateTime.now().subtract(const Duration(days: 5)),
    dueDate: DateTime.now().subtract(const Duration(days: 2)),
    status: TaskStatus.completed,
  ),
];


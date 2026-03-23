import 'package:flutter/material.dart';

import '../../../core/models/task_model.dart';
import '../tasks_list_screen.dart';

class StatusChip extends StatelessWidget {
  final TaskStatus status;
  const StatusChip({super.key, required this.status});
  @override
  Widget build(BuildContext context) {
    late Color color;
    late String text;

    switch (status) {
      case TaskStatus.completed:
        color = Colors.green;
        text = "Completed";
        break;
      case TaskStatus.delayed:
        color = Colors.red;
        text = "Delayed";
        break;
      default:
        color = Colors.orange;
        text = "IN PROGRESS";
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

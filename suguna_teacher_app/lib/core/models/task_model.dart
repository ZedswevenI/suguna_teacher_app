// models/task_model.dart

enum TaskStatus { pending, completed, delayed, inProgress }

class TaskAttachment {
  final String url;
  final String id;

  TaskAttachment({required this.url, required this.id});

  factory TaskAttachment.fromJson(Map<String, dynamic> json) {
    return TaskAttachment(
      url: json['url'] ?? '',
      id: json['_id'] ?? '',
    );
  }
}

class Task {
  final String id;
  final String taskId;
  final String title;
  final String description;
  final DateTime dueDate;
  final DateTime createdAt;
  final TaskStatus status;
  final String? remarks;
  final String? staffName;
  final List<TaskAttachment> attachments;

  Task({
    required this.id,
    required this.taskId,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.createdAt,
    required this.status,
    this.remarks,
    this.staffName,
    required this.attachments,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    String? staffName;
    if (json['staffId'] is Map<String, dynamic>) {
      staffName = json['staffId']['staffName'];
    }
    return Task(
      id: json['_id'] ?? '',
      taskId: json['taskId'] ?? '',
      title: json['taskName'] ?? '',
      description: json['description'] ?? '',
      dueDate: DateTime.fromMillisecondsSinceEpoch(json['dueDate']),
      createdAt: DateTime.parse(json['createdAt']),
      status: _parseStatus(json['status']),
      remarks: json['remarks'],
      staffName: staffName,
      attachments: (json['attachmentUrl'] as List<dynamic>? ?? [])
          .map((e) => TaskAttachment.fromJson(e))
          .toList(),
    );
  }

  static TaskStatus _parseStatus(String? status) {
    switch (status) {
      case 'COMPLETED':
        return TaskStatus.completed;
      case 'DELAYED':
        return TaskStatus.delayed;
      case 'IN_PROGRESS':
        return TaskStatus.inProgress;
      default:
        return TaskStatus.pending;
    }
  }
}
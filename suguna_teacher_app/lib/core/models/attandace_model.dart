
class StudentAttendanceItem {
  final String studentId;
  final String admissionNo;
  final String name;
  bool isPresent;
  String? remarks;

  StudentAttendanceItem({
    required this.studentId,
    required this.admissionNo,
    required this.name,
    this.isPresent = false,
    this.remarks,
  });

  factory StudentAttendanceItem.fromJson(Map<String, dynamic> json) {
    // Parse status: PRESENT, ABSENT, LATE, etc.
    final status = (json['status'] as String?)?.toUpperCase() ?? '';
    final isPresent = status == 'PRESENT';

    return StudentAttendanceItem(
      studentId: json['studentId'] ?? '',
      admissionNo: json['admissionNo'] ?? '',
      name: json['name'] ?? '',
      isPresent: isPresent,
      remarks: json['remarks'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'admissionNo': admissionNo,
      'name': name,
      'status': isPresent ? 'PRESENT' : 'ABSENT',
      'remarks': remarks,
    };
  }
}

class StudentListResponse {
  final bool status;
  final List<StudentAttendanceItem> students;
  final bool isEditMode;
  final String existingFeedback;
  final String existingTopicTaught;

  StudentListResponse({
    required this.status,
    required this.students,
    required this.isEditMode,
    required this.existingFeedback,
    required this.existingTopicTaught,
  });

  factory StudentListResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> dataList = json['data'] as List<dynamic>? ?? [];
    final students = dataList
        .map((item) => StudentAttendanceItem.fromJson(item as Map<String, dynamic>))
        .toList();

    return StudentListResponse(
      status: json['status'] as bool? ?? false,
      students: students,
      isEditMode: json['isEditMode'] as bool? ?? false,
      existingFeedback: json['existingFeedback'] as String? ?? '',
      existingTopicTaught: json['existingTopicTaught'] as String? ?? '',
    );
  }
}


// ─── Model ────────────────────────────────────────────────────────────────
class StudentModel {
  final String studentId;
  final String admissionNo;
  final String name;
  final String batchCode;
  bool isSelected;
  bool isPresent;
  String? remarks;

  StudentModel({
    required this.studentId,
    required this.admissionNo,
    required this.name,
    required this.batchCode,
    this.isPresent = false,
    this.isSelected = false,
    this.remarks,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      studentId: json['studentId'] as String? ?? '',
      admissionNo: json['admissionNo'] as String? ?? '',
      name: (json['student'] as Map<String, dynamic>?)?['name'] as String? ?? '',
      batchCode: json['batchCode'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'admissionNo': admissionNo,
      'name': name,
      'status': isPresent ? 'PRESENT' : 'ABSENT',
      'remarks': remarks,
    };
  }
}
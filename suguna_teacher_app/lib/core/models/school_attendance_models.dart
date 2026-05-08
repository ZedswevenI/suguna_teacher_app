enum SchoolAttendanceStatus { notMarked, present, absent, late }

extension SchoolAttendanceStatusX on SchoolAttendanceStatus {
  String get apiValue {
    switch (this) {
      case SchoolAttendanceStatus.present:
        return 'PRESENT';
      case SchoolAttendanceStatus.absent:
        return 'ABSENT';
      case SchoolAttendanceStatus.late:
        return 'LATE';
      case SchoolAttendanceStatus.notMarked:
        return 'NOT_MARKED';
    }
  }

  static SchoolAttendanceStatus fromApi(String? value) {
    switch ((value ?? '').toUpperCase()) {
      case 'PRESENT':
        return SchoolAttendanceStatus.present;
      case 'ABSENT':
        return SchoolAttendanceStatus.absent;
      case 'LATE':
        return SchoolAttendanceStatus.late;
      default:
        return SchoolAttendanceStatus.notMarked;
    }
  }
}

class SchoolBatch {
  final String batchId;
  final String batchCode;
  final String batchName;
  final String section;
  final String classNo;
  final String academicYear;
  final String centerName;
  final String classTeacherName;
  final int studentCount;

  SchoolBatch({
    required this.batchId,
    required this.batchCode,
    required this.batchName,
    required this.section,
    required this.classNo,
    required this.academicYear,
    required this.centerName,
    required this.classTeacherName,
    required this.studentCount,
  });

  factory SchoolBatch.fromJson(Map<String, dynamic> json) {
    return SchoolBatch(
      batchId: (json['batchId'] ?? '').toString(),
      batchCode: (json['batchCode'] ?? '').toString(),
      batchName: (json['batchName'] ?? '').toString(),
      section: (json['section'] ?? '').toString(),
      classNo: (json['classNo'] ?? '').toString(),
      academicYear: (json['academicYear'] ?? '').toString(),
      centerName: (json['centerName'] ?? '').toString(),
      classTeacherName: (json['classTeacherName'] ?? '').toString(),
      studentCount: (json['studentCount'] is int)
          ? json['studentCount'] as int
          : int.tryParse('${json['studentCount'] ?? 0}') ?? 0,
    );
  }
}

class SchoolStudent {
  final String studentId;
  final String admissionNo;
  final String name;
  SchoolAttendanceStatus status;
  String remarks;

  SchoolStudent({
    required this.studentId,
    required this.admissionNo,
    required this.name,
    this.status = SchoolAttendanceStatus.notMarked,
    this.remarks = '',
  });

  factory SchoolStudent.fromJson(Map<String, dynamic> json) {
    return SchoolStudent(
      studentId: (json['studentId'] ?? '').toString(),
      admissionNo: (json['admissionNo'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      status: SchoolAttendanceStatusX.fromApi(json['status'] as String?),
      remarks: (json['remarks'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toSubmitJson() => {
        'studentId': studentId,
        'admissionNo': admissionNo,
        'status': status.apiValue,
        'remarks': remarks.isEmpty ? null : remarks,
      };
}

class SchoolHolidayInfo {
  final int date;
  final String name;
  final String type;

  SchoolHolidayInfo({
    required this.date,
    required this.name,
    required this.type,
  });

  factory SchoolHolidayInfo.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'];
    final date = rawDate is int
        ? rawDate
        : int.tryParse('${rawDate ?? 0}') ?? 0;
    return SchoolHolidayInfo(
      date: date,
      name: (json['holidayName'] ?? json['type'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
    );
  }
}
